#!/usr/bin/env python3
"""Historial de portapapeles de Dopamine (MIT).

Se apoya en wl-paste/wl-copy. El historial vive en
$XDG_STATE_HOME/dopamine/clipboard como un índice JSON y un archivo por
entrada: textos e imágenes. Las ofertas marcadas por gestores de contraseñas
se ignoran.

Uso:
    clipboard.py add            # llamar desde `wl-paste --watch`
    clipboard.py list           # JSON con las entradas
    clipboard.py copy <id>      # devuelve una entrada al portapapeles
    clipboard.py remove <id>
    clipboard.py clear
"""
from __future__ import annotations

import ctypes
import hashlib
import fcntl
import json
import os
import re
import signal
import struct
import subprocess
import sys
import time
from contextlib import contextmanager
from pathlib import Path

MAX_ITEMS = 40
MAX_BYTES = 200_000
MAX_IMAGES = 15
MAX_IMAGE_BYTES = 10_000_000
# En orden de preferencia: PNG no pierde calidad.
IMAGE_TYPES = ("image/png", "image/jpeg", "image/webp", "image/gif")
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


def paste(*args: str, limit: int) -> bytes:
    """Lee el portapapeles; vacío si supera el límite."""
    with subprocess.Popen(["wl-paste", *args], stdout=subprocess.PIPE,
                          stderr=subprocess.DEVNULL) as process:
        data = process.stdout.read(limit + 1)
        if len(data) > limit:
            process.kill()
            return b""
    return data


def image_info(data: bytes) -> tuple[str, int, int] | None:
    """Tipo y medidas según el contenido, no según lo que diga la app."""
    if data[:8] == b"\x89PNG\r\n\x1a\n" and len(data) >= 24:
        return "image/png", *struct.unpack(">II", data[16:24])
    if data[:6] in (b"GIF87a", b"GIF89a") and len(data) >= 10:
        return "image/gif", *struct.unpack("<HH", data[6:10])
    if data[:4] == b"RIFF" and data[8:12] == b"WEBP" and len(data) >= 30:
        if data[12:16] == b"VP8X":
            return ("image/webp", int.from_bytes(data[24:27], "little") + 1,
                    int.from_bytes(data[27:30], "little") + 1)
        if data[12:16] == b"VP8L":
            bits = int.from_bytes(data[21:25], "little")
            return "image/webp", (bits & 0x3FFF) + 1, (bits >> 14 & 0x3FFF) + 1
        width, height = struct.unpack("<HH", data[26:30])
        return "image/webp", width & 0x3FFF, height & 0x3FFF
    if data[:3] == b"\xff\xd8\xff":
        # Las medidas están en el primer segmento SOF.
        at = 2
        while at + 9 <= len(data) and data[at] == 0xFF:
            marker = data[at + 1]
            if marker == 0xFF:
                at += 1
                continue
            if 0xC0 <= marker <= 0xCF and marker not in (0xC4, 0xC8, 0xCC):
                height, width = struct.unpack(">HH", data[at + 5:at + 9])
                return "image/jpeg", width, height
            at += 2 + int.from_bytes(data[at + 2:at + 4], "big")
    return None


def read_text() -> tuple[bytes, dict] | None:
    raw = paste("--no-newline", limit=MAX_BYTES)
    if not raw.strip():
        return None
    text = raw.decode("utf-8", "replace")
    return text.encode("utf-8"), {"preview": preview_of(text)}


def read_image(kind: str) -> tuple[bytes, dict] | None:
    data = paste("--type", kind, limit=MAX_IMAGE_BYTES)
    info = image_info(data)
    if info is None:
        return None
    mime, width, height = info
    return data, {"preview": f"Imagen · {width} × {height}",
                  "type": mime, "size": len(data)}


def trim(items: list[dict]) -> list[dict]:
    """Aplica los dos límites: entradas en total e imágenes."""
    kept, images = [], 0
    for item in items:
        images += "type" in item
        if "type" not in item or images <= MAX_IMAGES:
            kept.append(item)
    return kept[:MAX_ITEMS]


def add() -> None:
    types = paste("--list-types", limit=MAX_BYTES).decode("utf-8", "replace")
    if "x-kde-passwordManagerHint" in types:
        return
    image = next((kind for kind in IMAGE_TYPES if kind in types.splitlines()), None)
    # Una hoja de cálculo ofrece texto e imagen: gana el texto. Un navegador
    # acompaña la imagen solo de HTML: gana la imagen.
    if "text/plain" in types or "UTF8_STRING" in types:
        entry = read_text()
    elif image:
        entry = read_image(image)
    elif "text/html" in types:
        entry = read_text()
    else:
        return
    if entry is None:
        return
    data, details = entry
    ident = hashlib.sha1(data).hexdigest()

    with write_lock():
        items = load_index()
        if items and items[0].get("id") == ident:
            return

        items = [item for item in items if item.get("id") != ident]

        directory = ensure_dir()
        payload_path = directory / ident
        payload_path.write_bytes(data)
        try:
            os.chmod(payload_path, 0o600)
        except OSError:
            pass
        items.insert(0, {"id": ident, **details, "time": int(time.time())})
        items = trim(items)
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
    kind = next((item.get("type") for item in load_index()
                 if item["id"] == ident), None)
    # wl-copy sigue vivo en segundo plano: no debe heredar nuestra salida.
    with open(path, "rb") as content:
        subprocess.run(["wl-copy", *(["--type", kind] if kind in IMAGE_TYPES else [])],
                       stdin=content, stdout=subprocess.DEVNULL,
                       stderr=subprocess.DEVNULL, check=False)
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


def die_with_parent() -> None:
    """Pide al sistema que cierre este proceso cuando muera su padre."""
    ctypes.CDLL("libc.so.6", use_errno=True).prctl(1, signal.SIGTERM)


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

    # Al recargar, la shell puede cerrar este proceso sin avisar. wl-paste se
    # ata a él para no quedarse suelto vigilando el portapapeles.
    die_with_parent()
    child = subprocess.Popen(["wl-paste", "--watch", sys.executable,
                              str(Path(__file__).resolve()), "add"],
                             preexec_fn=die_with_parent)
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
