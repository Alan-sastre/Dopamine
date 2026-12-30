#!/usr/bin/env python3
"""Graba la pantalla con gpu-screen-recorder para Dopamine (MIT).

`run` se queda vigilando la grabación aparte de la shell, para que una recarga
no la corte. Publica su estado en $XDG_RUNTIME_DIR/dopamine-recording.json; los
vídeos van a la subcarpeta «Grabaciones» de la carpeta de vídeos.

Uso:
    record.py run <monitor | WxH+X+Y> [audio] [mic]
    record.py pause     # pausa o reanuda
    record.py stop      # para y guarda
    record.py status    # JSON {"available"}; limpia un estado abandonado
"""
from __future__ import annotations

import ctypes
import fcntl
import json
import os
import re
import shutil
import signal
import subprocess
import sys
import time
from pathlib import Path

RECORDER = "gpu-screen-recorder"
REGION_RE = re.compile(r"^\d+x\d+[+-]\d+[+-]\d+$")
MIN_FREE_BYTES = 1_000_000_000
START_SECONDS = 8
STOP_SECONDS = 30
LIVE = ("starting", "recording", "paused", "saving")
SIGNALS = {signal.SIGINT, signal.SIGTERM, signal.SIGHUP, signal.SIGUSR2, signal.SIGCHLD}


def runtime(name: str) -> Path:
    return Path(os.environ.get("XDG_RUNTIME_DIR") or "/tmp") / f"dopamine-recording{name}"


def read_state() -> dict:
    try:
        data = json.loads(runtime(".json").read_text("utf-8"))
    except (OSError, ValueError):
        return {}
    return data if isinstance(data, dict) else {}


def write_state(state: dict) -> None:
    temporary = runtime(".tmp")
    temporary.write_text(json.dumps(state, ensure_ascii=False), "utf-8")
    os.replace(temporary, runtime(".json"))


