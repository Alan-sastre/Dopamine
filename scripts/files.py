#!/usr/bin/env python3
"""Búsqueda de archivos por nombre para el lanzador de Dopamine (MIT).

Recorre la carpeta personal con `fd`, sin índice. Deja fuera lo oculto y lo
que ignora Git. No distingue mayúsculas ni tildes y no guarda nada.

Uso:
    files.py check           # código 0 si se puede buscar
    files.py search <texto>  # JSON: {"query", "total", "items"}
"""
from __future__ import annotations

import json
import os
import re
import shutil
import stat
import subprocess
import sys
import unicodedata
from pathlib import Path

LIMIT = 60
EXCLUDED = ("node_modules", "__pycache__")
VARIANTS = {"a": "aáàäâãå", "e": "eéèëê", "i": "iíìïî", "o": "oóòöôõ",
            "u": "uúùüû", "n": "nñ", "c": "cç"}


def fold(text: str) -> str:
    decomposed = unicodedata.normalize("NFD", text.casefold())
    return "".join(char for char in decomposed if not unicodedata.combining(char))


def pattern_for(term: str) -> str:
    """Expresión para fd que acepta cada letra con o sin tilde."""
    parts = []
    for char in term:
        if char in VARIANTS:
            parts.append(f"[{VARIANTS[char]}]\\p{{M}}*")
        else:
            parts.append(re.escape(char))
    return "".join(parts)


def find(terms: list[str], home: str) -> list[str]:
    command = ["fd", "--ignore-case", "--absolute-path", "--print0", "--color=never"]
    for name in EXCLUDED:
        command += ["--exclude", name]
    # El término más largo es el que más descarta; el resto se filtra aquí.
    command += ["--", pattern_for(max(terms, key=len)), home]
    output = subprocess.run(command, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL,
                            check=False, timeout=15).stdout
    paths = []
    for raw in output.split(b"\0"):
        try:
            path = raw.decode("utf-8").rstrip("/")
        except UnicodeDecodeError:
            continue
        if path and (len(terms) == 1 or all(
                term in fold(os.path.basename(path)) for term in terms)):
            paths.append(path)
    return paths


def describe(paths: list[str], home: str) -> list[dict]:
    items = []
    for path in paths:
        try:
            info = os.stat(path)
        except OSError:
            continue
        folder = os.path.relpath(os.path.dirname(path), home)
        items.append({
            "name": os.path.basename(path),
            "path": path,
            "folder": "Carpeta personal" if folder == "." else folder,
            "dir": stat.S_ISDIR(info.st_mode),
            "time": int(info.st_mtime),
        })
    items.sort(key=lambda item: -item["time"])
    return items


def search(text: str) -> dict:
    query = fold(text.strip())
    result = {"query": text, "total": 0, "items": []}
    if len(query) < 2:
        return result
    home = str(Path.home())
    paths = find(query.split(), home)
    # Primero los que empiezan por lo escrito; solo se consulta la fecha de
    # los demás si hacen falta para llenar la lista.
    leading, others = [], []
    for path in paths:
        starts = fold(os.path.basename(path)).startswith(query)
        (leading if starts else others).append(path)
    items = describe(leading, home)[:LIMIT]
    if len(items) < LIMIT:
        items += describe(others, home)[:LIMIT - len(items)]
    result["total"] = len(paths)
    result["items"] = items
    return result


def main() -> int:
    if sys.argv[1:] == ["check"]:
        return 0 if shutil.which("fd") else 1
    if len(sys.argv) != 3 or sys.argv[1] != "search":
        print(__doc__, file=sys.stderr)
        return 2
    try:
        result = search(sys.argv[2])
    except (OSError, subprocess.TimeoutExpired):
        result = {"query": sys.argv[2], "total": 0, "items": [], "failed": True}
    print(json.dumps(result, ensure_ascii=False, separators=(",", ":")))
    return 0


if __name__ == "__main__":
    sys.exit(main())
