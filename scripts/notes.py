#!/usr/bin/env python3
"""Notas y tareas de Dopamine (MIT).

El estado vive en $XDG_STATE_HOME/dopamine/notes.json. Borrar una nota la
mueve a la papelera; solo `purge` y `empty-trash` la eliminan de verdad.
`add` lee el texto de la entrada estándar.
"""
from __future__ import annotations

import json
import os
import sys
import time
from pathlib import Path

MAX_ITEMS = 300


def state_file() -> Path:
    base = os.environ.get("XDG_STATE_HOME") or str(Path.home() / ".local/state")
    return Path(base) / "dopamine" / "notes.json"


def normalize(item: dict) -> dict:
    item.setdefault("done", False)
    item.setdefault("deleted", False)
    item.setdefault("deletedAt", 0)
    return item


def load() -> list[dict]:
    try:
        data = json.loads(state_file().read_text("utf-8"))
    except Exception:
        return []
    if not isinstance(data, list):
        return []
    return [normalize(item) for item in data if isinstance(item, dict)]


def save(items: list[dict]) -> None:
    path = state_file()
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_suffix(".tmp")
    tmp.write_text(json.dumps(items, ensure_ascii=False, indent=2), "utf-8")
    os.chmod(tmp, 0o600)
    os.replace(tmp, path)


def add(text: str) -> None:
    text = text.strip()[:500]
    if not text:
        return
    items = load()
    items.insert(0, {
        "id": format(time.time_ns() // 1_000_000, "x"),
        "text": text,
        "done": False,
        "deleted": False,
        "deletedAt": 0,
        "created": int(time.time()),
    })
    save(items[:MAX_ITEMS])


def toggle(ident: str) -> None:
    items = load()
    for item in items:
        if item.get("id") == ident and not item.get("deleted"):
            item["done"] = not item.get("done", False)
            break
    save(items)


def remove(ident: str) -> None:
    items = load()
    for item in items:
        if item.get("id") == ident and not item.get("deleted"):
            item["deleted"] = True
            item["deletedAt"] = int(time.time())
            break
    save(items)


def restore(ident: str) -> None:
    items = load()
    for item in items:
        if item.get("id") == ident and item.get("deleted"):
            item["deleted"] = False
            item["deletedAt"] = 0
            break
    save(items)


def purge(ident: str) -> None:
    save([item for item in load() if item.get("id") != ident])


def clear_done() -> None:
    items = load()
    now = int(time.time())
    for item in items:
        if item.get("done") and not item.get("deleted"):
            item["deleted"] = True
            item["deletedAt"] = now
    save(items)


def empty_trash() -> None:
    save([item for item in load() if not item.get("deleted")])


def main() -> None:
    command = sys.argv[1] if len(sys.argv) > 1 else "list"
    ident = sys.argv[2] if len(sys.argv) > 2 else ""

    if command == "list":
        json.dump(load(), sys.stdout, ensure_ascii=False, separators=(",", ":"))
        sys.stdout.write("\n")
    elif command == "add":
        add(sys.stdin.buffer.read().decode("utf-8", "replace"))
    elif command == "toggle":
        toggle(ident)
    elif command == "remove":
        remove(ident)
    elif command == "restore":
        restore(ident)
    elif command == "purge":
        purge(ident)
    elif command == "clear-done":
        clear_done()
    elif command == "empty-trash":
        empty_trash()


if __name__ == "__main__":
    main()
