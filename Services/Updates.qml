pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../Config"

// Paquetes de los repositorios con una versión más nueva. Lo mira checkupdates
// (pacman-contrib), sin permisos y sin tocar la base de datos del sistema, y
// solo mientras el módulo está en la barra. Aquí no se instala nada.
Scope {
    id: root

    // [{ name, from, to }]
    property var items: []
    // "", "ok", "failed" (sin red, por ejemplo) o "missing" (falta checkupdates).
    property string state: ""
    property double checkedAt: 0

    readonly property bool enabled: [Settings.leftModules, Settings.centerModules,
        Settings.rightModules].join(",").split(",").includes("updates")
    readonly property bool checking: query.running
    // Tras un fallo se conserva la última lista buena.
    readonly property bool known: root.checkedAt > 0
    readonly property int count: root.items.length
    readonly property string label: root.known ? String(root.count) : "—"
    readonly property string status: root.state === "missing" ? "Falta el paquete pacman-contrib"
        : root.state === "failed" && !root.known ? "No se pudo comprobar"
        : !root.known ? "Comprobando…"
        : root.count === 0 ? "Todo al día"
        : root.count + (root.count === 1 ? " actualización pendiente" : " actualizaciones pendientes")

    function refresh(): void {
        root._check(false)
    }

    // Sin red solo compara lo instalado con las listas ya descargadas.
    function _check(offline): void {
        if (query.running) return
        query.command = ["sh", "-c",
            'command -v checkupdates > /dev/null || exit 127; exec checkupdates --nocolor "$@"',
            "sh"].concat(offline ? ["--nosync"] : [])
        query.running = true
    }

    // La contraseña y las preguntas de pacman se quedan en la terminal.
    function install(): void {
        Quickshell.execDetached([String(Settings.terminalApp || "ghostty").toLowerCase(), "-e",
            "sh", "-c", 'sudo pacman -Syu; printf "\\nPulsa Intro para cerrar. "; read -r _'])
    }

    function _apply(code, text): void {
        // checkupdates sale con 2 cuando no hay nada pendiente.
        root.state = code === 0 || code === 2 ? "ok" : code === 127 ? "missing" : "failed"
        if (root.state !== "ok") return
        root.items = text.split("\n").map(line => line.match(/^(\S+) (\S+) -> (\S+)/))
            .filter(Boolean).map(match => ({ name: match[1], from: match[2], to: match[3] }))
        root.checkedAt = Date.now()
    }

    Process {
        id: query
        stdout: StdioCollector { id: output }
        onExited: code => root._apply(code, output.text)
    }

    // Al iniciar sesión la red puede tardar un poco.
    Timer {
        interval: 8000
        running: root.enabled
        onTriggered: root.refresh()
    }

    Timer {
        interval: root.state === "failed" ? 600000 : 7200000
        repeat: true
        running: root.enabled
        onTriggered: root.refresh()
    }

    // Después de instalar algo, la cuenta se pone al día sola.
    FileView {
        path: root.enabled ? "/var/log/pacman.log" : ""
        preload: false
        watchChanges: true
        printErrors: false
        onFileChanged: settled.restart()
    }

    Timer {
        id: settled
        interval: 4000
        onTriggered: if (root.known) root._check(true)
    }

    IpcHandler {
        target: "updates"
        function refresh(): void { root.refresh() }
        function count(): int { return root.known ? root.count : -1 }
    }
}
