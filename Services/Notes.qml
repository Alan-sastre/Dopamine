pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Notas y tareas. La papelera es parte del mismo archivo: cada entrada
// guarda `deleted`; aquí se separan las activas de las borradas.
Singleton {
    id: root

    readonly property string scriptPath: Quickshell.shellPath("scripts/notes.py")
    readonly property string stateHome: Quickshell.env("XDG_STATE_HOME")
        || (Quickshell.env("HOME") + "/.local/state")
    readonly property string indexPath: root.stateHome + "/dopamine/notes.json"

    property var items: []
    property var trashItems: []
    property bool ready: false

    readonly property int count: root.items.length
    readonly property int pendingCount: root.items.filter(item => !item.done).length
    readonly property int trashCount: root.trashItems.length
    readonly property bool hasDone: root.items.some(item => item.done)

    function apply(raw) {
        let all = []
        try {
            const data = JSON.parse(raw)
            all = Array.isArray(data) ? data : []
        } catch (error) {
            all = []
        }
        root.items = all.filter(item => !item.deleted)
        root.trashItems = all.filter(item => item.deleted)
        root.ready = true
    }

    function refresh() {
        root.store.reload()
    }

    function add(text) {
        root.run(["add", text])
    }

    function toggle(id) {
        root.run(["toggle", id])
    }

    function removeItem(id) {
        root.run(["remove", id])
    }

    function restore(id) {
        root.run(["restore", id])
    }

    function purge(id) {
        root.run(["purge", id])
    }

    function clearDone() {
        root.run(["clear-done"])
    }

    function emptyTrash() {
        root.run(["empty-trash"])
    }

    function run(args) {
        action.command = ["python3", root.scriptPath].concat(args)
        action.running = true
    }

    readonly property FileView store: FileView {
        path: root.indexPath
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.apply(text())
    }

    Process {
        id: action
        onExited: {
            root.store.reload()
            reloadTimer.restart()
        }
    }

    Timer {
        id: reloadTimer
        interval: 120
        onTriggered: root.store.reload()
    }

    Timer {
        interval: 4000
        repeat: true
        running: true
        onTriggered: root.store.reload()
    }

    IpcHandler {
        target: "notes"

        function refresh(): void { root.refresh() }
        function add(text: string): void { root.add(text) }
        function clearDone(): void { root.clearDone() }
        function restore(id: string): void { root.restore(id) }
        function purge(id: string): void { root.purge(id) }
        function emptyTrash(): void { root.emptyTrash() }
    }
}
