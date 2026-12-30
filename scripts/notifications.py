#!/usr/bin/env python3
"""Historial y aplicaciones silenciadas para las notificaciones de Dopamine.

El estado vive en $XDG_STATE_HOME/dopamine/notifications.json con la forma
{"history": [...], "muted": [...]}. Las escrituras son atómicas y usan un
bloqueo para que varias notificaciones seguidas no se pisen entre sí.

Uso:
    notifications.py list
    notifications.py add            # lee el JSON de la entrada estándar
    notifications.py clear-history
    notifications.py mute <app>
    notifications.py unmute <app>
"""
from __future__ import annotations

import fcntl
import json
import os
import sys
import time
from contextlib import contextmanager
from pathlib import Path

MAX_HISTORY = 60


def state_path() -> Path:
    base = os.environ.get("XDG_STATE_HOME") or str(Path.home() / ".local/state")
    return Path(base) / "dopamine" / "notifications.json"


def ensure_dir() -> Path:
    directory = state_path().parent
    directory.mkdir(parents=True, exist_ok=True, mode=0o700)
    return directory


@contextmanager
def write_lock():
    directory = ensure_dir()
    with open(directory / "notifications.lock", "w") as handle:
        fcntl.flock(handle, fcntl.LOCK_EX)
        yield


def load() -> dict:
    try:
        data = json.loads(state_path().read_text("utf-8"))
    except Exception:
        data = {}
    if not isinstance(data, dict):
        data = {}
    history = data.get("history")
    muted = data.get("muted")
    return {
        "history": history if isinstance(history, list) else [],
        "muted": [str(app) for app in muted if app] if isinstance(muted, list) else [],
    }


def save(data: dict) -> None:
    directory = ensure_dir()
    tmp = state_path().with_suffix(".tmp")
    tmp.write_text(json.dumps(data, ensure_ascii=False, separators=(",", ":")), "utf-8")
    try:
        os.chmod(tmp, 0o600)
    except OSError:
        pass
    os.replace(tmp, state_path())


def clean_record(raw: object) -> dict | None:
    if not isinstance(raw, dict):
        return None
    app = str(raw.get("appName") or "Notificación")
    urgency = raw.get("urgency")
    return {
        "id": str(raw.get("id") or ""),
        "appName": app[:120],
        "appIcon": str(raw.get("appIcon") or "")[:240],
        "summary": str(raw.get("summary") or "")[:240],
        "body": str(raw.get("body") or "")[:1200],
        "urgency": int(urgency) if urgency is not None else 1,
        "time": int(raw.get("time") or time.time() * 1000),
    }


def add(payload: str) -> None:
    try:
        record = clean_record(json.loads(payload))
    except Exception:
        record = None
    if not record:
        return
    with write_lock():
        data = load()
        history = [item for item in data["history"]
                   if not (record["id"] and str(item.get("id")) == record["id"])]
        history.insert(0, record)
        data["history"] = history[:MAX_HISTORY]
        save(data)


def clear_history() -> None:
    with write_lock():
        data = load()
        data["history"] = []
        save(data)


def set_muted(app: str, muted: bool) -> None:
    app = app.strip()
    if not app:
        return
    with write_lock():
        data = load()
        muted_apps = [item for item in data["muted"] if item != app]
        if muted:
            muted_apps.append(app)
        data["muted"] = muted_apps[:120]
        save(data)


def main() -> None:
    command = sys.argv[1] if len(sys.argv) > 1 else "list"
    arg = sys.argv[2] if len(sys.argv) > 2 else ""

    if command == "add":
        add(sys.stdin.buffer.read().decode("utf-8", "replace"))
    elif command == "clear-history":
        clear_history()
    elif command == "mute":
        set_muted(arg, True)
    elif command == "unmute":
        set_muted(arg, False)
    else:
        json.dump(load(), sys.stdout, ensure_ascii=False, separators=(",", ":"))
        sys.stdout.write("\n")


if __name__ == "__main__":
    main()
