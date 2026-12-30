#!/usr/bin/env python3
"""Lee el texto de una imagen con tesseract y lo copia, para Dopamine (MIT).

Todo ocurre en este equipo. La imagen es temporal y se borra al leerla.

Uso:
    ocr.py read <png>    # JSON {"text", "error"}; copia el texto si lo hay
    ocr.py status        # JSON {"available"}
"""
from __future__ import annotations

import csv
import json
import os
import shutil
import statistics
import subprocess
import sys
from pathlib import Path

READER = "tesseract"
LANGUAGES = ("spa", "eng")
# Una línea sin ninguna palabra clara es ruido del fondo.
MIN_CONFIDENCE = 50
PREVIEW_CHARS = 60


def languages() -> list[str]:
    """Idiomas instalados: los nuestros, o los que haya."""
    listed = subprocess.run([READER, "--list-langs"], capture_output=True, text=True,
                            check=False, timeout=5).stdout.splitlines()[1:]
    return [name for name in LANGUAGES if name in listed] \
        or [name for name in listed if name != "osd"]


def read_lines(image: bytes) -> list[dict]:
    """Líneas con su posición: hace falta para saltos y sangrías."""
    output = subprocess.run(
        [READER, "-", "-", "-l", "+".join(languages()), "tsv"], input=image,
        capture_output=True, check=True, timeout=25,
        # Un solo hilo por página: con más, tesseract suele ir más lento.
        env={**os.environ, "OMP_THREAD_LIMIT": "1"}).stdout.decode("utf-8", "replace")
    lines: dict[tuple, dict] = {}
    for row in csv.DictReader(output.splitlines(), delimiter="\t", quoting=csv.QUOTE_NONE):
        word = (row["text"] or "").strip()
        if row["level"] != "5" or not word:
            continue
        left, top = int(row["left"]), int(row["top"])
        line = lines.setdefault((row["block_num"], row["par_num"], row["line_num"]), {
            "words": [], "confidence": 0, "left": left, "right": left,
            "top": top, "bottom": top})
        line["words"].append(word)
        line["confidence"] = max(line["confidence"], float(row["conf"]))
        line["left"] = min(line["left"], left)
        line["right"] = max(line["right"], left + int(row["width"]))
        line["top"] = min(line["top"], top)
        line["bottom"] = max(line["bottom"], top + int(row["height"]))
    clear = [line for line in lines.values() if line["confidence"] >= MIN_CONFIDENCE]
    for line in clear:
        line["text"] = " ".join(line.pop("words"))
    return clear


def fixed_width(lines: list[dict]) -> float:
    """Ancho de carácter si la letra es de ancho fijo, como en el código; o 0."""
    widths = [(line["right"] - line["left"]) / len(line["text"])
              for line in lines if len(line["text"]) >= 6]
    if len(widths) < 2:
        return 0
    middle = statistics.median(widths)
    matching = sum(abs(width - middle) < middle * 0.05 for width in widths)
    # Se admite alguna línea suelta, como un borde leído por error.
    return middle if matching >= len(widths) * 0.8 else 0


def compose(lines: list[dict]) -> str:
    if not lines:
        return ""
    width = fixed_width(lines)
    margin = min(line["left"] for line in lines)
    height = statistics.median(line["bottom"] - line["top"] for line in lines)
    result = []
    for index, line in enumerate(lines):
        if index:
            previous = lines[index - 1]
            gap = line["top"] - previous["bottom"]
            # Hueco de una línea, o salto a otra columna.
            if gap > height * 1.1 or gap < -height:
                result.append("")
        # Solo el código lleva sangría: en un texto centrado estorbaría.
        indent = round((line["left"] - margin) / width) if width else 0
        result.append(" " * indent + line["text"])
    return "\n".join(result)


def copy(text: str) -> bool:
    # wl-copy sigue vivo en segundo plano: no debe heredar nuestra salida.
    try:
        return subprocess.run(
            ["wl-copy", "--type", "text/plain;charset=utf-8"], input=text.encode("utf-8"),
            check=False, timeout=5, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
        ).returncode == 0
    except (OSError, subprocess.TimeoutExpired):
        return False


def read(path: Path) -> dict:
    try:
        image = path.read_bytes()
    except OSError:
        return {"text": "", "error": "No se pudo leer la zona"}
    finally:
        path.unlink(missing_ok=True)
    if shutil.which(READER) is None:
        return {"text": "", "error": "Para copiar texto, instala tesseract"}
    try:
        text = compose(read_lines(image))
    except (OSError, ValueError, subprocess.SubprocessError):
        return {"text": "", "error": "No se pudo leer el texto"}
    if not text.strip():
        return {"text": "", "error": "No se encontró texto en esa zona"}
    if not copy(text):
        return {"text": "", "error": "Se leyó el texto, pero no se pudo copiar"}
    preview = " ".join(text.split())
    return {"text": preview if len(preview) <= PREVIEW_CHARS
            else preview[:PREVIEW_CHARS].rstrip() + "…", "error": ""}


def main() -> int:
    arguments = sys.argv[1:]
    if len(arguments) == 2 and arguments[0] == "read":
        print(json.dumps(read(Path(arguments[1])), ensure_ascii=False))
        return 0
    if arguments == ["status"]:
        print(json.dumps({"available": shutil.which(READER) is not None}))
        return 0
    print(__doc__, file=sys.stderr)
    return 2


if __name__ == "__main__":
    sys.exit(main())
