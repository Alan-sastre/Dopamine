#!/usr/bin/env python3
"""Batería de los ratones Attack Shark (receptor USB 1d57).

    mouse.py watch    # una línea JSON por cada cambio

El kernel no expone esta batería. El ratón la anuncia solo, cada dos segundos
mientras está despierto, con el informe `03 <modelo> 40 <estado> <porcentaje>`.
Solo se escucha: nunca se le envía nada. Hace falta permiso de lectura sobre
/dev/hidraw*, que se da con una regla udev.

Termina cuando se cierra su entrada estándar, para no quedar suelto.

Dopamine · MIT.
"""
from __future__ import annotations

import json
import os
import select
import sys
import time
from pathlib import Path

SYS = Path("/sys/class/hidraw")
DEV = Path("/dev")
VENDOR = "00001D57"
RECEIVER = "0000FA60"
# Colección propia del fabricante que lleva el informe 3.
EVENTS = bytes.fromhex("050a0900a1018503")
SCAN_EVERY = 5
ASLEEP_AFTER = 8


def find() -> tuple[Path, bool] | None:
    """Ruta del canal de eventos y si va por cable, que tiene preferencia."""
    found = []
    for entry in SYS.glob("hidraw*"):
        try:
            uevent = (entry / "device/uevent").read_text()
            descriptor = (entry / "device/report_descriptor").read_bytes()
        except OSError:
            continue
        ids = next((line.partition("=")[2].upper().split(":")
                    for line in uevent.splitlines() if line.startswith("HID_ID=")), [])
        if len(ids) == 3 and ids[1] == VENDOR and EVENTS in descriptor:
            found.append((DEV / entry.name, ids[2] != RECEIVER))
    return max(found, key=lambda item: item[1], default=None)


def parse(report: bytes, wired: bool) -> dict | None:
    if len(report) < 5 or report[0] != 0x03 or report[2] != 0x40 or report[4] > 100:
        return None
    state, percent = report[3], report[4]
    if wired:
        return {"percent": 100 if state == 2 else percent, "charging": state != 2}
    return {"percent": percent, "charging": state == 3}


def watch() -> None:
    last = None

    def emit(state: str, **values) -> None:
        nonlocal last
        payload = {"state": state, **values}
        if payload != last:
            last = payload
            print(json.dumps(payload), flush=True)

    source, fd, heard, scanned = None, None, 0.0, float("-inf")
    while True:
        now = time.monotonic()
        if now - scanned >= SCAN_EVERY:
            scanned = now
            current = find()
            if fd is None or current != source:
                if fd is not None:
                    os.close(fd)
                source, fd, heard = current, None, now
                if source is None:
                    emit("absent")
                else:
                    try:
                        fd = os.open(source[0], os.O_RDONLY | os.O_NONBLOCK)
                    except PermissionError:
                        emit("denied")
                    except OSError:
                        emit("absent")
        if fd is not None and now - heard >= ASLEEP_AFTER:
            emit("asleep")

        ready = select.select([sys.stdin] + ([fd] if fd is not None else []), [], [], 2)[0]
        if sys.stdin in ready and not os.read(sys.stdin.fileno(), 64):
            return
        if fd in ready:
            try:
                report = os.read(fd, 64)
            except OSError:
                report = b""
            if not report:
                # Desenchufado: se vuelve a buscar en la próxima vuelta.
                os.close(fd)
                fd, scanned = None, now - SCAN_EVERY + 1
                continue
            values = parse(report, source[1])
            if values:
                heard = time.monotonic()
                emit("awake", **values)


if __name__ == "__main__":
    if sys.argv[1:] != ["watch"]:
        sys.exit(__doc__)
    try:
        watch()
    except (KeyboardInterrupt, BrokenPipeError):
        pass
