pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Estado del centro de control: radios, perfil de energía, redes Wi-Fi y
// dispositivos Bluetooth. Usa las herramientas del sistema (nmcli,
// bluetoothctl, powerprofilesctl) con tiempos límite para no colgar la UI.
Scope {
    id: root

    // Sin adaptador no se ofrece el interruptor.
    property bool wifiPresent: false
    property bool bluetoothPresent: false
    property bool wifiEnabled: false
    property bool bluetoothEnabled: false
    property string powerProfile: "balanced"
    property bool available: true

    property var wifiNetworks: []
    property bool wifiScanning: false
    property string wifiError: ""
    property string connectingWifi: ""

    property var bluetoothDevices: []
    property bool bluetoothScanning: false
    property string bluetoothError: ""
    property string connectingBluetooth: ""

    readonly property string currentWifi: {
        for (const net of root.wifiNetworks)
            if (net.active) return net.ssid
        return ""
    }

    function profileLabel(profile) {
        if (profile === "performance") return "Rendimiento"
        if (profile === "power-saver") return "Ahorro"
        return "Equilibrado"
    }

    function refresh() {
        if (!wifiProc.running) wifiProc.running = true
        if (!bluetoothProc.running) bluetoothProc.running = true
        if (!profileProc.running) profileProc.running = true
    }

    function refreshDetails() {
        if (!adapterProc.running) adapterProc.running = true
        if (!wifiList.running) wifiList.running = true
        if (!bluetoothList.running) bluetoothList.running = true
    }

    function refreshWifiList() {
        if (root.wifiEnabled && !wifiList.running)
            wifiList.running = true
    }

    function refreshBluetoothList() {
        if (root.bluetoothEnabled && !bluetoothList.running)
            bluetoothList.running = true
    }

    function toggleWifi() {
        const next = !root.wifiEnabled
        root.wifiEnabled = next
        root._run(wifiToggle, ["nmcli", "radio", "wifi", next ? "on" : "off"])
    }

    function toggleBluetooth() {
        const next = !root.bluetoothEnabled
        root.bluetoothEnabled = next
        root._run(bluetoothToggle, ["timeout", "2", "bluetoothctl", "power",
            next ? "on" : "off"])
    }

    function cyclePowerProfile() {
        const order = ["power-saver", "balanced", "performance"]
        const next = order[(order.indexOf(root.powerProfile) + 1) % order.length]
        root.powerProfile = next
        root._run(profileSet, ["powerprofilesctl", "set", next])
    }

    function connectWifi(ssid, password) {
        const name = String(ssid || "")
        if (name.length === 0 || root.connectingWifi !== "")
            return
        root.connectingWifi = name
        // La contraseña va por la entrada estándar: en los argumentos la
        // vería cualquier programa en la lista de procesos.
        const secret = String(password || "")
        wifiConnect.secret = secret
        wifiConnect.stdinEnabled = secret !== ""
        wifiConnect.command = ["nmcli"].concat(secret !== "" ? ["--ask"] : [],
            ["device", "wifi", "connect", name])
        if (!wifiConnect.running)
            wifiConnect.running = true
    }

    function connectBluetooth(mac) {
        const address = String(mac || "")
        if (address.length === 0 || root.connectingBluetooth !== "")
            return
        root.connectingBluetooth = address
        bluetoothAction.command = ["timeout", "4", "bluetoothctl", "connect", address]
        if (!bluetoothAction.running)
            bluetoothAction.running = true
    }

    function disconnectBluetooth(mac) {
        const address = String(mac || "")
        if (address.length === 0 || root.connectingBluetooth !== "")
            return
        root.connectingBluetooth = address
        bluetoothAction.command = ["timeout", "3", "bluetoothctl", "disconnect", address]
        if (!bluetoothAction.running)
            bluetoothAction.running = true
    }

    function toggleBluetoothDevice(device) {
        if (!device)
            return
        if (device.connected)
            disconnectBluetooth(device.mac)
        else
            connectBluetooth(device.mac)
    }

    function deviceFor(mac) {
        for (const device of root.bluetoothDevices)
            if (device.mac === mac) return device
        return null
    }

    // Bloquear, suspender, reiniciar o apagar. Vive aquí porque hyprlock
    // sigue en marcha hasta desbloquear y el panel puede descargarse antes.
    function runSession(command) {
        root._run(sessionProc, command)
    }

    function _run(proc, command) {
        proc.command = command
        if (!proc.running)
            proc.running = true
    }

    function _splitTerse(line) {
        const parts = []
        let current = ""
        let escaped = false
        for (let i = 0; i < line.length; i++) {
            const ch = line[i]
            if (escaped) {
                current += ch
                escaped = false
            } else if (ch === "\\") {
                escaped = true
            } else if (ch === ":") {
                parts.push(current)
                current = ""
            } else {
                current += ch
            }
        }
        parts.push(current)
        return parts
    }

    Process {
        id: wifiProc
        command: ["nmcli", "radio", "wifi"]
        stdout: StdioCollector {
            onStreamFinished: root.wifiEnabled = text.trim() === "enabled"
        }
    }

    Process {
        id: adapterProc
        command: ["nmcli", "-t", "-f", "TYPE", "device"]
        stdout: StdioCollector {
            onStreamFinished: root.wifiPresent = text.split("\n").includes("wifi")
        }
    }

    Process {
        id: bluetoothProc
        command: ["timeout", "2", "bluetoothctl", "show"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.bluetoothPresent = /^Controller /m.test(text)
                root.bluetoothEnabled = /Powered:\s*yes/i.test(text)
            }
        }
    }

    Process {
        id: profileProc
        command: ["powerprofilesctl", "get"]
        stdout: StdioCollector {
            onStreamFinished: {
                const value = text.trim()
                if (value.length > 0)
                    root.powerProfile = value
            }
        }
    }

    Process {
        id: wifiList
        command: ["nmcli", "-t", "-f", "IN-USE,SSID,SIGNAL,SECURITY",
            "device", "wifi", "list", "--rescan", "no"]
        onRunningChanged: root.wifiScanning = running
        stdout: StdioCollector {
            onStreamFinished: {
                const bySsid = {}
                const lines = text.split("\n")
                for (const raw of lines) {
                    const line = raw.trim()
                    if (line.length === 0)
                        continue
                    const parts = root._splitTerse(line)
                    if (parts.length < 4)
                        continue
                    const ssid = parts[1]
                    if (!ssid)
                        continue
                    const signal = Math.max(0, Math.min(100, Number(parts[2]) || 0))
                    const security = parts[3] || ""
                    const active = parts[0].trim() === "*"
                    const existing = bySsid[ssid]
                    if (!existing || active || signal > existing.signal) {
                        bySsid[ssid] = {
                            ssid: ssid,
                            signal: signal,
                            security: security,
                            secured: security !== "" && security !== "--",
                            active: active || (existing ? existing.active : false)
                        }
                    }
                }
                const result = Object.keys(bySsid).map(key => bySsid[key])
                result.sort((a, b) => (b.active ? 1 : 0) - (a.active ? 1 : 0)
                    || b.signal - a.signal)
                root.wifiNetworks = result
                root.wifiError = ""
            }
        }
        onExited: exitCode => {
            if (exitCode !== 0 && root.wifiNetworks.length === 0)
                root.wifiError = "No se pudieron cargar las redes Wi-Fi."
        }
    }

    Process {
        id: bluetoothList
        command: ["sh", "-c", "if out=$(timeout 1 bluetoothctl devices 2>/dev/null); then echo \"$out\"; echo __CONNECTED__; timeout 1 bluetoothctl devices Connected 2>/dev/null || true; echo __OK__; else echo __UNAVAILABLE__; fi"]
        onRunningChanged: root.bluetoothScanning = running
        stdout: StdioCollector {
            onStreamFinished: {
                const devices = []
                const connected = {}
                let mode = "devices"
                let unavailable = false
                const lines = text.split("\n")
                for (const raw of lines) {
                    const line = raw.trim()
                    if (line.length === 0)
                        continue
                    if (line === "__CONNECTED__") {
                        mode = "connected"
                        continue
                    }
                    if (line === "__OK__" || line === "__UNAVAILABLE__") {
                        if (line === "__UNAVAILABLE__")
                            unavailable = true
                        continue
                    }
                    const match = line.match(/^Device\s+(\S+)\s+(.+)$/)
                    if (!match)
                        continue
                    if (mode === "connected") {
                        connected[match[1]] = true
                    } else {
                        devices.push({
                            mac: match[1],
                            name: match[2],
                            connected: false
                        })
                    }
                }
                if (unavailable) {
                    root.bluetoothDevices = []
                    root.bluetoothError = "Bluetooth no disponible."
                } else {
                    root.bluetoothDevices = devices.map(device => ({
                        mac: device.mac,
                        name: device.name,
                        connected: connected[device.mac] === true
                    }))
                    root.bluetoothError = ""
                }
            }
        }
    }

    Process {
        id: wifiToggle
        command: ["true"]
        onExited: exitCode => {
            if (exitCode !== 0) {
                Toast.error("No se pudo cambiar el estado de Wi-Fi.")
            } else if (root.wifiEnabled) {
                root.refreshDetails()
            } else {
                root.wifiNetworks = []
            }
            root.refresh()
        }
    }

    Process {
        id: bluetoothToggle
        command: ["true"]
        onExited: exitCode => {
            if (exitCode !== 0)
                Toast.error("Bluetooth no está disponible.")
            else if (root.bluetoothEnabled)
                root.refreshBluetoothList()
            root.refresh()
        }
    }

    Process {
        id: sessionProc
        command: ["true"]
        onExited: exitCode => {
            if (exitCode !== 0)
                Toast.error("No se pudo completar la acción del sistema.")
        }
    }

    Process {
        id: profileSet
        command: ["true"]
        onExited: exitCode => {
            if (exitCode !== 0)
                Toast.error("No se pudo cambiar el perfil de energía.")
            root.refresh()
        }
    }

    Process {
        id: wifiConnect
        command: ["true"]
        property string targetSsid: ""
        property string secret: ""
        // Al cerrar la entrada, nmcli falla en vez de volver a preguntar.
        onStarted: {
            if (wifiConnect.secret === "") return
            wifiConnect.write(wifiConnect.secret + "\n")
            wifiConnect.secret = ""
            wifiConnect.stdinEnabled = false
        }
        onRunningChanged: {
            if (running) targetSsid = root.connectingWifi
        }
        onExited: exitCode => {
            const target = targetSsid || root.connectingWifi
            root.connectingWifi = ""
            if (exitCode === 0) {
                Toast.success("Wi-Fi conectado a " + target)
                root.refresh()
                root.refreshDetails()
            } else {
                Toast.error("No se pudo conectar a " + target)
            }
        }
    }

    Process {
        id: bluetoothAction
        command: ["true"]
        property string targetMac: ""
        property bool wasConnected: false
        onRunningChanged: {
            if (running) {
                targetMac = root.connectingBluetooth
                const device = root.deviceFor(targetMac)
                wasConnected = device ? device.connected === true : false
            }
        }
        onExited: exitCode => {
            const mac = targetMac
            const label = (root.deviceFor(mac) || {}).name || mac
            root.connectingBluetooth = ""
            if (exitCode === 0) {
                Toast.success(wasConnected
                    ? "Desconectado de " + label
                    : "Bluetooth conectado a " + label)
                root.refreshBluetoothList()
            } else {
                Toast.error(wasConnected
                    ? "No se pudo desconectar " + label
                    : "No se pudo conectar a " + label)
            }
            root.refresh()
        }
    }

    Timer {
        interval: 6000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    IpcHandler {
        target: "system"

        function refresh(): void { root.refresh(); root.refreshDetails() }
        function wifi(): void { root.toggleWifi() }
        function bluetooth(): void { root.toggleBluetooth() }
        function profile(): void { root.cyclePowerProfile() }
        function details(): void { root.refreshDetails() }
        function connectWifi(ssid: string): void { root.connectWifi(ssid, "") }
    }
}
