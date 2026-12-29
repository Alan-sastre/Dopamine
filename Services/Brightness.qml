pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Brillo de la pantalla. Usa brightnessctl si está instalado o, como
// alternativa, el primer dispositivo de /sys/class/backlight. Si el equipo
// no expone ninguno de los dos, el servicio queda desactivado sin errores.
Scope {
    id: root

    property bool ready: false
    property bool supported: false
    property string backend: ""
    property string device: ""
    property int percent: 100
    property int maxRaw: 0
    property string error: ""
    property bool _pendingSet: false

    function refresh(): void {
        if (detectProc.running || queryProc.running || querySysfsProc.running)
            return
        if (!root.ready) {
            detectProc.running = true
            return
        }
        if (!root.supported)
            return
        if (root.backend === "brightnessctl" && !queryProc.running)
            queryProc.running = true
        else if (root.backend === "sysfs" && !querySysfsProc.running)
            querySysfsProc.running = true
    }

    function setPercent(value): void {
        if (!root.supported)
            return
        const clamped = Math.max(5, Math.min(100, Math.round(value)))
        root.error = ""
        if (root.backend === "brightnessctl") {
            root.percent = clamped
            root._run(setProc, ["brightnessctl", "-c", "backlight", "set", clamped + "%"])
        } else if (root.backend === "sysfs") {
            const raw = Math.max(1, Math.round(root.maxRaw * clamped / 100))
            root.percent = clamped
            root._run(setSysfsProc, [
                "sh", "-c",
                "echo \"$1\" > \"/sys/class/backlight/$2/brightness\" 2>/dev/null || exit 1",
                "sh", String(raw), root.device
            ])
        }
    }

    function increase(step): void {
        root.setPercent(root.percent + (step ?? 5))
    }

    function decrease(step): void {
        root.setPercent(root.percent - (step ?? 5))
    }

    // Si el proceso sigue ocupado (al arrastrar el slider), se relanza al
    // terminar con el último valor pedido.
    function _run(proc, command): void {
        proc.command = command
        if (proc.running)
            root._pendingSet = true
        else
            proc.running = true
    }

    function _finishSet(proc, exitCode): void {
        if (root._pendingSet) {
            root._pendingSet = false
            proc.running = true
        } else if (exitCode !== 0) {
            root.error = "No se pudo cambiar el brillo"
            root.refresh()
        }
    }

    Component.onCompleted: detectProc.running = true

    Process {
        id: detectProc
        command: [
            "sh", "-c",
            "if command -v brightnessctl >/dev/null 2>&1; then echo brightnessctl; "
                + "elif [ -d /sys/class/backlight ]; then "
                + "d=$(ls /sys/class/backlight 2>/dev/null | head -n1); "
                + "[ -n \"$d\" ] && echo \"sysfs:$d\"; fi"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                const raw = text.trim()
                if (raw.length === 0) {
                    root.backend = ""
                    root.supported = false
                    root.ready = true
                    return
                }
                if (raw === "brightnessctl") {
                    root.backend = "brightnessctl"
                    root.device = ""
                    root._run(queryProc, ["brightnessctl", "-m", "-c", "backlight"])
                    return
                }
                if (raw.startsWith("sysfs:")) {
                    root.backend = "sysfs"
                    root.device = raw.substring(6)
                    root.querySysfs()
                }
            }
        }
    }

    function querySysfs(): void {
        if (querySysfsProc.running || root.device.length === 0)
            return
        root._run(querySysfsProc, [
            "sh", "-c",
            "d=\"$1\"; max=$(cat \"/sys/class/backlight/$d/max_brightness\" 2>/dev/null) || exit 1; "
                + "cur=$(cat \"/sys/class/backlight/$d/brightness\" 2>/dev/null) || exit 1; "
                + "echo \"$max $cur\"",
            "sh", root.device
        ])
    }

    Process {
        id: queryProc
        stdout: StdioCollector {
            onStreamFinished: {
                const line = text.trim().split("\n")[0] || ""
                // Formato: dispositivo,clase,actual,porcentaje%,máximo
                const value = parseInt(line.split(",")[3], 10)
                if (!isFinite(value)) {
                    root.supported = false
                    root.ready = true
                    return
                }
                root.percent = Math.max(0, Math.min(100, value))
                root.supported = true
                root.ready = true
            }
        }
        onExited: (exitCode) => {
            if (!root.supported)
                root.ready = true
        }
    }

    Process {
        id: querySysfsProc
        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.trim().split(/\s+/)
                const max = parseInt(parts[0], 10)
                const cur = parseInt(parts[1], 10)
                if (!isFinite(max) || max <= 0 || !isFinite(cur)) {
                    root.supported = false
                    root.ready = true
                    return
                }
                root.maxRaw = max
                root.percent = Math.max(0, Math.min(100, Math.round(cur / max * 100)))
                root.supported = true
                root.ready = true
            }
        }
        onExited: (exitCode) => {
            if (exitCode !== 0) {
                root.supported = false
                root.ready = true
            }
        }
    }

    Process {
        id: setProc
        onExited: (exitCode) => root._finishSet(setProc, exitCode)
    }

    Process {
        id: setSysfsProc
        onExited: (exitCode) => root._finishSet(setSysfsProc, exitCode)
    }

    Timer {
        interval: 10000
        repeat: true
        running: root.supported
        onTriggered: root.refresh()
    }

    IpcHandler {
        target: "brightness"

        function refresh(): void { root.refresh() }
        function setPercent(percent: int): void { root.setPercent(percent) }
        function increase(step: int): void { root.increase(step) }
        function decrease(step: int): void { root.decrease(step) }
    }
}
