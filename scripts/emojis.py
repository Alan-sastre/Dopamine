#!/usr/bin/env python3
"""Lista de emojis para el lanzador de Dopamine (MIT).

Lee la que instala GTK 4, con nombres y palabras clave en español e inglés,
mediante las propias bibliotecas GLib del sistema. No se copia al proyecto.

Uso:
    emojis.py check  # código 0 si el sistema trae la lista
    emojis.py list   # JSON: [[emoji, nombre, palabras, es_variante], …]
"""
from __future__ import annotations

import ctypes
import json
import os
import sys
import unicodedata

SOURCE = b"/usr/share/gtk-4.0/emoji/es.gresource"
ENTRY = b"/org/gtk/libgtk/emoji/es.data"
# Por emoji: códigos, nombre y claves en inglés y en español, y grupo.
LAYOUT = b"a(aussasasu)"

TONE = 0x1F3FB
TONES = ("claro", "medio claro", "medio", "medio oscuro", "oscuro")
EMOJI_STYLE = 0xFE0F


def fold(text: str) -> str:
    decomposed = unicodedata.normalize("NFD", text.casefold())
    return "".join(char for char in decomposed if not unicodedata.combining(char))


def declare(library, name, result, *arguments):
    function = getattr(library, name)
    function.restype = result
    function.argtypes = arguments
    return function


def load() -> list:
    pointer, text, size = ctypes.c_void_p, ctypes.c_char_p, ctypes.c_size_t
    gio = ctypes.CDLL("libgio-2.0.so.0")
    glib = ctypes.CDLL("libglib-2.0.so.0")

    open_resource = declare(gio, "g_resource_load", pointer, text, pointer)
    lookup = declare(gio, "g_resource_lookup_data", pointer,
                     pointer, text, ctypes.c_int, pointer)
    type_new = declare(glib, "g_variant_type_new", pointer, text)
    from_bytes = declare(glib, "g_variant_new_from_bytes", pointer,
                         pointer, pointer, ctypes.c_int)
    is_normal = declare(glib, "g_variant_is_normal_form", ctypes.c_int, pointer)
    count = declare(glib, "g_variant_n_children", size, pointer)
    child = declare(glib, "g_variant_get_child_value", pointer, pointer, size)
    type_of = declare(glib, "g_variant_get_type_string", text, pointer)
    as_string = declare(glib, "g_variant_get_string", text, pointer, pointer)
    as_number = declare(glib, "g_variant_get_uint32", ctypes.c_uint32, pointer)

    resource = open_resource(SOURCE, None)
    data = lookup(resource, ENTRY, 0, None) if resource else None
    if not data:
        return []
    root = from_bytes(type_new(LAYOUT), data, 0)
    # Si GTK cambia el formato, mejor ninguna lista que una equivocada.
    if not is_normal(root):
        return []

    def unpack(value):
        kind = type_of(value)
        if kind == b"s":
            return as_string(value, None).decode("utf-8", "replace")
        if kind == b"u":
            return as_number(value)
        return [unpack(child(value, index)) for index in range(count(value))]

    return unpack(root)


def sequence(codes: list[int], tone: int | None) -> str:
    """Los sitios para el tono vienen como 0 o como el tono más claro."""
    if tone is not None:
        return "".join(chr(tone if code in (0, TONE) else code) for code in codes)
    # Sin tono, el 0 pide el aspecto de emoji y el otro sobra.
    return "".join(chr(code or EMOJI_STYLE) for code in codes if code != TONE)


def main() -> int:
    if sys.argv[1:] == ["check"]:
        return 0 if os.path.isfile(SOURCE) else 1
    if sys.argv[1:] != ["list"]:
        print(__doc__, file=sys.stderr)
        return 2

    plain, variants = [], []
    for codes, name_en, name_es, keys_en, keys_es, _group in load():
        name = name_es or name_en
        words = fold(" ".join([name_es, name_en, *keys_es, *keys_en]))
        plain.append([sequence(codes, None), name, words, False])
        if TONE in codes or 0 in codes:
            for offset, label in enumerate(TONES):
                variants.append([sequence(codes, TONE + offset),
                                 f"{name}, tono {label}",
                                 f"{words} tono piel {label}", True])
    json.dump(plain + variants, sys.stdout, ensure_ascii=False, separators=(",", ":"))
    return 0 if plain else 1


if __name__ == "__main__":
    sys.exit(main())
