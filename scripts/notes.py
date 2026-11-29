#!/usr/bin/env python3
"""Notas y tareas de Dopamine (MIT).

Guarda una lista JSON en $XDG_STATE_HOME/dopamine/notes.json.
Uso:
    notes.py list
    notes.py add <texto>
    notes.py toggle <id>
    notes.py remove <id>
    notes.py clear-done
"""
from __future__ import annotations

import json
import os
import sys
import time
from pathlib import Path


def state_dir() -> Path:
    base = os.environ.get("XDG_STATE_HOME") or str(Path.home() / ".local/state")
    return Path(base) / "dopamine"


def store_path() -> Path:
    return state_dir() / "notes.json"


def load() -> list[dict]:
    try:
        data = json.loads(store_path().read_text("utf-8"))
    except Exception:
        return []
    if not isinstance(data, list):
        return []
    return [item for item in data if isinstance(item, dict) and item.get("id")]


def save(items: list[dict]) -> None:
    directory = state_dir()
    directory.mkdir(parents=True, exist_ok=True)
    tmp = store_path().with_suffix(".tmp")
    tmp.write_text(json.dumps(items, ensure_ascii=False, indent=2), "utf-8")
    os.replace(tmp, store_path())
    os.chmod(store_path(), 0o600)


def add(text: str) -> None:
    text = " ".join(text.split()).strip()
    if not text:
        return
    items = load()
    items.insert(0, {
        "id": f"{int(time.time() * 1000):x}",
        "text": text[:500],
        "done": False,
        "created": int(time.time()),
    })
    save(items[:200])


def toggle(ident: str) -> None:
    items = load()
    for item in items:
        if item.get("id") == ident:
            item["done"] = not item.get("done", False)
            break
    save(items)


def remove(ident: str) -> None:
    save([item for item in load() if item.get("id") != ident])


def clear_done() -> None:
    save([item for item in load() if not item.get("done", False)])


def main() -> None:
    command = sys.argv[1] if len(sys.argv) > 1 else "list"
    if command == "list":
        json.dump(load(), sys.stdout, ensure_ascii=False, separators=(",", ":"))
        sys.stdout.write("\n")
    elif command == "add" and len(sys.argv) > 2:
        add(sys.argv[2])
    elif command == "toggle" and len(sys.argv) > 2:
        toggle(sys.argv[2])
    elif command == "remove" and len(sys.argv) > 2:
        remove(sys.argv[2])
    elif command == "clear-done":
        clear_done()


if __name__ == "__main__":
    main()
