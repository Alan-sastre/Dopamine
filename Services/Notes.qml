pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Notas y tareas persistentes. El archivo lo gestiona scripts/notes.py.
Scope {
    id: root

    readonly property string scriptPath: Quickshell.shellPath("scripts/notes.py")
    property var items: []
    readonly property int count: items.length
    readonly property int pendingCount: items.filter(item => !item.done).length

    function reload() {
        if (!readProc.running) readProc.running = true
    }

    function parse(text) {
        try {
            const data = JSON.parse(text)
            root.items = Array.isArray(data) ? data : []
        } catch (e) {
            root.items = []
        }
    }

    function run(args) {
        if (action.running) return
        action.command = ["python3", root.scriptPath].concat(args)
        action.running = true
    }

    function add(text) {
        const clean = (text ?? "").trim()
        if (clean.length === 0) return
        root.run(["add", clean])
    }

    function toggle(id) { root.run(["toggle", id]) }
    function remove(id) { root.run(["remove", id]) }
    function clearDone() { root.run(["clear-done"]) }

    Process {
        id: readProc
        command: ["python3", root.scriptPath, "list"]
        stdout: StdioCollector {
            onStreamFinished: root.parse(text)
        }
    }

    Process {
        id: action
        command: ["true"]
        onExited: root.reload()
    }

    Timer {
        interval: 4000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: root.reload()
    }

    IpcHandler {
        target: "notes"

        function refresh(): void { root.reload() }
        function add(text: string): void { root.add(text) }
        function clearDone(): void { root.clearDone() }
    }
}
