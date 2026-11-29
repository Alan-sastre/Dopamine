pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Estado de los interruptores del centro de control: Wi-Fi, Bluetooth y
// perfil de energía. Usa las herramientas del sistema (nmcli,
// bluetoothctl, powerprofilesctl) y se refresca cada pocos segundos.
Scope {
    id: root

    property bool wifiEnabled: false
    property bool bluetoothEnabled: false
    property string powerProfile: "balanced"
    property bool available: true

    function refresh() {
        if (!wifiProc.running) wifiProc.running = true
        if (!bluetoothProc.running) bluetoothProc.running = true
        if (!profileProc.running) profileProc.running = true
    }

    function toggleWifi() {
        root.wifiEnabled = !root.wifiEnabled
        root._run(wifiToggle, ["nmcli", "radio", "wifi", root.wifiEnabled ? "on" : "off"])
    }

    function toggleBluetooth() {
        root.bluetoothEnabled = !root.bluetoothEnabled
        root._run(bluetoothToggle, ["bluetoothctl", "power", root.bluetoothEnabled ? "on" : "off"])
    }

    function cyclePowerProfile() {
        const order = ["power-saver", "balanced", "performance"]
        const next = order[(order.indexOf(root.powerProfile) + 1) % order.length]
        root.powerProfile = next
        root._run(profileSet, ["powerprofilesctl", "set", next])
    }

    function _run(proc, command) {
        proc.command = command
        if (!proc.running) proc.running = true
    }

    Process {
        id: wifiProc
        command: ["nmcli", "radio", "wifi"]
        stdout: StdioCollector {
            onStreamFinished: root.wifiEnabled = text.trim() === "enabled"
        }
    }

    Process {
        id: bluetoothProc
        command: ["bluetoothctl", "show"]
        stdout: StdioCollector {
            onStreamFinished: root.bluetoothEnabled = /Powered:\s*yes/i.test(text)
        }
    }

    Process {
        id: profileProc
        command: ["powerprofilesctl", "get"]
        stdout: StdioCollector {
            onStreamFinished: {
                const value = text.trim()
                if (value.length > 0) root.powerProfile = value
            }
        }
    }

    Process { id: wifiToggle; command: ["true"]; onExited: root.refresh() }
    Process { id: bluetoothToggle; command: ["true"]; onExited: root.refresh() }
    Process { id: profileSet; command: ["true"]; onExited: root.refresh() }

    Timer {
        interval: 6000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    IpcHandler {
        target: "system"

        function refresh(): void { root.refresh() }
        function wifi(): void { root.toggleWifi() }
        function bluetooth(): void { root.toggleBluetooth() }
        function profile(): void { root.cyclePowerProfile() }
    }
}
