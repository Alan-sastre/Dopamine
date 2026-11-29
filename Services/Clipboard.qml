pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Historial de portapapeles. El estado lo mantiene scripts/clipboard.py;
// aquí se vigila el índice y se ofrecen las acciones que usa la interfaz.
Singleton {
    id: root

    readonly property string scriptPath: Quickshell.shellPath("scripts/clipboard.py")
    readonly property string stateHome: Quickshell.env("XDG_STATE_HOME")
        || (Quickshell.env("HOME") + "/.local/state")
    readonly property string indexPath: root.stateHome
        + "/dopamine/clipboard/index.json"

    property var items: []
    property bool ready: false
    readonly property int count: root.items.length

    function apply(raw) {
        try {
            const data = JSON.parse(raw)
            root.items = Array.isArray(data) ? data : []
        } catch (error) {
            root.items = []
        }
        root.ready = true
    }

    function refresh() {
        root.store.reload()
    }

    function copy(id) {
        root.run(["copy", id])
    }

    function removeItem(id) {
        root.run(["remove", id])
    }

    function clear() {
        root.run(["clear"])
    }

    function run(args) {
        action.command = ["python3", root.scriptPath].concat(args)
        action.running = true
    }

    // "hace 5 min", "ayer", "12 nov"…
    function ago(epoch) {
        const diff = Math.floor(Date.now() / 1000) - epoch
        if (diff < 60) return "ahora"
        if (diff < 3600) return "hace " + Math.floor(diff / 60) + " min"
        if (diff < 86400) return "hace " + Math.floor(diff / 3600) + " h"
        if (diff < 172800) return "ayer"
        return Qt.formatDateTime(new Date(epoch * 1000), "d MMM")
    }

    readonly property FileView store: FileView {
        path: root.indexPath
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.apply(text())
    }

    // El índice puede no existir todavía; este sondeo ligero lo recoge en
    // cuanto la primera copia lo cree.
    Timer {
        interval: 8000
        repeat: true
        running: true
        onTriggered: root.store.reload()
    }

    // wl-paste --watch lanza `add` en cada cambio del portapapeles. Si el
    // proceso muere (cierre de sesión, wl-paste actualizado…) lo relanzamos.
    Process {
        id: watcher
        command: ["python3", root.scriptPath, "watch"]
        running: true
        // Código 0 = ya había un vigilante (por ejemplo tras un reinicio
        // caliente); solo relanzamos si murió de verdad.
        onExited: exitCode => {
            if (exitCode !== 0) restartTimer.restart()
        }
    }

    Timer {
        id: restartTimer
        interval: 2000
        onTriggered: watcher.running = true
    }

    Process {
        id: action
        onExited: {
            root.store.reload()
            reloadTimer.restart()
        }
    }

    // El script escribe el índice justo antes de salir; un segundo reload
    // cubre el caso de que el vigilante de archivos llegue tarde.
    Timer {
        id: reloadTimer
        interval: 120
        onTriggered: root.store.reload()
    }

    IpcHandler {
        target: "clipboard"
        function refresh(): void { root.refresh() }
        function clear(): void { root.clear() }
    }
}
