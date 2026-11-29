#!/usr/bin/env python3
"""Historial de portapapeles de Dopamine (MIT).

Se apoya en wl-paste/wl-copy. El historial vive en
$XDG_STATE_HOME/dopamine/clipboard como un índice JSON y un archivo por
entrada. Las ofertas marcadas por gestores de contraseñas se ignoran.

Uso:
    clipboard.py add            # llamar desde `wl-paste --watch`
    clipboard.py list           # JSON con las entradas
    clipboard.py copy <id>      # devuelve una entrada al portapapeles
    clipboard.py remove <id>
    clipboard.py clear
"""
from __future__ import annotations

import hashlib
import fcntl
import json
import os
import re
import subprocess
import sys
import time
from contextlib import contextmanager
from pathlib import Path

MAX_ITEMS = 40
MAX_BYTES = 200_000
ID_RE = re.compile(r"^[0-9a-f]{40}$")


def state_dir() -> Path:
    base = os.environ.get("XDG_STATE_HOME") or str(Path.home() / ".local/state")
    return Path(base) / "dopamine" / "clipboard"


def ensure_dir() -> Path:
    directory = state_dir()
    directory.mkdir(parents=True, exist_ok=True, mode=0o700)
    try:
        os.chmod(directory, 0o700)
    except OSError:
        pass
    return directory


@contextmanager
def write_lock():
    directory = ensure_dir()
    with open(directory / "lock", "w") as handle:
        fcntl.flock(handle, fcntl.LOCK_EX)
        yield


def index_path() -> Path:
    return state_dir() / "index.json"


def load_index() -> list[dict]:
    try:
        data = json.loads(index_path().read_text("utf-8"))
    except Exception:
        return []
    if not isinstance(data, list):
        return []
    return [item for item in data if isinstance(item, dict)
            and ID_RE.match(str(item.get("id", "")))]


def save_index(items: list[dict]) -> None:
    directory = ensure_dir()
    tmp = index_path().with_suffix(".tmp")
    tmp.write_text(json.dumps(items, ensure_ascii=False), "utf-8")
    try:
        os.chmod(tmp, 0o600)
    except OSError:
        pass
    os.replace(tmp, index_path())


def preview_of(text: str) -> str:
    line = text.strip().splitlines()[0] if text.strip() else ""
    line = re.sub(r"\s+", " ", line).strip()
    return line[:90] or "(vacío)"


def wl(*args: str, input_bytes: bytes | None = None) -> bytes:
    return subprocess.run(
        list(args), input=input_bytes, capture_output=True, check=False
    ).stdout


def add() -> None:
    types = wl("wl-paste", "--list-types").decode("utf-8", "replace")
    if "x-kde-passwordManagerHint" in types:
        return
    if not any(kind in types for kind in ("text/plain", "UTF8_STRING", "text/html")):
        return

    raw = wl("wl-paste", "--no-newline")
    if not raw or len(raw) > MAX_BYTES or not raw.strip():
        return
    text = raw.decode("utf-8", "replace")
    ident = hashlib.sha1(text.encode("utf-8")).hexdigest()

    with write_lock():
        items = load_index()
        if items and items[0].get("id") == ident:
            return

        items = [item for item in items if item.get("id") != ident]

        directory = ensure_dir()
        payload_path = directory / ident
        payload_path.write_text(text, "utf-8")
        try:
            os.chmod(payload_path, 0o600)
        except OSError:
            pass
        items.insert(0, {"id": ident, "preview": preview_of(text), "time": int(time.time())})
        items = items[:MAX_ITEMS]
        save_index(items)
        prune(items)


def prune(items: list[dict] | None = None) -> None:
    keep = {item["id"] for item in (items if items is not None else load_index())}
    directory = state_dir()
    if not directory.is_dir():
        return
    for entry in directory.iterdir():
        if ID_RE.match(entry.name) and entry.name not in keep:
            try:
                entry.unlink()
            except OSError:
                pass


def cmd_list() -> None:
    items = load_index()
    prune(items)
    json.dump(items, sys.stdout, ensure_ascii=False, separators=(",", ":"))
    sys.stdout.write("\n")


def payload(ident: str) -> Path:
    return state_dir() / ident


def cmd_copy(ident: str) -> None:
    if not ID_RE.match(ident):
        return
    path = payload(ident)
    if not path.is_file():
        return
    text = path.read_text("utf-8")
    wl("wl-copy", input_bytes=text.encode("utf-8"))
    with write_lock():
        items = load_index()
        for item in items:
            if item.get("id") == ident:
                item["time"] = int(time.time())
                break
        items.sort(key=lambda item: item.get("id") != ident)
        save_index(items)


def cmd_remove(ident: str) -> None:
    if not ID_RE.match(ident):
        return
    with write_lock():
        items = [item for item in load_index() if item.get("id") != ident]
        save_index(items)
    try:
        payload(ident).unlink()
    except OSError:
        pass


def cmd_clear() -> None:
    with write_lock():
        items = load_index()
        save_index([])
    for item in items:
        try:
            payload(item["id"]).unlink()
        except OSError:
            pass


def cmd_watch() -> None:
    """Un solo vigilante activo: el segundo espera su turno."""
    directory = ensure_dir()
    handle = open(directory / "watch.lock", "w")
    try:
        fcntl.flock(handle, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except OSError:
        # Ya hay otro vigilante (por ejemplo, huérfano de un reinicio
        # caliente). Esperamos a que suelte el cerrojo y tomamos el relevo.
        fcntl.flock(handle, fcntl.LOCK_EX)

    # Si Quickshell muere, este proceso y wl-paste deben morir con él para no
    # dejar vigilantes huérfanos acumulándose.
    child: subprocess.Popen | None = None
    try:
        import ctypes
        import signal
        ctypes.CDLL("libc.so.6", use_errno=True).prctl(1, signal.SIGTERM)
    except Exception:
        signal = None

    if signal is not None:
        def stop(_signum, _frame):
            if child is not None and child.poll() is None:
                child.terminate()
            sys.exit(0)

        signal.signal(signal.SIGTERM, stop)
        signal.signal(signal.SIGINT, stop)

    child = subprocess.Popen(["wl-paste", "--watch", sys.executable,
                              str(Path(__file__).resolve()), "add"])
    child.wait()


def main() -> None:
    command = sys.argv[1] if len(sys.argv) > 1 else ""
    if command == "add":
        add()
    elif command == "list":
        cmd_list()
    elif command == "copy" and len(sys.argv) > 2:
        cmd_copy(sys.argv[2])
    elif command == "remove" and len(sys.argv) > 2:
        cmd_remove(sys.argv[2])
    elif command == "clear":
        cmd_clear()
    elif command == "watch":
        cmd_watch()


if __name__ == "__main__":
    main()
