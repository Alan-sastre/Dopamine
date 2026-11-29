pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../Config"

// Pomodoro configurable. Las duraciones viven en Settings; el estado de la
// sesión (fase, tiempo restante, marcha) vive aquí y no se persiste.
Scope {
    id: root

    property string phase: "focus"     // focus | short | long
    property int remaining: Settings.pomodoroFocus * 60
    property bool running: false
    property int completedFocus: 0

    readonly property int durationMinutes: phase === "focus" ? Settings.pomodoroFocus
        : phase === "short" ? Settings.pomodoroShort
        : Settings.pomodoroLong
    readonly property int durationSeconds: Math.max(1, durationMinutes * 60)
    readonly property real progress: 1 - Math.max(0, Math.min(1, remaining / durationSeconds))
    readonly property string label: phase === "focus" ? "Enfoque"
        : phase === "short" ? "Descanso corto" : "Descanso largo"
    readonly property string timeText: {
        const minutes = Math.floor(Math.max(0, remaining) / 60)
        const seconds = Math.max(0, remaining) % 60
        return (minutes < 10 ? "0" : "") + minutes + ":"
            + (seconds < 10 ? "0" : "") + seconds
    }

    function start() {
        if (root.remaining <= 0) root.remaining = root.durationSeconds
        root.running = true
    }

    function pause() { root.running = false }
    function toggle() { root.running ? root.pause() : root.start() }

    function reset() {
        root.running = false
        root.remaining = root.durationSeconds
    }

    function setPhase(value) {
        root.phase = value
        root.running = false
        root.remaining = root.durationSeconds
    }

    // Avanza a la siguiente fase. countFocus indica si se completó enfoque
    // de verdad (no al saltar).
    function advance(countFocus) {
        root.running = false
        if (root.phase === "focus") {
            if (countFocus) root.completedFocus++
            const longBreak = (root.completedFocus % Math.max(1, Settings.pomodoroInterval)) === 0
                && root.completedFocus > 0
            root.phase = longBreak ? "long" : "short"
        } else {
            root.phase = "focus"
        }
        root.remaining = root.durationSeconds
        if (Settings.pomodoroAutoStart) root.start()
    }

    function complete() {
        const finished = root.label
        root.running = false
        root.remaining = 0
        root.advance(true)
        root.notificationMessage = finished + " terminado · ahora " + root.label
        if (Settings.pomodoroNotify) notifyProc.running = true
    }

    function skip() {
        root.advance(false)
    }

    property string notificationMessage: ""

    Process {
        id: notifyProc
        command: ["notify-send", "Dopamine · Pomodoro", root.notificationMessage]
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.running
        onTriggered: {
            if (root.remaining > 1) root.remaining--
            else root.complete()
        }
    }

    Connections {
        target: Settings
        function onPomodoroFocusChanged() { if (!root.running) root.reset() }
        function onPomodoroShortChanged() { if (!root.running) root.reset() }
        function onPomodoroLongChanged() { if (!root.running) root.reset() }
    }

    IpcHandler {
        target: "pomodoro"

        function start(): void { root.start() }
        function pause(): void { root.pause() }
        function toggle(): void { root.toggle() }
        function reset(): void { root.reset() }
        function skip(): void { root.skip() }
        function phase(name: string): void { root.setPhase(name) }
    }
}