def take_lock():
    """El cerrojo lo tiene quien graba; None si ya hay una grabación."""
    handle = open(runtime(".lock"), "w")
    try:
        fcntl.flock(handle, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except OSError:
        handle.close()
        return None
    return handle


def videos_dir() -> Path:
    configured = os.environ.get("XDG_VIDEOS_DIR")
    if not configured:
        try:
            configured = subprocess.run(
                ["xdg-user-dir", "VIDEOS"], capture_output=True, text=True, check=False
            ).stdout.strip()
        except OSError:
            configured = ""
    return Path(configured) if configured else Path.home() / "Videos"


def new_path() -> Path:
    directory = videos_dir() / "Grabaciones"
    directory.mkdir(parents=True, exist_ok=True)
    stem = time.strftime("grabacion-%Y%m%d-%H%M%S")
    path = directory / f"{stem}.mp4"
    attempt = 2
    while path.exists():
        path = directory / f"{stem}-{attempt}.mp4"
        attempt += 1
    return path


def recorder_command(target: str, options: list[str], path: Path) -> list[str]:
    command = [RECORDER, "-w"]
    command += ["region", "-region", target] if REGION_RE.match(target) else [target]
    sources = [source for option, source in
               (("audio", "default_output"), ("mic", "default_input")) if option in options]
    if sources:
        # Unidos por «|» se mezclan en una sola pista.
        command += ["-a", "|".join(sources), "-ac", "aac"]
    return command + ["-f", "60", "-fallback-cpu-encoding", "yes", "-v", "no", "-o", str(path)]


def prepare_child() -> None:
    signal.pthread_sigmask(signal.SIG_UNBLOCK, SIGNALS)
    # Si este vigilante muere, la grabación termina y se guarda: nunca debe
    # quedar grabando sin que se vea en la barra.
    ctypes.CDLL("libc.so.6", use_errno=True).prctl(1, signal.SIGINT)


def thumbnail(path: Path) -> str:
    image = runtime(".jpg")
    try:
        done = subprocess.run(
            ["ffmpeg", "-v", "error", "-y", "-i", str(path), "-frames:v", "1",
             "-vf", "scale=600:-2", str(image)],
            stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
            check=False, timeout=10)
    except (OSError, subprocess.TimeoutExpired):
        return ""
    return str(image) if done.returncode == 0 else ""


def has_data(path: Path) -> bool:
    try:
        return path.stat().st_size > 0
    except OSError:
        return False


def finish(child: subprocess.Popen) -> None:
    if child.poll() is None:
        child.send_signal(signal.SIGINT)
    try:
        child.wait(STOP_SECONDS)
    except subprocess.TimeoutExpired:
        child.kill()
        child.wait()


def advance(state: dict) -> None:
    """Suma a lo grabado el tramo que estaba en marcha."""
    if state["since"]:
        state["elapsed"] += max(0, int(time.time() * 1000) - state["since"])
        state["since"] = 0


def supervise(child: subprocess.Popen, state: dict, path: Path) -> str:
    """Atiende la grabación hasta que acaba; devuelve por qué acabó sola."""
    started = time.monotonic()
    while child.poll() is None:
        starting = state["stage"] == "starting"
        if starting and has_data(path):
            state.update(stage="recording", since=int(time.time() * 1000))
            write_state(state)
        elif starting and time.monotonic() - started > START_SECONDS:
            return "No se pudo empezar a grabar"

        received = signal.sigtimedwait(SIGNALS, 0.05 if starting else 2)
        if received is None:
            if shutil.disk_usage(path.parent).free < MIN_FREE_BYTES:
                return "Queda poco espacio en el disco"
        elif received.si_signo == signal.SIGUSR2:
            if state["stage"] == "recording":
                advance(state)
                state["stage"] = "paused"
            elif state["stage"] == "paused":
                state.update(stage="recording", since=int(time.time() * 1000))
            else:
                continue
            child.send_signal(signal.SIGUSR2)
            write_state(state)
        elif received.si_signo != signal.SIGCHLD:
            return ""
    return ("No se pudo empezar a grabar" if state["stage"] == "starting"
            else "La grabación se detuvo sola")


def run(target: str, options: list[str]) -> int:
    lock = take_lock()
    if lock is None:
        return 1
    signal.pthread_sigmask(signal.SIG_BLOCK, SIGNALS)
    state = {"stage": "starting", "pid": os.getpid(), "path": "", "elapsed": 0,
             "since": 0, "mic": "mic" in options, "thumbnail": "", "note": ""}

    def fail(message: str) -> int:
        write_state({**state, "stage": "failed", "note": message})
        return 1

    if shutil.which(RECORDER) is None:
        return fail(f"Falta instalar {RECORDER}")
    try:
        path = new_path()
        if shutil.disk_usage(path.parent).free < MIN_FREE_BYTES:
            return fail("No hay espacio suficiente en el disco")
        state["path"] = str(path)
        write_state(state)
        with open(runtime(".log"), "w") as log:
            child = subprocess.Popen(
                recorder_command(target, options, path), stdin=subprocess.DEVNULL,
                stdout=log, stderr=log, preexec_fn=prepare_child)
    except OSError as error:
        return fail(f"No se pudo grabar: {error.strerror or error}")

    try:
        note = supervise(child, state, path)
        recorded = state["stage"] != "starting"
        advance(state)
        write_state({**state, "stage": "saving"})
    finally:
        finish(child)
    if not has_data(path) or not recorded:
        path.unlink(missing_ok=True)
        return fail(note or "No se llegó a grabar nada")
    image = thumbnail(path)
    if child.returncode != 0 and image == "":
        return fail("La grabación se cortó y puede que el vídeo no se abra")
    write_state({**state, "stage": "saved", "note": note, "thumbnail": image})
    return 0


def order(number: signal.Signals) -> int:
    lock = take_lock()
    if lock is None:
        os.kill(read_state()["pid"], number)
        return 0
    clean()
    return 1


def clean() -> None:
    """Con el cerrojo libre, un estado «grabando» es de un proceso muerto."""
    state = read_state()
    if not state:
        # La shell vigila este archivo: tiene que existir desde el principio.
        write_state({"stage": "idle", "pid": 0, "path": "", "elapsed": 0,
                     "since": 0, "mic": False, "thumbnail": "", "note": ""})
    elif state.get("stage") in LIVE:
        write_state({**state, "stage": "failed", "since": 0,
                     "note": "La grabación se cortó"})


def main() -> int:
    arguments = sys.argv[1:]
    if len(arguments) >= 2 and arguments[0] == "run":
        return run(arguments[1], arguments[2:])
    if arguments == ["pause"]:
        return order(signal.SIGUSR2)
    if arguments == ["stop"]:
        return order(signal.SIGTERM)
    if arguments == ["status"]:
        lock = take_lock()
        if lock is not None:
            clean()
        print(json.dumps({"available": shutil.which(RECORDER) is not None}))
        return 0
    print(__doc__, file=sys.stderr)
    return 2


if __name__ == "__main__":
    sys.exit(main())
