#!/usr/bin/env python3
"""Fondos de imagen y de vídeo.

awww muestra siempre una imagen: el propio fondo o, si es un vídeo, uno de sus
fotogramas. mpvpaper reproduce el vídeo encima. Así la paleta se lee igual en
los dos casos y awww recuerda el último fondo al iniciar sesión.

Uso:
    wallpaper.py stills             lee rutas de la entrada estándar y escribe
                                    «ruta<TAB>imagen para mostrarla»
    wallpaper.py apply RUTA TRANSICIÓN
    wallpaper.py restore            reanuda el vídeo del último fondo
"""
import hashlib
import os
import re
import shutil
import subprocess
import sys
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

VIDEO_EXTENSIONS = {".mp4", ".webm", ".mkv"}
CACHE = Path(os.environ.get("XDG_CACHE_HOME") or Path.home() / ".cache") / "dopamine/wallpapers"
MPV_OPTIONS = "no-audio loop hwdec=auto panscan=1.0"


def is_video(path):
    return Path(path).suffix.lower() in VIDEO_EXTENSIONS


def video_link(still):
    """Enlace al vídeo del que salió el fotograma."""
    return still.with_suffix(".video")


def make_still(video):
    """Fotograma del vídeo, guardado en caché; None si no se puede leer."""
    try:
        modified = os.stat(video).st_mtime_ns
    except OSError:
        return None
    digest = hashlib.sha1(os.fsencode(f"{video}:{modified}")).hexdigest()[:10]
    still = CACHE / f"{Path(video).stem[:60]}-{digest}.jpg"
    link = video_link(still)
    if still.exists() and link.is_symlink():
        return still

    CACHE.mkdir(parents=True, exist_ok=True)
    partial = still.with_suffix(f".{os.getpid()}.part")
    try:
        # `thumbnail` evita los fotogramas poco representativos, como un fundido en negro.
        subprocess.run(
            ["ffmpeg", "-v", "error", "-nostdin", "-y", "-i", video, "-vf", "thumbnail=30",
             "-frames:v", "1", "-q:v", "2", "-f", "image2", "-update", "1", str(partial)],
            check=True, timeout=30, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        link.unlink(missing_ok=True)
        link.symlink_to(video)
        partial.replace(still)
    except (OSError, subprocess.SubprocessError):
        return None
    finally:
        partial.unlink(missing_ok=True)
    return still


def stills():
    paths = [line for line in sys.stdin.read().split("\n") if line]
    # Sin estos programas los vídeos no se pueden usar: no se ofrecen.
    playable = shutil.which("mpvpaper") and shutil.which("ffmpeg")

    def preview(path):
        if not is_video(path):
            return path
        return make_still(path) if playable else None

    with ThreadPoolExecutor(max_workers=4) as pool:
        for path, still in zip(paths, pool.map(preview, paths)):
            if still:
                print(f"{path}\t{still}")


def play(video):
    subprocess.Popen(
        ["mpvpaper", "-o", MPV_OPTIONS, "*", video], start_new_session=True,
        stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def apply(path, transition):
    image = make_still(path) if is_video(path) else path
    if not image:
        sys.exit(f"No se pudo leer el vídeo: {path}")
    subprocess.run(
        ["awww", "img", str(image), "--transition-type", transition,
         "--transition-duration", "1.2", "--transition-fps", "60", "--resize", "crop"],
        check=True)
    subprocess.run(["pkill", "-x", "mpvpaper"], check=False)
    if is_video(path):
        play(path)


def restore():
    # Al iniciar sesión, awww puede tardar en mostrar el último fondo. Hay que
    # esperarlo: la última ventana en abrirse queda encima.
    for _ in range(20):
        result = subprocess.run(["awww", "query"], capture_output=True, text=True, check=False)
        match = re.search(r"currently displaying:\s*image:\s*(.+)$", result.stdout, re.M)
        if match:
            break
        time.sleep(0.5)
    else:
        return
    still = Path(match[1].strip())
    link = video_link(still)
    if still.parent != CACHE or not link.exists():
        return
    # Al recargar Dopamine el vídeo sigue en marcha.
    if subprocess.run(["pgrep", "-x", "mpvpaper"], stdout=subprocess.DEVNULL, check=False).returncode:
        play(os.readlink(link))


if __name__ == "__main__":
    match sys.argv[1:]:
        case ["stills"]:
            stills()
        case ["apply", target, effect]:
            apply(target, effect)
        case ["restore"]:
            restore()
        case _:
            sys.exit(__doc__)
