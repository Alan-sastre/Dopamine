pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../Config"

// Luz nocturna con hyprsunset. Se ejecuta solo mientras está encendida: al
// cerrarlo, Hyprland devuelve los colores normales.
Singleton {
    id: root

    readonly property int warmest: 2500
    readonly property int coolest: 6000
    // Punto de partida del fundido, casi sin tinte.
    readonly property int neutral: 6500

    property bool available: false
    property bool failed: false
    property int failures: 0

    readonly property bool scheduled: Settings.nightLightSchedule
    readonly property int temperature: Math.max(root.warmest,
        Math.min(root.coolest, Settings.nightLightTemperature))

    // Con horario, un cambio a mano manda hasta la siguiente hora marcada.
    readonly property bool active: {
        if (!root.scheduled || clock.date.getTime() < Settings.nightLightUntil)
            return Settings.nightLight
        return root.inWindow(clock.date)
    }
    readonly property bool wanted: root.available && root.active

    readonly property string detail: !root.available ? "Instala hyprsunset"
        : root.failed ? "No se pudo aplicar"
        : root.scheduled ? (root.active
            ? "Hasta " + root.timeText(Settings.nightLightEnd)
            : "Desde " + root.timeText(Settings.nightLightStart))
        : root.active ? root.temperature + " K" : "Inactiva"

    function inWindow(date): bool {
        const now = date.getHours() * 60 + date.getMinutes()
        const start = Settings.nightLightStart
        const end = Settings.nightLightEnd
        return start < end ? now >= start && now < end : now >= start || now < end
    }

    // Próxima hora de inicio o de fin, en milisegundos.
    function nextChange(): real {
        const now = new Date()
        return Math.min(...[Settings.nightLightStart, Settings.nightLightEnd].map(minutes => {
            const date = new Date(now)
            date.setHours(0, minutes, 0, 0)
            if (date <= now) {
                date.setDate(date.getDate() + 1)
                date.setHours(0, minutes, 0, 0)
            }
            return date.getTime()
        }))
    }

    function timeText(minutes): string {
        const hour = Math.floor(minutes / 60)
        const rest = Clock.pad(minutes % 60)
        return Settings.clock24h ? Clock.pad(hour) + ":" + rest
            : Clock.pad(hour % 12 || 12) + ":" + rest + (hour < 12 ? " AM" : " PM")
    }

    function setActive(value): void {
        if (!root.available)
            return
        root.failed = false
        root.failures = 0
        Settings.nightLightUntil = root.scheduled ? root.nextChange() : 0
        Settings.nightLight = value
        if (value && !runner.running)
            runner.launch()
    }

    function toggle(): void {
        root.setActive(root.failed || !root.active)
    }

    function setTemperature(value): void {
        Settings.nightLightTemperature = Math.max(root.warmest,
            Math.min(root.coolest, Math.round(value / 100) * 100))
    }

    function setScheduled(value): void {
        // Al quitar el horario se queda como esté en ese momento.
        Settings.nightLight = root.active
        Settings.nightLightUntil = 0
        Settings.nightLightSchedule = value
    }

    function setWindow(start, end): void {
        const day = 24 * 60
        Settings.nightLightUntil = 0
        Settings.nightLightStart = (start + day) % day
        Settings.nightLightEnd = (end + day) % day
    }

    function refresh(): void {
        if (!root.available)
            finder.running = true
    }

    // ── Fundido ──────────────────────────────────────────────────
    // `shown` persigue a `target` y cada paso se manda a hyprsunset.
    property bool connected: false
    readonly property int target: root.wanted ? root.temperature : root.neutral
    property int shown: root.neutral

    Behavior on shown {
        enabled: Settings.animationsEnabled
        NumberAnimation {
            duration: 600
            onRunningChanged: if (!running) root.settle()
        }
    }

    function settle(): void {
        if (!root.wanted && root.shown === root.neutral)
            runner.running = false
    }

    onTargetChanged: if (root.connected) root.shown = root.target
    onShownChanged: {
        if (root.connected && !sender.running)
            sender.start()
        if (!Settings.animationsEnabled)
            root.settle()
    }
    onWantedChanged: if (root.wanted && !runner.running) runner.launch()

    Timer {
        id: sender
        interval: 40
        onTriggered: if (root.connected) Quickshell.execDetached(
            ["hyprctl", "hyprsunset", "temperature", String(root.shown)])
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Process {
        id: finder
        command: ["sh", "-c", "command -v hyprsunset"]
        running: true
        onExited: exitCode => root.available = exitCode === 0
    }

    // setpriv lo cierra si la shell muere: si no, la pantalla quedaría teñida
    // y sin forma de quitarlo.
    Process {
        id: runner

        function launch(): void {
            root.shown = root.neutral
            runner.running = true
        }

        command: ["setpriv", "--pdeathsig", "TERM", "hyprsunset", "-t", String(root.neutral)]
        onStarted: ready.start()
        onExited: {
            ready.stop()
            root.connected = false
            if (!root.wanted)
                return
            // Tras una recarga, el anterior puede tardar un instante en irse.
            root.failures++
            if (root.failures < 4) retry.start()
            else root.failed = true
        }
    }

    // Lo que tarda hyprsunset en aceptar órdenes.
    Timer {
        id: ready
        interval: 300
        onTriggered: {
            root.connected = true
            root.failures = 0
            root.shown = root.target
            root.settle()
        }
    }

    Timer {
        id: retry
        interval: 800
        onTriggered: if (root.wanted && !runner.running) runner.launch()
    }

    IpcHandler {
        target: "nightlight"

        function toggle(): void { root.toggle() }
        function on(): void { root.setActive(true) }
        function off(): void { root.setActive(false) }
        function temperature(kelvin: int): void { root.setTemperature(kelvin) }
        function status(): string { return root.active ? "on" : "off" }
    }
}
