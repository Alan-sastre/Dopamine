#!/usr/bin/env python3
"""Actividad de GitHub de un perfil público, sin token ni API.

Lee la cuadrícula de contribuciones que GitHub publica en
https://github.com/users/<usuario>/contributions y devuelve un resumen en
JSON por stdout. Si la red falla, conserva el motivo para que la interfaz
pueda distinguir "sin conexión" de "usuario inexistente".

Dopamine · MIT.
"""
from __future__ import annotations

import datetime as dt
import json
import re
import sys
import urllib.error
import urllib.parse
import urllib.request

USER_AGENT = "dopamine-quickshell/1.0"


def emit(payload: dict) -> None:
    json.dump(payload, sys.stdout, separators=(",", ":"))
    sys.stdout.write("\n")


def fail(reason: str) -> None:
    emit({"available": False, "reason": reason})


def parse_page(html: str) -> tuple[dict[str, int], dict[str, int]]:
    """Devuelve niveles (0-4) y recuentos por fecha."""
    levels: dict[str, int] = {}
    counts: dict[str, int] = {}
    dates_by_id: dict[str, str] = {}

    for tag in re.findall(r"<td\b[^>]*>", html):
        date = re.search(r'data-date="(\d{4}-\d{2}-\d{2})"', tag)
        level = re.search(r'data-level="([0-4])"', tag)
        ident = re.search(r'id="(contribution-day-component-\d+-\d+)"', tag)
        if not (date and level):
            continue
        day = date.group(1)
        levels[day] = int(level.group(1))
        if ident:
            dates_by_id[ident.group(1)] = day

    for match in re.finditer(
        r'<tool-tip\b[^>]*\bfor="([^"]+)"[^>]*>([^<]*)</tool-tip>', html
    ):
        day = dates_by_id.get(match.group(1))
        if day is None:
            continue
        text = match.group(2).strip()
        if text.lower().startswith("no contributions"):
            counts[day] = 0
            continue
        number = re.match(r"(\d+)", text)
        if number:
            counts[day] = int(number.group(1))

    return levels, counts


def build_weeks(levels: dict[str, int]) -> list[list[int | None]]:
    """Semanas de domingo a sábado; None fuera del rango publicado."""
    days = sorted(levels)
    if not days:
        return []
    first = dt.date.fromisoformat(days[0])
    last = dt.date.fromisoformat(days[-1])
    start = first - dt.timedelta(days=(first.weekday() + 1) % 7)

    weeks: list[list[int | None]] = []
    week: list[int | None] = []
    cursor = start
    while cursor <= last:
        week.append(levels.get(cursor.isoformat()))
        if len(week) == 7:
            weeks.append(week)
            week = []
        cursor += dt.timedelta(days=1)
    if week:
        weeks.append(week + [None] * (7 - len(week)))
    return weeks


def main() -> None:
    user = sys.argv[1].strip() if len(sys.argv) > 1 else ""
    if not user:
        fail("no-user")
        return

    url = f"https://github.com/users/{urllib.parse.quote(user, safe='')}/contributions"
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    try:
        with urllib.request.urlopen(request, timeout=15) as response:
            html = response.read().decode("utf-8", "replace")
    except urllib.error.HTTPError as error:
        fail("user" if error.code == 404 else "network")
        return
    except Exception:
        fail("network")
        return

    levels, counts = parse_page(html)
    if not levels:
        fail("user")
        return

    today = dt.date.today()
    today_key = today.isoformat()

    total = sum(counts.get(day, levels[day]) for day in levels)
    today_count = counts.get(today_key, 0)

    streak = 0
    cursor = today if today_count > 0 else today - dt.timedelta(days=1)
    while counts.get(cursor.isoformat(), 0) > 0:
        streak += 1
        cursor -= dt.timedelta(days=1)

    busiest_day = max(levels, key=lambda day: counts.get(day, 0))
    busiest = counts.get(busiest_day, 0)

    emit(
        {
            "available": True,
            "user": user,
            "total": total,
            "today": today_count,
            "streak": streak,
            "busiest": busiest,
            "busiestDate": busiest_day,
            "weeks": build_weeks(levels),
        }
    )


if __name__ == "__main__":
    main()
