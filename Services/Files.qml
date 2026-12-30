pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Búsqueda de archivos por nombre para el lanzador. scripts/files.py hace el
// recorrido; aquí se evita que una búsqueda vieja gane a la última.
Singleton {
    id: root

    readonly property string scriptPath: Quickshell.shellPath("scripts/files.py")
    readonly property int minimumLength: 2

    // Falso si falta `fd`: la sección no se ofrece.
    property bool available: true
    property var items: []
    property int total: 0
    property bool failed: false

    // Lo último que se ha pedido y a qué corresponden los resultados.
    property string wanted: ""
    property string shown: ""
    readonly property bool busy: root.wanted !== root.shown

    function search(text) {
        const query = text.trim()
        if (query === root.wanted)
            return
        root.wanted = query
        if (query.length < root.minimumLength) root.show(query, [], 0, false)
        else delay.restart()
    }

    function clear() {
        delay.stop()
        root.wanted = ""
        root.show("", [], 0, false)
    }

    function show(query, items, total, failed) {
        root.items = items
        root.total = total
        root.failed = failed
        root.shown = query
    }

    function start() {
        if (!root.busy || finder.running)
            return
        finder.query = root.wanted
        finder.command = ["python3", root.scriptPath, "search", root.wanted]
        finder.running = true
    }

    function open(path) {
        Quickshell.execDetached(["xdg-open", path])
    }

    function openFolder(path) {
        root.open(path.replace(/\/[^/]*$/, "") || "/")
    }

    // Agrupa las pulsaciones seguidas en una sola búsqueda.
    Timer {
        id: delay
        interval: 70
        onTriggered: root.start()
    }

    Process {
        id: finder
        property string query: ""
        property string output: ""

        stdout: StdioCollector {
            onStreamFinished: finder.output = this.text
        }
        onRunningChanged: {
            if (finder.running) {
                finder.output = ""
                return
            }
            if (finder.query !== root.wanted) {
                delay.restart()
                return
            }
            try {
                const data = JSON.parse(finder.output)
                root.show(finder.query, data.items, data.total, data.failed === true)
            } catch (error) {
                root.show(finder.query, [], 0, true)
            }
        }
    }

    Process {
        command: ["python3", root.scriptPath, "check"]
        running: true
        onExited: exitCode => root.available = exitCode === 0
    }
}
