pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Lista de procesos para el panel de sistema. Solo se refresca mientras
// la isla está abierta en el panel de sistema para no gastar CPU.
Scope {
    id: root

    property var items: []
    property bool ready: false
    property bool active: false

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

    function kill(signal, pid) {
        const value = Number(pid)
        if (!isFinite(value) || value <= 1 || value === Qt.application.pid)
            return
        killer.command = ["kill", signal, String(Math.round(value))]
        killer.running = true
    }

    onActiveChanged: if (root.active) root.refresh()

    Process {
        id: listProc
        command: ["ps", "-eo", "pid=,comm=,%cpu=,%mem=", "--sort=-%cpu", "--no-headers"]
        stdout: StdioCollector {
            onStreamFinished: {
                const rows = []
                const lines = text.trim().split("\n")
                for (let i = 0; i < lines.length && rows.length < 12; i++) {
                    const line = lines[i].trim()
                    if (line.length === 0)
                        continue
                    const match = line.match(/^(\d+)\s+(\S+)\s+([\d.,]+)\s+([\d.,]+)$/)
                    if (!match)
                        continue
                    const pid = Number(match[1])
                    if (pid <= 1)
                        continue
                    rows.push({
                        pid: pid,
                        name: match[2],
                        cpu: Number(String(match[3]).replace(",", ".")) || 0,
                        mem: Number(String(match[4]).replace(",", ".")) || 0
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
        onExited: {
            refreshTimer.restart()
        }
    }

    Timer {
        id: refreshTimer
        interval: 250
        onTriggered: root.refresh()
    }

    Timer {
        interval: 3000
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
