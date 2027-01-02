pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Lee el wallpaper activo y extrae una paleta con ImageMagick.
// Soporta awww, swww y hyprpaper; si no encuentra ninguno, se queda
// con la paleta del tema seleccionado.
Scope {
    id: root

    property string path: ""
    property string source: ""
    property bool ready: false
    // Falso si el fondo no tiene ningún color vivo, como una foto en blanco y negro.
    property bool hasAccent: false
    property bool isLight: false

    property color bg:       "#1a1b26"
    property color bgAlt:    "#16161e"
    property color bgFloat:  "#1f2335"
    property color surface:  "#24283b"
    property color overlay:  "#292e42"
    property color border:   "#3b4261"
    property color accent:   "#7aa2f7"
    property color accentAlt: "#bb9af7"
    property color text:     "#c0caf5"
    property color textMuted: "#7f8bb5"

    property bool _extracting: false
    // Fondo que se está leyendo y fondo del que son los colores actuales.
    property string _extractingPath: ""
    property string _palettePath: ""
    property bool _queryAgain: false
    property bool _usingConvert: false
    // Lectura pedida a mano: al terminar se avisa del resultado.
    property bool _rereading: false
    signal reread(bool ok)
    property var _entries: []

    // ── Galería y cambio de fondo ───────────────────────────────
    property var images: []
    // Imagen con la que se muestra cada fondo: la suya o un fotograma del vídeo.
    property var stills: ({})
    readonly property string scriptPath: Quickshell.shellPath("scripts/wallpaper.py")
    property bool scanning: false
    property string _scanned: ""
    property bool applying: false
    property string pendingPath: ""

    function scanCommand() {
        const home = Quickshell.env("HOME") || ""
        const raw = (Settings.wallpaperDirs || "").split(/[\n;]+/)
            .map(part => part.trim())
            .filter(part => part.length > 0)
        const dirs = raw.length > 0 ? raw
            : ["~/Pictures/Wallpapers", "~/Imágenes/Wallpapers"]
        const quoted = dirs.map(dir => {
            const expanded = dir.startsWith("~") ? home + dir.slice(1) : dir
            return "'" + expanded.replace(/'/g, "'\\''") + "'"
        })
        // Una carpeta puede estar repetida con otra ruta (~ o completa): cada
        // archivo se cuenta una vez, por su identificador en el disco.
        return "for d in " + quoted.join(" ") + "; do "
            + "if [ -d \"$d\" ]; then find \"$d\" -maxdepth 1 -type f "
            + "\\( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' "
            + "-o -iname '*.webp' -o -iname '*.gif' "
            + "-o -iname '*.mp4' -o -iname '*.webm' -o -iname '*.mkv' \\) -printf '%D:%i\\t%p\\n'; fi; done "
            + "| awk -F '\\t' '!seen[$1]++' | cut -f 2- | sort | python3 \"$0\" stills"
    }

    Process {
        id: scanner
        command: ["sh", "-c", root.scanCommand(), root.scriptPath]
        stdout: StdioCollector {
            onStreamFinished: {
                // Sin cambios no se toca la lista: la galería volvería arriba.
                if (text === root._scanned) return
                root._scanned = text
                const stills = {}
                for (const line of text.split("\n")) {
                    const [path, still] = line.split("\t")
                    if (still) stills[path] = still
                }
                root.stills = stills
                root.images = Object.keys(stills)
            }
        }
        onExited: root.scanning = false
    }

    Process {
        id: applier
        command: []
        onExited: {
            root.applying = false
            root.pendingPath = ""
            root.refresh()
        }
    }

    // Al iniciar sesión, awww recupera el fotograma; el vídeo se reanuda aquí.
    Process {
        command: ["python3", root.scriptPath, "restore"]
        running: true
    }

    // `quiet`: búsqueda automática, sin mostrar que se está cargando.
    function scan(quiet) {
        if (!quiet || root.images.length === 0)
            root.scanning = true
        if (!scanner.running)
            scanner.running = true
    }

    function apply(path, transition) {
        if (!path || root.applying) return
        root.applying = true
        // `path` cambia al confirmarlo la consulta: así se leen sus colores.
        root.pendingPath = path
        applier.command = ["python3", root.scriptPath, "apply", path, transition || "random"]
        applier.running = true
    }

    // ── Consulta del wallpaper activo ───────────────────────────
    Process {
        id: query
        command: ["sh", "-c",
            "(awww query 2>/dev/null || swww query 2>/dev/null || hyprctl hyprpaper listactive 2>/dev/null || true)"]
        stdout: StdioCollector {
            onStreamFinished: root._parseQuery(text)
        }
        onExited: {
            if (!root._queryAgain) return
            root._queryAgain = false
            query.running = true
        }
    }

    // ── Extracción de colores ───────────────────────────────────
    Process {
        id: extractor
        command: []
        stdout: StdioCollector {
            onStreamFinished: root._parsePalette(text)
        }
        onExited: {
            root._extracting = false
            if (root._extractingPath !== root.path) {
                // El fondo cambió mientras se leía el anterior.
                root._extract()
            } else if (root._palettePath !== root.path && !root._usingConvert) {
                root._usingConvert = true
                root._extract()
            } else if (root._rereading) {
                root._rereading = false
                root.reread(root._palettePath === root.path)
            }
        }
    }

    Timer {
        interval: 4000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    function refresh() {
        // Una consulta en marcha puede traer aún el fondo anterior.
        if (query.running) root._queryAgain = true
        else query.running = true
    }

    // Vuelve a leer los colores aunque el fondo sea el mismo.
    function readAgain() {
        root._rereading = true
        root._usingConvert = false
        root._palettePath = ""
        root.refresh()
    }

    function _parseQuery(output) {
        var found = ""
        var src = ""

        var awww = output.match(/currently displaying:\s*image:\s*(.+)$/m)
        var swww = output.match(/image:\s*(\/.+)$/m)
        var hypr = output.match(/=\s*(\/.+)$/m)

        if (awww) { found = awww[1].trim(); src = "awww" }
        else if (swww) { found = swww[1].trim(); src = "swww" }
        else if (hypr) { found = hypr[1].trim(); src = "hyprpaper" }

        if (found === "") return

        if (found !== root.path) {
            root.path = found
            root.source = src
            root._usingConvert = false
        }

        // Reintenta si el wallpaper cambió o si la extracción falló.
        // Hasta tener los colores nuevos se mantienen los anteriores.
        if (root._palettePath !== root.path && !root._extracting) root._extract()
    }

    function _extract() {
        if (root.path === "" || root._extracting) return
        var tool = root._usingConvert ? "convert" : "magick"
        extractor.command = [
            tool, root.path,
            "-resize", "90x90^", "-gravity", "center", "-extent", "90x90",
            "-colors", "12", "-depth", "8", "-alpha", "off",
            "-format", "%c", "histogram:info:"
        ]
        root._extractingPath = root.path
        root._extracting = true
        extractor.running = true
    }

    function _parsePalette(output) {
        if (root._extractingPath !== root.path) return
        var entries = []
        for (const line of output.split("\n")) {
            var match = line.match(/^\s*(\d+):\s*\((\d+),\s*(\d+),\s*(\d+)(?:,\s*(\d+))?\)/)
            if (!match) continue
            entries.push({
                count: parseInt(match[1]),
                color: Qt.rgba(parseInt(match[2]) / 255,
                               parseInt(match[3]) / 255,
                               parseInt(match[4]) / 255, 1)
            })
        }
        if (entries.length === 0) {
            root.ready = false
            return
        }

        entries.sort((a, b) => b.count - a.count)
        root._entries = entries

        const dominant = entries[0].color
        const ink = Qt.rgba(0.025, 0.03, 0.045, 1)
        const paper = Qt.rgba(0.96, 0.97, 1.0, 1)

        const base = root._mix(dominant, ink, 0.82)
        root.bg = base
        root.bgAlt = root._mix(base, ink, 0.22)
        root.bgFloat = root._mix(base, paper, 0.07)
        root.surface = root._mix(base, paper, 0.13)
        root.overlay = root._mix(base, paper, 0.19)

        // Acento: el color más vivo y presente del wallpaper.
        var best = null
        var second = null
        for (const entry of entries) {
            const c = entry.color
            if (c.hsvSaturation < 0.18 || c.hsvValue < 0.25) continue
            const score = Math.pow(entry.count, 0.34)
                        * Math.pow(c.hsvSaturation, 1.3)
                        * Math.pow(c.hsvValue, 0.2)
            if (best === null || score > best.score) {
                second = best
                best = { color: c, score: score }
            } else if (second === null || score > second.score) {
                second = { color: c, score: score }
            }
        }

        root.hasAccent = best !== null
        if (root.hasAccent) {
            var picked = second !== null
                ? root._mix(best.color, second.color, 0.28)
                : best.color
            const h = picked.hsvHue
            const s = Math.max(0.38, Math.min(0.92, picked.hsvSaturation))
            const v = Math.max(0.70, Math.min(1.0, picked.hsvValue))
            root.accent = Qt.hsva(h, s, v, 1)
            root.accentAlt = Qt.hsva((h + 0.09) % 1.0, s * 0.86, v, 1)
        }

        root.text = "#f1f4ff"
        root.textMuted = root._mix(root.text, root.bg, 0.42)
        root.border = root._mix(base, root.hasAccent ? root.accent : root.textMuted, 0.32)

        var luma = 0
        var total = 0
        for (const entry of entries) {
            const c = entry.color
            luma += (0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b) * entry.count
            total += entry.count
        }
        root.isLight = total > 0 && (luma / total) > 0.62

        root._palettePath = root.path
        root.ready = true
    }

    function _mix(a, b, t) {
        return Qt.rgba(
            a.r * (1 - t) + b.r * t,
            a.g * (1 - t) + b.g * t,
            a.b * (1 - t) + b.b * t,
            1)
    }

    // ── IPC para probar la sincronización ──────────────────────
    property var ipc: IpcHandler {
        target: "wallpaper"
        function refresh(): void { root.refresh() }
        function scan(): void { root.scan() }
        function apply(path: string): void { root.apply(path) }
    }

    Connections {
        target: Settings
        function onWallpaperDirsChanged() { root.scan() }
    }

    Component.onCompleted: {
        refresh()
        scan()
    }
}
