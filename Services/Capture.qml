pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

// Capturas de pantalla: región, ventana o monitor entero. El selector
// (Widgets/CaptureSelector.qml) congela la imagen y recorta; aquí se decide
// en qué paso está cada captura, y scripts/capture.py la guarda y la copia.
Scope {
    id: root

    // "idle", "clearing" (se oculta la tarjeta anterior), "freezing",
    // "selecting" o "saving".
    property string stage: "idle"
    readonly property bool selectorNeeded: root.stage === "freezing"
        || root.stage === "selecting" || root.stage === "saving" && root.cropping
    property bool cropping: false

    // Monitor bajo el puntero; Enter captura ese.
    property string hoveredScreen: ""

    // Con `video`, lo elegido no se guarda al momento: queda marcado en
    // `chosen` hasta que se pulsa «Grabar».
    property bool video: false
    // "region", "window" o "screen".
    property string scope: "region"
    // { screen, target, label, area }; `area` es null con la pantalla entera.
    property var chosen: null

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

    // ── Inicio ───────────────────────────────────────────────────
    function toggleSelector() {
        if (root.stage === "selecting" || root.stage === "freezing") {
            root.cancel()
            return
        }
        root.setVideo(false)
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
        root.setVideo(true)
    }

    function setVideo(on) {
        root.video = on && !Recording.active
        root.scope = "region"
        root.chosen = null
        // Puede que se haya instalado el grabador desde la última vez.
        if (root.video && !Recording.available)
            Recording.check()
    }

    // En foto, «Pantalla» captura sin más pasos; en vídeo solo la marca.
    function setScope(scope) {
        if (scope === "screen" && !root.video) {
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
        // La tarjeta anterior no debe salir en la captura siguiente.
        if (root.cardOpen) clearDelay.restart()
        else root.start()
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

    // Intro: en vídeo empieza a grabar lo marcado; en foto captura la pantalla.
    function accept() {
        if (!root.video) root.chooseScreen()
        else if (root.chosen === null) root.setScope("screen")
        else root.record()
    }

    // Escape: primero suelta lo marcado y después cierra.
    function back() {
        if (root.chosen === null) {
            root.cancel()
            return
        }
        root.scope = "region"
        root.chosen = null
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
        root.run("store", temporary)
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
        if (result.path === "") {
            root.fail(result.error)
            return
        }
        root.stage = "idle"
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
        interval: root.stage === "freezing" ? 1500 : 20000
        running: root.stage === "freezing" || root.stage === "saving"
        onTriggered: root.fail("No se pudo capturar la pantalla")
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
        function pauseRecording(): void { Recording.togglePause() }
        function cancel(): void { root.cancel() }
    }
}
