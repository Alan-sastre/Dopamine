pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// GPU dedicada (NVIDIA vía nvidia-smi). Si no hay nvidia-smi o falla,
// el widget simplemente no se muestra.
Scope {
    id: root

    property bool available: false
    property string name: ""
    property int usage: 0
    property int memUsed: 0
    property int memTotal: 0
    property int temperature: 0
    property real power: 0
    property bool loading: false

    function refresh() {
        if (!query.running)
            query.running = true
    }

    Process {
        id: query
        command: [
            "nvidia-smi",
            "--query-gpu=name,utilization.gpu,memory.used,memory.total,temperature.gpu,power.draw",
            "--format=csv,noheader,nounits"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                const line = text.trim().split("\n")[0]
                if (!line) {
                    root.available = false
                    return
                }
                const parts = line.split(",").map(part => part.trim())
                if (parts.length < 4) {
                    root.available = false
                    return
                }
                root.name = parts[0]
                root.usage = Math.max(0, Math.round(Number(parts[1]) || 0))
                root.memUsed = Math.max(0, Math.round(Number(parts[2]) || 0))
                root.memTotal = Math.max(0, Math.round(Number(parts[3]) || 0))
                root.temperature = Math.round(Number(parts[4]) || 0)
                root.power = Number(parts[5]) || 0
                root.available = true
            }
        }
        onExited: root.available = root.available && root.memTotal > 0
    }

    Timer {
        interval: 2000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    IpcHandler {
        target: "gpu"
        function refresh(): void { root.refresh() }
    }
}
