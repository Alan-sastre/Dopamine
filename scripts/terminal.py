#!/usr/bin/env python3
"""Aplica ajustes de terminal gestionados por Dopamine (MIT).

Escribe ~/.config/dopamine/terminal/ghostty.conf y añade una línea
`config-file = ...` a ~/.config/ghostty/config si aún no está.
No elimina ni reescribe el resto de la configuración del usuario.
"""
from __future__ import annotations

import argparse
import os
from pathlib import Path

INCLUDE = "config-file = ~/.config/dopamine/terminal/ghostty.conf"


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--font", default="JetBrainsMono Nerd Font")
    parser.add_argument("--size", type=int, default=12)
    parser.add_argument("--opacity", type=float, default=0.95)
    parser.add_argument("--padding", type=int, default=12)
    args = parser.parse_args()

    home = Path(os.environ.get("HOME", str(Path.home())))
    config_dir = Path(os.environ.get("XDG_CONFIG_HOME") or home / ".config")
    managed = config_dir / "dopamine" / "terminal" / "ghostty.conf"
    ghostty = config_dir / "ghostty" / "config"

    managed.parent.mkdir(parents=True, exist_ok=True)
    managed.write_text(
        "\n".join([
            "# Generado por Dopamine — se puede regenerar desde Ajustes > Terminal",
            f"font-family = {args.font}",
            f"font-size = {args.size}",
            f"background-opacity = {max(0.1, min(1.0, args.opacity))}",
            f"window-padding-x = {max(0, args.padding)}",
            f"window-padding-y = {max(0, args.padding)}",
            "",
        ]),
        "utf-8",
    )

    ghostty.parent.mkdir(parents=True, exist_ok=True)
    existing = ghostty.read_text("utf-8") if ghostty.exists() else ""
    if "dopamine/terminal/ghostty.conf" not in existing:
        with ghostty.open("a", encoding="utf-8") as handle:
            if existing and not existing.endswith("\n"):
                handle.write("\n")
            handle.write("\n# Dopamine\n" + INCLUDE + "\n")


if __name__ == "__main__":
    main()
