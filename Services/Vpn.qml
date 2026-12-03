pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Estado de la VPN. Usa NetworkManager para las conexiones VPN activas y
// la primera IP de la interfaz. Si no hay VPN, conserva la IP local para
// que el panel siga siendo útil.
Scope {
    id: root

    property bool connected: false
    property string vpnName: ""
    property string vpnType: ""
    property string interfaceName: ""
    property string ip: ""
    property string localIp: ""
    property bool loading: false

    function refresh() {
        if (!activeProc.running)
            activeProc.running = true
        if (!localProc.running)
            localProc.running = true
    }

    Process {
        id: activeProc
        command: ["nmcli", "-t", "-f", "NAME,TYPE,DEVICE", "connection", "show", "--active"]
        stdout: StdioCollector {
            onStreamFinished: {
                let found = null
                const lines = text.trim().split("\n")
                for (let i = 0; i < lines.length; i++) {
                    const parts = lines[i].split(":")
                    if (parts.length < 2)
                        continue
                    const type = parts[1].toLowerCase()
                    if (type === "vpn" || type === "wireguard" || type === "tun") {
                        found = { name: parts[0], type: parts[1], device: parts[2] || "" }
                        break
                    }
                }
                if (!found) {
                    root.connected = false
                    root.vpnName = ""
                    root.vpnType = ""
                    root.interfaceName = ""
                    root.ip = ""
                    return
                }
                root.connected = true
                root.vpnName = found.name
                root.vpnType = found.type
                root.interfaceName = found.device
                addressProc.command = ["nmcli", "-g", "IP4.ADDRESS", "connection", "show", found.name]
                addressProc.running = true
                if (!found.device || found.device.length === 0)
                    ifaceProc.running = true
            }
        }
    }

    Process {
        id: addressProc
        stdout: StdioCollector {
            onStreamFinished: {
                const line = text.trim().split("\n")[0] || ""
                root.ip = line.split("/")[0]
                if (root.ip.length === 0 && root.interfaceName.length > 0)
                    ifaceProc.running = true
            }
        }
    }

    // Respaldo si NetworkManager no expone la IP (WireGuard gestionado aparte).
    Process {
        id: ifaceProc
        command: ["sh", "-c", "ip -4 -o addr show scope global | awk '{print $2, $4}' | grep -E '^(tun|wg|vpn|ppp)' | head -1"]
        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.trim().split(/\s+/)
                if (parts.length >= 2) {
                    root.interfaceName = parts[0]
                    root.ip = parts[1].split("/")[0]
                }
            }
        }
    }

    Process {
        id: localProc
        command: ["sh", "-c", "ip -4 -o addr show scope global | awk '{print $2, $4}' | grep -vE '^(lo|virbr|docker|br-)' | head -1"]
        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.trim().split(/\s+/)
                if (parts.length >= 2)
                    root.localIp = parts[1].split("/")[0]
            }
        }
    }

    Timer {
        interval: 5000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    IpcHandler {
        target: "vpn"
        function refresh(): void { root.refresh() }
    }
}
