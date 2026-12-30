pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Lista de procesos para el panel de sistema y el administrador de procesos.
// Solo se refresca mientras alguno de esos paneles está abierto para no gastar CPU.
Scope {
    id: root

    property var items: []
    property bool ready: false
    property bool active: false
    property string actionMessage: ""
    property bool actionFailed: false
    readonly property bool refreshing: listProc.running
    readonly property string currentUser: Quickshell.env("USER") || ""

    property int pendingPid: 0
    property string pendingSignal: ""
    property string pendingName: ""
    property var _queue: []

    function refresh() {
        if (root.active && !listProc.running)
            listProc.running = true
    }

    function terminate(pid) {
        kill("-TERM", pid)
    }

    function forceKill(pid) {
        kill("-KILL", pid)
    }

    function canKill(pid) {
        const value = Number(pid)
        if (!isFinite(value) || value <= 1 || value === Qt.application.pid)
            return false
        if (root.currentUser === "")
            return true
        for (const item of root.items) {
            if (item.pid === value)
                return item.user === root.currentUser
        }
        return true
    }

    function itemFor(pid) {
        const value = Number(pid)
        for (const item of root.items) {
            if (item.pid === value)
                return item
        }
        return null
    }

    function kill(signal, pid) {
        const value = Number(pid)
        const label = root.itemFor(value)
        if (!root.canKill(value)) {
            root.actionFailed = true
            root.actionMessage = !isFinite(value) || value <= 1
                || value === Qt.application.pid
                ? "Ese proceso está protegido y no se puede finalizar."
                : "Solo puedes finalizar procesos de tu usuario."
            Toast.error(root.actionMessage)
            return
        }
        root._queue.push({ pid: Math.round(value), signal: signal,
            name: label ? label.name : ("PID " + Math.round(value)) })
        root.pump()
    }

    // De uno en uno, para que cerrar varios seguidos no pierda ninguno.
    function pump() {
        if (killer.running || root._queue.length === 0)
            return
        const next = root._queue.shift()
        root.pendingPid = next.pid
        root.pendingSignal = next.signal
        root.pendingName = next.name
        root.actionFailed = false
        root.actionMessage = ""
        killer.command = ["kill", next.signal, String(root.pendingPid)]
        killer.running = true
    }

    onActiveChanged: if (root.active) root.refresh()

    Process {
        id: listProc
        command: ["ps", "-eo", "pid=,ppid=,user=,%cpu=,%mem=,rss=,comm=",
            "--sort=-%cpu", "--no-headers"]
        stdout: StdioCollector {
            onStreamFinished: {
                const rows = []
                const lines = text.trim().split("\n")
                for (let i = 0; i < lines.length && rows.length < 600; i++) {
                    const line = lines[i].trim()
                    if (line.length === 0)
                        continue
                    const match = line.match(/^\s*(\d+)\s+(\d+)\s+(\S+)\s+([\d.,]+)\s+([\d.,]+)\s+(\d+)\s+(.+?)\s*$/)
                    if (!match)
                        continue
                    const pid = Number(match[1])
                    if (!isFinite(pid) || pid <= 0)
                        continue
                    const rssKb = Number(match[6]) || 0
                    rows.push({
                        pid: pid,
                        ppid: Number(match[2]) || 0,
                        user: match[3],
                        cpu: Number(String(match[4]).replace(",", ".")) || 0,
                        mem: Number(String(match[5]).replace(",", ".")) || 0,
                        rssKb: rssKb,
                        memMb: rssKb / 1024,
                        name: match[7]
                    })
                }
                root.items = rows
                root.ready = true
            }
        }
    }

    Process {
        id: killer
        command: ["true"]
        onExited: exitCode => {
            const target = root.pendingName + " (PID " + root.pendingPid + ")"
            root.actionFailed = exitCode !== 0
            if (exitCode === 0) {
                root.actionMessage = root.pendingSignal === "-KILL"
                    ? "Forzado el cierre de " + target + "."
                    : "Finalizado " + target + "."
                Toast.success(root.actionMessage)
            } else {
                root.actionMessage = "No se pudo finalizar " + target + "."
                Toast.error(root.actionMessage)
            }
            root.pendingPid = 0
            root.pendingName = ""
            refreshTimer.restart()
            root.pump()
        }
    }

    Timer {
        id: refreshTimer
        interval: 250
        onTriggered: root.refresh()
    }

    Timer {
        interval: 2000
        repeat: true
        running: root.active
        onTriggered: root.refresh()
    }

    IpcHandler {
        target: "processes"
        function refresh(): void { root.active = true; root.refresh() }
        function terminate(pid: int): void { root.terminate(pid) }
        function force(pid: int): void { root.forceKill(pid) }
    }
}
