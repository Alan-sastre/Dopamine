pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../Config"

// Grabación de pantalla. La lleva scripts/record.py en un proceso aparte, que
// sobrevive a las recargas de la shell; aquí se lee su estado y se le ordena.
Scope {
    id: root

    // "idle", "starting", "recording", "paused", "saving", "saved" o "failed".
    property string stage: "idle"
    readonly property bool active: ["starting", "recording", "paused", "saving"].includes(root.stage)
    readonly property bool paused: root.stage === "paused"
    property bool microphone: false
    property bool available: true

    // Milisegundos grabados hasta la última pausa y hora en que se reanudó.
    property real elapsed: 0
    property real since: 0
    property real now: Date.now()
    readonly property string time: {
        const total = Math.max(0, Math.floor((root.elapsed
            + (root.since > 0 ? Math.max(0, root.now - root.since) : 0)) / 1000))
        const pad = value => String(value).padStart(2, "0")
        const hours = Math.floor(total / 3600)
        return (hours > 0 ? hours + ":" : "") + pad(Math.floor(total / 60) % 60)
            + ":" + pad(total % 60)
    }

    // Solo se anuncia el final de una grabación que se ha visto en marcha.
    property bool _seen: false
    property string _target: ""
    readonly property string scriptPath: Quickshell.shellPath("scripts/record.py")

    // `target`: nombre de un monitor o zona «ANCHOxALTO+X+Y».
    function start(target) {
        if (root.active)
            return
        root._target = target
        root._seen = true
        root.elapsed = 0
        root.since = 0
        root.microphone = Settings.recordMicrophone
        root.stage = "starting"
        // El selector debe desaparecer antes de la primera imagen.
        startDelay.restart()
    }

    function stop() {
        if (root.active)
            orders.run(["stop"])
    }

    function togglePause() {
        if (root.stage === "recording" || root.paused)
            orders.run(["pause"])
    }

    function check() {
        status.running = true
    }

    function apply(raw) {
        let data = null
        try {
            data = JSON.parse(raw)
        } catch (error) {
            return
        }
        root.now = Date.now()
        root.elapsed = data.elapsed
        root.since = data.since
        root.microphone = data.mic
        root.stage = data.stage
        if (root.active) {
            root._seen = true
            return
        }
        if (!root._seen)
            return
        root._seen = false
        if (data.stage === "failed") {
            Toast.error(data.note, "󰑊", 5000)
            return
        }
        Capture.showCard(data.path, data.thumbnail, "Grabación guardada · " + root.time)
        if (data.note !== "")
            Toast.error(data.note + ". Se ha guardado lo grabado", "󰑊", 6000)
    }

    Component.onCompleted: root.check()

    Timer {
        id: startDelay
        interval: 80
        onTriggered: Quickshell.execDetached(["python3", root.scriptPath, "run", root._target]
            .concat(Settings.recordAudio ? ["audio"] : [],
                Settings.recordMicrophone ? ["mic"] : []))
    }

    // Si el proceso no llega a arrancar, el indicador no debe quedarse puesto.
    Timer {
        interval: 12000
        running: root.stage === "starting"
        onTriggered: root.check()
    }

    Timer {
        interval: 500
        repeat: true
        running: root.stage === "recording"
        onTriggered: root.now = Date.now()
    }

    FileView {
        id: store
        path: status.checked ? (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp")
            + "/dopamine-recording.json" : ""
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.apply(text())
    }

    // Antes de leer el estado se limpia el que dejara un proceso muerto.
    Process {
        id: status
        property bool checked: false
        command: ["python3", root.scriptPath, "status"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.available = this.text.includes("true")
                if (status.checked) store.reload()
                status.checked = true
            }
        }
    }

    ScriptQueue {
        id: orders
        script: root.scriptPath
        onFinished: store.reload()
    }
}
