#!/usr/bin/env python3
"""Proceso que hay detrás de un icono de la bandeja del sistema.

    tray.py info  <id> <tooltip>   # {"pid": 123, "name": "discord"}
    tray.py close <id> <tooltip>   # cierre normal; espera a que termine
    tray.py kill  <id> <tooltip>   # cierre forzado

Quickshell no dice a qué proceso pertenece un icono, así que se busca en
D-Bus. Si coinciden varios procesos distintos no se elige ninguno: cerrar el
equivocado sería peor que no cerrar.

Dopamine · MIT.
"""
from __future__ import annotations

import json
import os
import signal
import subprocess
import sys
import time
from pathlib import Path

WATCHER = "org.kde.StatusNotifierWatcher"
ITEM = "org.kde.StatusNotifierItem"
# Intermediarios que hablan en nombre de la aplicación, no la aplicación.
PROXIES = {"xdg-dbus-proxy", "snixembed", "xembedsniproxy", "quickshell", "qs"}
CLOSE_WAIT = 4


def bus(*args: str):
    done = subprocess.run(["busctl", "--user", "--json=short", *args],
                          capture_output=True, text=True, timeout=3)
    return json.loads(done.stdout)["data"] if done.returncode == 0 else None


def read(pid: int, name: str) -> str:
    try:
        return Path(f"/proc/{pid}/{name}").read_text().strip()
    except OSError:
        return ""


def running(pid: int) -> bool:
    # Un proceso terminado sigue en la lista como «Z» hasta que lo recogen.
    state = read(pid, "stat").rpartition(")")[2].split()
    return bool(state) and state[0] not in "ZX"


def find(wanted: str, tooltip: str) -> dict:
    items = bus("get-property", WATCHER, "/StatusNotifierWatcher", WATCHER,
                "RegisteredStatusNotifierItems") or []
    matches: dict[int, str] = {}
    for entry in items:
        name, slash, path = entry.partition("/")
        path = slash + path or "/StatusNotifierItem"
        if bus("get-property", name, path, ITEM, "Id") != wanted:
            continue
        pid = (bus("call", "org.freedesktop.DBus", "/org/freedesktop/DBus",
                   "org.freedesktop.DBus", "GetConnectionUnixProcessID", "s", name) or [0])[0]
        if pid > 1:
            hint = bus("get-property", name, path, ITEM, "ToolTip")
            matches[pid] = hint[2] if hint else ""
    if len(matches) > 1:
        matches = {pid: text for pid, text in matches.items() if text == tooltip}
    if len(matches) != 1:
        return {"reason": "ambiguous" if matches else "missing"}
    pid = next(iter(matches))
    comm = read(pid, "comm")
    try:
        owned = os.stat(f"/proc/{pid}").st_uid == os.getuid()
    except OSError:
        return {"reason": "missing"}
    if not owned or comm in PROXIES or pid == os.getppid():
        return {"reason": "protected"}
    return {"pid": pid, "name": comm}


def main() -> int:
    if len(sys.argv) != 4 or sys.argv[1] not in ("info", "close", "kill"):
        print(__doc__, file=sys.stderr)
        return 2
    action, wanted, tooltip = sys.argv[1:]
    try:
        report = find(wanted, tooltip)
        if action != "info" and "pid" in report:
            pid = report["pid"]
            os.kill(pid, signal.SIGTERM if action == "close" else signal.SIGKILL)
            deadline = time.monotonic() + CLOSE_WAIT
            while running(pid) and time.monotonic() < deadline:
                time.sleep(0.1)
            if running(pid):
                report["reason"] = "alive"
    except ProcessLookupError:
        pass  # Ya se había cerrado.
    except (OSError, subprocess.SubprocessError, ValueError, KeyError):
        report = {"reason": "missing"}
    print(json.dumps(report))
    return 0


if __name__ == "__main__":
    sys.exit(main())
