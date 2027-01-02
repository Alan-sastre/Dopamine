pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

// Capturas de pantalla, en foto, vídeo o texto: región, ventana o monitor entero. El selector
// (Widgets/CaptureSelector.qml) congela la imagen y recorta; aquí se decide
// en qué paso está cada captura, y scripts/capture.py la guarda y la copia.
Scope {
    id: root

    // "idle", "clearing" (se oculta la tarjeta anterior), "freezing",
    // "selecting", "saving" o "reading" (se lee el texto de la zona).
    property string stage: "idle"
    readonly property bool selectorNeeded: root.stage === "freezing"
        || root.stage === "selecting" || root.stage === "saving" && root.cropping
    property bool cropping: false

    // Monitor bajo el puntero; Enter captura ese.
    property string hoveredScreen: ""

    // "photo", "video" o "text". En foto y vídeo, lo elegido queda marcado en
    // `chosen` para ajustarlo; el texto se copia en cuanto se elige.
    property string mode: "photo"
    readonly property bool video: root.mode === "video"
    readonly property var modes: Recording.active ? ["photo", "text"] : ["photo", "video", "text"]
    // Si está instalado el lector de texto.
    property bool readerAvailable: true
    // "region", "window" o "screen".
    property string scope: "region"
    // { screen, target, label, area }; `area` es null con la pantalla entera.
    property var chosen: null

    // Foto marcada: se puede ajustar la zona y dibujar encima.
    readonly property bool editing: root.mode === "photo" && root.chosen !== null
    // "adjust", "arrow", "box", "text" o "hide".
    property string tool: "adjust"
    readonly property var inks: [
        { name: "Rojo", value: "#ff453a" },
        { name: "Amarillo", value: "#ffd60a" },
        { name: "Verde", value: "#30d158" },
        { name: "Azul", value: "#0a84ff" },
        { name: "Blanco", value: "#ffffff" }
    ]
    property string ink: root.inks[0].value
    // Dibujos sobre la foto; los pinta Widgets/CaptureMark.qml.
    property var marks: []
    // "store" guarda y copia; "copy" solo copia.
    property string output: "store"

    onChosenChanged: {
        if (root.chosen !== null) return
        root.tool = "adjust"
        root.marks = []
    }

    function addMark(mark) {
        root.marks = root.marks.concat([mark])
    }

    function undoMark() {
        root.marks = root.marks.slice(0, -1)
    }

    // Última captura o grabación guardada, para la tarjeta.
    property string path: ""
    property string preview: ""
    property string cardTitle: ""
    property bool cardOpen: false
    property bool cardHovered: false
    // Alto que ocupa la tarjeta: los avisos se colocan encima.
    property real cardSpace: 0

    property string pendingMode: ""
    readonly property string scriptPath:
        Qt.resolvedUrl("../scripts/capture.py").toString().replace("file://", "")

    signal screenChosen(string name)
    signal photoRequested()

    // ── Inicio ───────────────────────────────────────────────────
    function toggleSelector() {
        if (root.stage === "selecting" || root.stage === "freezing") {
            root.cancel()
            return
        }
        root.setMode("photo")
        root.begin("select")
    }

    // Abre el selector en vídeo; si ya se está grabando, para y guarda.
    function toggleRecording() {
        if (Recording.active) {
            Recording.stop()
            return
        }
        if (root.stage === "selecting" && root.video) {
            root.cancel()
            return
        }
        if (root.stage === "idle")
            root.begin("select")
        root.setMode("video")
    }

    // Abre el selector para copiar texto, o lo cierra si ya está en ese modo.
    function toggleText() {
        if (root.stage === "selecting" && root.mode === "text") {
            root.cancel()
            return
        }
        if (root.stage === "idle")
            root.begin("select")
        root.setMode("text")
    }

    function nextMode() {
        root.setMode(root.modes[(root.modes.indexOf(root.mode) + 1) % root.modes.length])
    }

    function setMode(mode) {
        root.mode = root.modes.includes(mode) ? mode : "photo"
        root.scope = "region"
        root.chosen = null
        // Puede que se haya instalado el grabador desde la última vez.
        if (root.video && !Recording.available)
            Recording.check()
        if (root.mode === "text")
            readerCheck.running = true
    }

    // En texto, «Pantalla» se lee sin más pasos; si no, queda marcada.
    function setScope(scope) {
        if (scope === "screen" && root.mode === "text") {
            root.chooseScreen()
            return
        }
        root.scope = scope
        root.chosen = null
        if (scope === "screen")
            root.markScreen(root.hoveredScreen)
    }

    function markScreen(name) {
        root.chosen = { screen: name, target: name, label: "toda la pantalla", area: null }
    }

    function captureScreen() {
        root.begin("screen")
    }

    function begin(mode) {
        if (root.stage !== "idle")
            return
        root.pendingMode = mode
        root.stage = "clearing"
        // Ni la tarjeta anterior ni los avisos deben salir en la captura.
        if (root.cardOpen || Toast.items.length > 0) clearDelay.restart()
        else root.start()
        Toast.clear()
    }

    function start() {
        root.cardOpen = false
        root.hoveredScreen = Hyprland.focusedMonitor?.name ?? ""
        if (root.pendingMode === "select") {
            Hyprland.refreshMonitors()
            Hyprland.refreshToplevels()
            root.stage = "freezing"
        } else {
            root.stage = "saving"
            root.run("screen", root.hoveredScreen)
        }
    }

    // ── Selector ─────────────────────────────────────────────────
    function frozen() {
        if (root.stage !== "freezing")
            return
        root.stage = "selecting"
        // Lo que hubiera abierto ya está en la imagen y retendría el teclado.
        UI.closeAll()
    }

    function chooseScreen() {
        if (root.stage === "selecting")
            root.screenChosen(root.hoveredScreen)
    }

    // Intro: sin nada marcado elige la pantalla; después guarda o graba.
    function accept() {
        if (root.chosen === null) root.setScope("screen")
        else if (root.video) root.record()
        else root.finishPhoto("store")
    }

    // Escape: primero deja la herramienta, luego suelta lo marcado y después cierra.
    function back() {
        if (root.chosen === null) root.cancel()
        else if (root.tool !== "adjust") root.tool = "adjust"
        else root.restart()
    }

    function restart() {
        root.scope = "region"
        root.chosen = null
    }

    function finishPhoto(output) {
        if (root.stage !== "selecting" || !root.editing)
            return
        root.output = output
        root.photoRequested()
    }

    function record() {
        if (root.stage !== "selecting" || root.chosen === null || !Recording.available)
            return
        root.stage = "idle"
        Recording.start(root.chosen.target)
    }

    function cancel() {
        if (root.stage === "freezing" || root.stage === "selecting")
            root.stage = "idle"
    }

    // El recorte pasa por la carpeta temporal de la sesión, que está en RAM.
    function temporaryPath() {
        return (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp")
            + "/dopamine-captura-" + Date.now() + ".png"
    }

    function beginCrop() {
        root.cropping = true
        root.stage = "saving"
    }

    function store(temporary) {
        root.cropping = false
        if (root.mode === "text") {
            root.stage = "reading"
            reader.command = ["python3", root.readerPath, "read", temporary]
            reader.running = true
        } else {
            root.run(root.output, temporary)
        }
    }

    // ── Texto ────────────────────────────────────────────────────
    readonly property string readerPath: Quickshell.shellPath("scripts/ocr.py")

    function readDone(raw) {
        if (root.stage !== "reading")
            return
        root.stage = "idle"
        let result = null
        try {
            result = JSON.parse(raw)
        } catch (error) {
            result = { text: "", error: "No se pudo leer el texto" }
        }
        if (result.error !== "") Toast.error(result.error, "󰊄", 5000)
        else Toast.success("Texto copiado · «" + result.text + "»", "󰊄", 5000)
    }

    Process {
        id: reader
        stdout: StdioCollector {
            onStreamFinished: root.readDone(this.text)
        }
    }

    Process {
        id: readerCheck
        command: ["python3", root.readerPath, "status"]
        stdout: StdioCollector {
            onStreamFinished: root.readerAvailable = this.text.includes("true")
        }
    }

    // Solo avisa si tarda, como con la pantalla entera llena de texto.
    Timer {
        interval: 900
        running: root.stage === "reading"
        onTriggered: Toast.info("Leyendo el texto…", "󰊄")
    }

    // ── Guardado ─────────────────────────────────────────────────
    function run(mode, argument) {
        saver.command = ["python3", root.scriptPath, mode, argument]
        saver.running = true
    }

    function fail(message) {
        root.stage = "idle"
        root.cropping = false
        Toast.error(message, "󰄀", 5000)
    }

    function finish(raw) {
        if (root.stage !== "saving")
            return
        let result = null
        try {
            result = JSON.parse(raw)
        } catch (error) {
            root.fail("No se pudo guardar la captura")
            return
        }
        if (result.error !== "") {
            root.fail(result.error)
            return
        }
        root.stage = "idle"
        if (result.path === "") {
            Toast.success("Captura copiada", "󰄀")
            return
        }
        root.showCard(result.path, result.path,
            result.copied ? "Guardada y copiada" : "Guardada, sin copiar")
        if (!result.copied)
            Toast.error("Captura guardada, pero no se pudo copiar", "󰄀", 5000)
    }

    // ── Tarjeta ──────────────────────────────────────────────────
    function showCard(path, preview, title) {
        root.path = path
        root.preview = preview
        root.cardTitle = title
        root.cardOpen = true
        root.keepCard()
    }

    function keepCard() {
        if (root.cardOpen && !root.cardHovered) cardTimer.restart()
        else cardTimer.stop()
    }

    onCardHoveredChanged: root.keepCard()

    function closeCard() {
        root.cardOpen = false
        cardTimer.stop()
    }

    function openFile() {
        Quickshell.execDetached(["xdg-open", root.path])
        root.closeCard()
    }

    function openFolder() {
        Quickshell.execDetached(["xdg-open", root.path.replace(/\/[^/]*$/, "")])
        root.closeCard()
    }

    Timer {
        id: cardTimer
        interval: 5000
        onTriggered: root.closeCard()
    }

    Timer {
        id: clearDelay
        interval: 60
        onTriggered: root.start()
    }

    // Ningún fallo debe dejar la pantalla tapada o la captura a medias.
    Timer {
        interval: root.stage === "freezing" ? 1500 : root.stage === "reading" ? 30000 : 20000
        running: ["freezing", "saving", "reading"].includes(root.stage)
        onTriggered: root.fail(root.stage === "reading" ? "No se pudo leer el texto"
            : "No se pudo capturar la pantalla")
    }

    Process {
        id: saver
        stdout: StdioCollector {
            onStreamFinished: root.finish(this.text)
        }
    }

    IpcHandler {
        target: "capture"

        function select(): void { root.toggleSelector() }
        function screen(): void { root.captureScreen() }
        function record(): void { root.toggleRecording() }
        function text(): void { root.toggleText() }
        function pauseRecording(): void { Recording.togglePause() }
        function cancel(): void { root.cancel() }
    }
}
