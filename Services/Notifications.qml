pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// SwayNC ya es el daemon de notificaciones del sistema. En lugar de competir
// por el nombre de D-Bus, la isla lee su estado y abre su centro de control.
Scope {
    id: root

    property bool available: false
    property int count: 0
    property bool dnd: false

    function refresh() {
        if (!countProc.running) countProc.running = true
        if (!dndProc.running) dndProc.running = true
    }

    function toggleDnd() {
        if (!dndProc.running) {
            dndProc.running = true
        }
        dnd = !dnd
        // El comando devuelve el estado nuevo; el poll lo confirma.
        const proc = dndToggle
        proc.command = ["swaync-client", dnd ? "-dn" : "-df"]
        proc.running = true
    }

    function openPanel() {
        root._run(["swaync-client", "-op"])
    }

    function closePanel() {
        root._run(["swaync-client", "-cp"])
    }

    function clearAll() {
        root._run(["swaync-client", "-C"])
        root.count = 0
    }

    function _run(command) {
        runner.command = command
        runner.running = true
    }

    Process {
        id: countProc
        command: ["swaync-client", "-c"]
        stdout: StdioCollector {
            onStreamFinished: {
                const n = parseInt(text.trim())
                if (!isNaN(n)) {
                    root.available = true
                    root.count = n
                }
            }
        }
    }

    Process {
        id: dndProc
        command: ["swaync-client", "-D"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.dnd = text.trim() === "true"
                root.available = true
            }
        }
    }

    Process {
        id: dndToggle
        command: ["swaync-client", "-D"]
        onExited: root.refresh()
    }

    Process {
        id: runner
        command: ["true"]
        onExited: root.refresh()
    }

    Timer {
        interval: 2500
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    IpcHandler {
        target: "notifications"

        function refresh(): void { root.refresh() }
        function toggleDnd(): void { root.toggleDnd() }
        function open(): void { root.openPanel() }
        function clear(): void { root.clearAll() }
    }
}
