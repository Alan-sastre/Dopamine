#!/usr/bin/env python3
"""Guarda y copia capturas de pantalla para Dopamine (MIT).

Las imágenes van a la subcarpeta «Capturas» de la carpeta de imágenes, con el
nombre captura-AAAAMMDD-HHMMSS.png. Nunca se sobrescribe un archivo.

Uso:
    capture.py store <png>       # guarda un recorte temporal y lo borra
    capture.py copy <png>        # copia un recorte temporal sin guardarlo y lo borra
    capture.py screen <monitor>  # captura un monitor entero con grim

Escribe una línea JSON: {"path", "copied", "error"}. `path` queda vacío si no
se pudo guardar o no se pidió; en el primer caso se intenta copiar igualmente.
"""
from __future__ import annotations

import errno
import json
import os
import subprocess
import sys
import time
from pathlib import Path

PNG_MAGIC = b"\x89PNG\r\n\x1a\n"
REASONS = {
    errno.EACCES: "sin permiso para escribir en la carpeta",
    errno.EROFS: "la carpeta es de solo lectura",
    errno.ENOSPC: "no queda espacio en el disco",
}


def pictures_dir() -> Path:
    configured = os.environ.get("XDG_PICTURES_DIR")
    if not configured:
        try:
            configured = subprocess.run(
                ["xdg-user-dir", "PICTURES"], capture_output=True, text=True, check=False
            ).stdout.strip()
        except OSError:
            configured = ""
    return Path(configured) if configured else Path.home() / "Pictures"


def save(data: bytes) -> Path:
    directory = pictures_dir() / "Capturas"
    directory.mkdir(parents=True, exist_ok=True)
    stem = time.strftime("captura-%Y%m%d-%H%M%S")
    for attempt in range(1, 100):
        path = directory / (f"{stem}.png" if attempt == 1 else f"{stem}-{attempt}.png")
        try:
            handle = open(path, "xb")
        except FileExistsError:
            continue
        try:
            with handle:
                handle.write(data)
        except OSError:
            # Disco lleno: mejor ningún archivo que uno a medias.
            path.unlink(missing_ok=True)
            raise
        return path
    raise FileExistsError("demasiadas capturas en el mismo segundo")


def copy(data: bytes) -> bool:
    # wl-copy sigue vivo en segundo plano: no debe heredar nuestra salida.
    try:
        return subprocess.run(
            ["wl-copy", "--type", "image/png"], input=data, check=False, timeout=5,
            stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
        ).returncode == 0
    except (OSError, subprocess.TimeoutExpired):
        return False


def take(mode: str, argument: str) -> bytes:
    if mode in ("store", "copy"):
        path = Path(argument)
        try:
            return path.read_bytes()
        finally:
            path.unlink(missing_ok=True)
    return subprocess.run(
        ["grim", "-o", argument, "-"], capture_output=True, check=True, timeout=10
    ).stdout


def main() -> int:
    if len(sys.argv) != 3 or sys.argv[1] not in ("store", "copy", "screen"):
        print(__doc__, file=sys.stderr)
        return 2

    result = {"path": "", "copied": False, "error": ""}
    try:
        data = take(sys.argv[1], sys.argv[2])
    except (OSError, subprocess.SubprocessError):
        data = b""
    if not data.startswith(PNG_MAGIC):
        result["error"] = "No se pudo capturar la pantalla"
        print(json.dumps(result, ensure_ascii=False))
        return 1

    result["copied"] = copy(data)
    if sys.argv[1] == "copy":
        if not result["copied"]:
            result["error"] = "No se pudo copiar la captura"
        print(json.dumps(result, ensure_ascii=False))
        return 0
    try:
        result["path"] = str(save(data))
    except OSError as error:
        reason = REASONS.get(error.errno, error.strerror or str(error))
        result["error"] = ("Captura copiada, pero no guardada: " if result["copied"]
                           else "No se pudo guardar ni copiar la captura: ") + reason
    print(json.dumps(result, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
