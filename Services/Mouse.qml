pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../Config"

// Batería del ratón. La lee scripts/mouse.py, que solo escucha y solo corre
// mientras el módulo está en la barra.
Scope {
    id: root

    // "", "absent", "denied", "asleep" o "awake".
    property string state: ""
    // -1 hasta el primer dato; dormido se conserva el último.
    property int percent: -1
    property bool charging: false

    readonly property int lowLevel: 15
    readonly property bool present: root.state !== "" && root.state !== "absent"
    readonly property bool known: root.present && root.percent >= 0
    readonly property bool low: root.known && !root.charging && root.percent <= root.lowLevel
    readonly property string label: root.known ? root.percent + "%" : "—"
    readonly property string status: root.state === "denied" ? "Sin permiso para leer el ratón"
        : !root.known ? "Mueve el ratón para ver su carga"
        : root.charging ? (root.percent >= 100 ? "Carga completa" : "Cargando")
        : root.state === "asleep" ? "Dormido · último dato recibido"
        : root.low ? "Batería baja" : "Usando batería"

    property bool _warned: false

    function _apply(line): void {
        let data
        try {
            data = JSON.parse(line)
        } catch (error) {
            return
        }
        root.state = data.state
        if (data.state === "absent") {
            root.percent = -1
            root.charging = false
        } else if (data.state === "awake") {
            root.percent = data.percent
            root.charging = data.charging
        }
        root._checkLow()
    }

    // Un solo aviso por descarga; el margen evita repetirlo si la cifra baila.
    function _checkLow(): void {
        if (!root.known)
            return
        if (root.charging || root.percent > root.lowLevel + 5) {
            root._warned = false
        } else if (root.low && !root._warned) {
            root._warned = true
            Toast.warning("Al ratón le queda un " + root.percent + " % de batería", "󰍽", 8000)
        }
    }

    Process {
        id: watcher
        command: ["python3", Quickshell.shellPath("scripts/mouse.py"), "watch"]
        // El script termina cuando se cierra esta entrada.
        stdinEnabled: true
        running: [Settings.leftModules, Settings.centerModules, Settings.rightModules]
            .join(",").split(",").includes("mouse")
        stdout: SplitParser { onRead: line => root._apply(line) }
    }
}
