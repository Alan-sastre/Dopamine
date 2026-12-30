#!/usr/bin/env python3
"""Clima de Open-Meteo, sin cuenta ni clave.

    weather.py search <ciudad>              # JSON: coincidencias con su país
    weather.py forecast <latitud> <longitud>  # JSON: ahora, horas y días

Las coordenadas se redondean a una décima (unos 11 km) antes de salir del
equipo. Si algo falla devuelve el motivo: "network", "limit" o "service".

Dopamine · MIT.
"""
from __future__ import annotations

import http.client
import json
import math
import signal
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

SEARCH_URL = "https://geocoding-api.open-meteo.com/v1/search"
FORECAST_URL = "https://api.open-meteo.com/v1/forecast"
TIMEOUT = 12
MAX_BYTES = 512 * 1024


def emit(payload: dict) -> None:
    json.dump(payload, sys.stdout, ensure_ascii=False, separators=(",", ":"))
    sys.stdout.write("\n")


def fetch(url: str, params: dict) -> dict:
    query = urllib.parse.urlencode(params)
    with urllib.request.urlopen(f"{url}?{query}", timeout=TIMEOUT) as response:
        data = json.loads(response.read(MAX_BYTES))
    if not isinstance(data, dict):
        raise ValueError("respuesta inesperada")
    return data


def number(value) -> float | None:
    if isinstance(value, bool) or not isinstance(value, (int, float)):
        return None
    return value if math.isfinite(value) else None


def text(value) -> str:
    return value.strip() if isinstance(value, str) else ""


def coarse(value: float) -> float:
    return round(value, 1) + 0.0


def search(name: str) -> dict:
    data = fetch(SEARCH_URL, {"name": name, "count": 6, "language": "es", "format": "json"})
    places = []
    for item in data.get("results") or []:
        latitude, longitude = number(item.get("latitude")), number(item.get("longitude"))
        if not text(item.get("name")) or latitude is None or longitude is None:
            continue
        region, country = text(item.get("admin1")), text(item.get("country"))
        places.append({
            "name": text(item["name"]),
            "area": ", ".join(part for part in (region, country) if part),
            "latitude": coarse(latitude),
            "longitude": coarse(longitude),
        })
    return {"ok": True, "places": places}


def rows(block, fields: dict[str, str]) -> list[dict]:
    """Convierte las columnas del servicio en filas; descarta las incompletas."""
    block = block if isinstance(block, dict) else {}
    columns = {key: block.get(source) or [] for key, source in fields.items()}
    result = []
    for index, moment in enumerate(block.get("time") or []):
        row = {key: number(values[index]) if index < len(values) else None
               for key, values in columns.items()}
        if isinstance(moment, str) and all(
                value is not None for key, value in row.items() if key != "rain"):
            result.append({"time": moment, **row})
    return result


def forecast(latitude: float, longitude: float) -> dict:
    data = fetch(FORECAST_URL, {
        "latitude": coarse(latitude),
        "longitude": coarse(longitude),
        "current": "temperature_2m,apparent_temperature,relative_humidity_2m,"
                   "weather_code,wind_speed_10m,is_day",
        "hourly": "temperature_2m,weather_code,is_day,precipitation_probability",
        "forecast_hours": 13,
        "daily": "weather_code,temperature_2m_max,temperature_2m_min,"
                 "precipitation_probability_max",
        "forecast_days": 5,
        "timezone": "auto",
    })
    current = data.get("current") if isinstance(data.get("current"), dict) else {}
    now = {
        "temperature": number(current.get("temperature_2m")),
        "code": number(current.get("weather_code")),
        "day": current.get("is_day") != 0,
        "feels": number(current.get("apparent_temperature")),
        "humidity": number(current.get("relative_humidity_2m")),
        "wind": number(current.get("wind_speed_10m")),
    }
    if now["temperature"] is None or now["code"] is None:
        raise ValueError("faltan datos")
    return {
        "ok": True,
        "readAt": int(time.time()),
        "offset": number(data.get("utc_offset_seconds")) or 0,
        "now": now,
        "hours": rows(data.get("hourly"), {
            "temperature": "temperature_2m", "code": "weather_code", "day": "is_day",
            "rain": "precipitation_probability"}),
        "days": rows(data.get("daily"), {
            "code": "weather_code", "max": "temperature_2m_max", "min": "temperature_2m_min",
            "rain": "precipitation_probability_max"}),
    }


def main() -> int:
    args = sys.argv[1:]
    # Tope total: el de urllib no cubre la resolución de nombres.
    signal.alarm(TIMEOUT * 2)
    try:
        if len(args) == 2 and args[0] == "search":
            emit(search(args[1]))
        elif len(args) == 3 and args[0] == "forecast":
            emit(forecast(float(args[1]), float(args[2])))
        else:
            print(__doc__, file=sys.stderr)
            return 2
    except urllib.error.HTTPError as error:
        emit({"ok": False, "reason": "limit" if error.code == 429 else "service"})
    except (OSError, http.client.HTTPException):
        emit({"ok": False, "reason": "network"})
    except (ValueError, TypeError, AttributeError, KeyError):
        emit({"ok": False, "reason": "service"})
    return 0


if __name__ == "__main__":
    sys.exit(main())
