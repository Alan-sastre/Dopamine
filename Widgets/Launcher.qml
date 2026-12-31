import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets
import "../Config"
import "../Services" as Svc
import "controls"
import "launcher"
import "overview"

// Launcher de aplicaciones — overlay a pantalla completa sobre el monitor
// enfocado. Se controla desde Svc.UI (barra o IPC). Con `overview` enseña
// además todos los escritorios mientras no se escribe nada.
PanelWindow {
    id: root

    // ── Pantalla: seguir al monitor enfocado ─────────────────────
    readonly property var focusedScreen: {
        const fm = Hyprland.focusedMonitor
        if (fm)
            for (const s of Quickshell.screens)
                if (Hyprland.monitorFor(s) === fm) return s
        return Quickshell.screens.length > 0 ? Quickshell.screens[0] : null
    }

    screen: root.focusedScreen

    anchors {
        top:    true
        bottom: true
        left:   true
        right:  true
    }

    color:           "transparent"
    visible:         Svc.UI.launcherOpen
    exclusionMode:   ExclusionMode.Ignore
    WlrLayershell.layer:         WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace:     "dopamine-launcher"

    readonly property bool overview: Svc.UI.overviewOpen
    // Con texto escrito, los resultados ocupan el sitio de los escritorios.
    readonly property bool showGrid: root.overview && search.text === ""

    // ── Secciones (solo en el lanzador compacto) ─────────────────
    readonly property var sections: [
        { value: "all", label: "Todo", placeholder: "Buscar aplicaciones…" },
        { value: "files", label: "Archivos", placeholder: "Buscar archivos…", prefix: "/" },
        { value: "clipboard", label: "Portapapeles", placeholder: "Buscar en lo copiado…", prefix: ";" },
        { value: "emojis", label: "Emojis", placeholder: "Buscar emojis…", prefix: ":" }
    ].filter(item => (item.value !== "files" || Svc.Files.available)
        && (item.value !== "emojis" || Svc.Emojis.available))
    readonly property var section: root.sections.find(
        item => item.value === Svc.UI.launcherSection) ?? root.sections[0]
    readonly property bool inSection: !root.overview && root.section.value !== "all"

    function openSection(name) {
        Svc.UI.launcherSection = name
        search.focusInput()
    }

    function stepSection(delta) {
        const index = root.sections.indexOf(root.section)
        const total = root.sections.length
        root.openSection(root.sections[(index + delta + total) % total].value)
    }

    // ── Búsqueda ─────────────────────────────────────────────────
    // Sin tildes: «audifonos» debe encontrar «Audífonos».
    function normalize(value) {
        return (value ?? "").toString().toLowerCase()
            .normalize("NFD").replace(/[\u0300-\u036f]/g, "")
    }

    function keywordList(app) {
        if (!app.keywords)
            return []
        return Array.isArray(app.keywords) ? app.keywords : [app.keywords]
    }

    function appHaystack(app) {
        const keywords = keywordList(app).map(keyword => normalize(keyword)).join(" ")
        return normalize(app.name) + " " + normalize(app.genericName) + " " +
               normalize(app.comment) + " " + keywords
    }

    // Puntuación para coincidencias por subsecuencia (p. ej. "vsc" -> "Visual Studio Code").
    function subsequenceScore(needle, haystack) {
        let matched = 0
        let last = -1
        let gaps = 0

        for (let i = 0; i < haystack.length && matched < needle.length; i++) {
            if (haystack[i] !== needle[matched])
                continue
            if (last >= 0)
                gaps += i - last - 1
            last = i
            matched++
        }

        if (matched < needle.length)
            return -1

        return Math.max(1, 14 - Math.min(12, gaps))
    }

    function termScore(term, app) {
        const name = normalize(app.name)

        if (name === term)
            return 120
        if (name.startsWith(term))
            return 100 - Math.min(20, name.length - term.length)

        const words = name.split(/\s+/).filter(Boolean)
        if (words.some(word => word.startsWith(term)))
            return 80
        if (name.includes(term))
            return 60
        if (normalize(app.genericName).includes(term))
            return 35
        if (normalize(app.comment).includes(term))
            return 25
        if (keywordList(app).some(keyword => normalize(keyword).includes(term)))
            return 30

        return subsequenceScore(term, name)
    }

    function scoreApp(app, terms) {
        let total = 0
        for (const term of terms) {
            const score = termScore(term, app)
            if (score < 0)
                return -1
            total += score
        }
        return total
    }

    // ── Resultados filtrados ─────────────────────────────────────
    readonly property var filteredApps: {
        if (root.inSection) return []
        const raw = normalize(search.text.trim())
        let apps = DesktopEntries.applications.values.filter(app => !app.noDisplay)

        if (raw === "")
            return apps.sort((a, b) => a.name.localeCompare(b.name))

        const terms = raw.split(/\s+/).filter(Boolean)

        if (!Settings.launcherFuzzy) {
            return apps
                .filter(app => terms.every(term => appHaystack(app).includes(term)))
                .sort((a, b) => a.name.localeCompare(b.name))
        }

        return apps
            .map(app => ({ app: app, score: scoreApp(app, terms) }))
            .filter(entry => entry.score >= 0)
            .sort((a, b) => b.score - a.score || a.app.name.localeCompare(b.app.name))
            .map(entry => entry.app)
    }

    // ── Calculadora ─────────────────────────────────────────────
    function evaluateExpression(input) {
        let text = input.trim()
        if (text.startsWith("=")) text = text.slice(1).trim()
        if (text.length === 0) return null
        if (!/[0-9]/.test(text)) return null
        if (!/^[0-9+\-*/().,%^ ]+$/.test(text)) return null
        if (!/[+\-*/^%]/.test(text)) return null

        let pos = 0
        function skip() { while (pos < text.length && text[pos] === " ") pos++ }
        function peek() { skip(); return text[pos] }
        function parseExpression() {
            let value = parseTerm()
            if (value === null) return null
            while (true) {
                const op = peek()
                if (op !== "+" && op !== "-") break
                pos++
                const rhs = parseTerm()
                if (rhs === null) return null
                value = op === "+" ? value + rhs : value - rhs
            }
            return value
        }
        function parseTerm() {
            let value = parseFactor()
            if (value === null) return null
            while (true) {
                const op = peek()
                if (op !== "*" && op !== "/" && op !== "%") break
                pos++
                const rhs = parseFactor()
                if (rhs === null) return null
                if (op === "*") value *= rhs
                else if (op === "/") value /= rhs
                else value %= rhs
            }
            return value
        }
        function parseFactor() {
            const op = peek()
            if (op === "-") { pos++; const v = parseFactor(); return v === null ? null : -v }
            if (op === "+") { pos++; return parseFactor() }
            let value = parsePrimary()
            if (value === null) return null
            if (peek() === "^") {
                pos++
                const exponent = parseFactor()
                if (exponent === null) return null
                value = Math.pow(value, exponent)
            }
            return value
        }
        function parsePrimary() {
            skip()
            if (text[pos] === "(") {
                pos++
                const value = parseExpression()
                if (value === null || peek() !== ")") return null
                pos++
                return value
            }
            const start = pos
            while (pos < text.length && /[0-9.,]/.test(text[pos])) pos++
            // Un solo separador decimal, coma o punto.
            const digits = text.slice(start, pos).replace(",", ".")
            if (!/^([0-9]+\.?[0-9]*|\.[0-9]+)$/.test(digits)) return null
            let value = parseFloat(digits)
            if (text[pos] === "%") { pos++; value /= 100 }
            return value
        }

        const result = parseExpression()
        skip()
        if (result === null || pos !== text.length || !isFinite(result)) return null
        return result
    }

    function formatNumber(value) {
        const rounded = Math.round(value * 1000000) / 1000000
        return String(rounded)
    }

    readonly property var calculator: {
        const value = root.evaluateExpression(search.text)
        if (value === null) return null
        const text = root.formatNumber(value)
        // Responde con el separador que se haya usado.
        return { value: value, text: search.text.includes(",") ? text.replace(".", ",") : text }
    }

    readonly property var commands: [
        { id: "settings", label: "Abrir ajustes", keywords: "ajustes config preferencias settings", icon: "󰒓" },
        { id: "notes", label: "Notas y tareas", keywords: "notas tareas pendientes notas", icon: "󰠮" },
        { id: "pomodoro", label: "Pomodoro", keywords: "pomodoro temporizador enfoque timer", icon: "󰔛" },
        { id: "wallpaper", label: "Cambiar fondo", keywords: "fondo wallpaper pared", icon: "󰸉" },
        { id: "clipboard", label: "Portapapeles", keywords: "portapapeles clipboard copiar", icon: "󰅍" },
        { id: "github", label: "Actividad de GitHub", keywords: "github contribuciones", icon: "󰊤" },
        { id: "control", label: "Centro de control", keywords: "centro control inicio calendario wifi bluetooth energia", icon: "󰕮" },
        { id: "processes", label: "Administrador de procesos", keywords: "procesos proceso tareas task manager matar cerrar administrador", icon: "󰻠" },
        { id: "lock", label: "Bloquear pantalla", keywords: "bloquear lock pantalla", icon: "󰌾" },
        { id: "suspend", label: "Suspender equipo", keywords: "suspender dormir sleep", icon: "󰒲" },
        { id: "mute", label: "Silenciar audio", keywords: "silenciar mute audio sonido", icon: "󰝟" },
        { id: "dnd", label: "No molestar", keywords: "no molestar dnd notificaciones", icon: "󰂛" },
        { id: "awake", label: "Mantener despierto", keywords: "pantalla encendida cafeina caffeine", icon: "󰅶" },
        { id: "nightlight", label: "Luz nocturna", keywords: "luz nocturna noche calida hyprsunset", icon: "󰖔" },
        { id: "weather", label: "Clima", keywords: "clima tiempo temperatura lluvia weather", icon: "󰖕" }
    ].filter(command => (command.id !== "nightlight" || Svc.NightLight.available)
        && (command.id !== "weather" || Settings.weatherEnabled))

    // Ventanas abiertas que coinciden por título o aplicación.
    readonly property var windowResults: {
        const terms = normalize(search.text.trim()).split(/\s+/).filter(Boolean)
        if (!root.overview || terms.length === 0) return []
        return Hyprland.toplevels.values
            .filter(window => {
                const haystack = normalize(window.title) + " "
                    + normalize(Svc.Workspaces.appName(window)) + " "
                    + normalize(Svc.Workspaces.appId(window))
                return terms.every(term => haystack.includes(term))
            })
            .slice(0, 5)
            .map(window => ({
                type: "window",
                title: window.title || Svc.Workspaces.appName(window),
                subtitle: window.workspace?.id > 0
                    ? "Escritorio " + window.workspace.id : "Escritorio especial",
                image: Svc.Workspaces.iconFor(window),
                window: window
            }))
    }

    readonly property var specialResults: {
        const query = normalize(search.text.trim())
        if (query === "" || root.inSection) return []
        const results = []

        if (root.calculator !== null) {
            results.push({
                type: "calc",
                title: "= " + root.calculator.text,
                subtitle: "Enter para copiar el resultado",
                icon: "󰃬",
                value: root.calculator.text
            })
        }

        const terms = query.split(/\s+/).filter(Boolean)
        for (const command of root.commands) {
            const haystack = normalize(command.label + " " + command.keywords)
            if (terms.every(term => haystack.includes(term))) {
                // Evita duplicar el comando si el usuario ya escribió la acción exacta.
                if (query === command.id || query === normalize(command.label)) {
                    results.unshift({
                        type: "command",
                        title: command.label,
                        subtitle: "Acción de Dopamine",
                        icon: command.icon,
                        command: command.id
                    })
                } else {
                    results.push({
                        type: "command",
                        title: command.label,
                        subtitle: "Acción de Dopamine",
                        icon: command.icon,
                        command: command.id
                    })
                }
            }
        }

        const found = root.windowResults.concat(results.slice(0, 5))
        if (found.length === 0 && root.filteredApps.length === 0 && !root.overview
                && Svc.Files.available && query.length >= Svc.Files.minimumLength) {
            found.push({
                type: "section",
                title: "Buscar «" + search.text.trim() + "» en archivos",
                subtitle: "",
                icon: "󰱼",
                section: "files"
            })
        }
        return found
    }

    function runCommand(id) {
        switch (id) {
        case "settings":
            Svc.UI.settingsPage = "appearance"
            Svc.UI.showSettings()
            break
        case "notes":
            Svc.UI.openIsland("notes")
            break
        case "pomodoro":
            Svc.UI.openIsland("pomodoro")
            break
        case "wallpaper":
            Svc.UI.openIsland("wallpaper")
            break
        case "clipboard":
            Svc.UI.openIsland("clipboard")
            break
        case "github":
            Svc.UI.openIsland("github")
            break
        case "control":
            Svc.UI.openIsland("home")
            break
        case "processes":
            Svc.UI.openIsland("processes")
            break
        case "lock":
            Svc.UI.closeLauncher()
            execProc.command = ["hyprlock"]
            execProc.running = true
            break
        case "suspend":
            Svc.UI.closeLauncher()
            execProc.command = ["systemctl", "suspend"]
            execProc.running = true
            break
        case "mute":
            Svc.Audio.toggleMute()
            Svc.UI.closeLauncher()
            break
        case "dnd":
            Svc.Notifications.toggleDnd()
            Svc.UI.closeLauncher()
            break
        case "weather":
            Svc.UI.openIsland("weather")
            break
        case "nightlight":
            Svc.NightLight.toggle()
            Svc.UI.closeLauncher()
            break
        case "awake":
            Svc.Idle.toggleAwake()
            Svc.UI.closeLauncher()
            break
        }
    }

    // Primero se cierra: mientras está abierto, el lanzador retiene el teclado.
    function goToWindow(window) {
        Svc.UI.closeLauncher()
        Svc.Workspaces.focusWindow(window)
    }

    function goToWorkspace(target) {
        const active = Hyprland.monitorFor(root.screen)?.activeWorkspace?.id
        Svc.UI.closeLauncher()
        if (target !== String(active)) Svc.Workspaces.focusWorkspace(target)
    }

    function runSpecial(item) {
        if (item.type === "window") {
            root.goToWindow(item.window)
        } else if (item.type === "calc") {
            copyProc.command = ["wl-copy", "--", item.value]
            copyProc.running = true
            Svc.UI.closeLauncher()
        } else if (item.type === "command") {
            root.runCommand(item.command)
        } else if (item.type === "section") {
            root.openSection(item.section)
        }
    }

    property var terminalProc: Process {
        command: ["true"]
    }

    function launch(app) {
        if (!app)
            return
        if (app.runInTerminal) {
            const terminal = String(Settings.terminalApp || "ghostty").toLowerCase()
            const raw = app.command && app.command.length > 0
                ? app.command : [app.execString]
            const args = []
            for (let i = 0; i < raw.length; i++) {
                const arg = String(raw[i])
                if (arg.length > 0 && !/%[fFuUdDnNickvm]/.test(arg))
                    args.push(arg)
            }
            terminalProc.command = [terminal, "-e"].concat(args)
            terminalProc.running = true
        } else {
            app.execute()
        }
        Svc.UI.closeLauncher()
    }

    // Posición elegida: primero los resultados especiales, luego las apps.
    property int cursor: 0

    PointerGuard { id: pointerGuard }

    function moveCursor(delta) {
        const total = root.specialResults.length + root.filteredApps.length
        root.cursor = Math.max(0, Math.min(total - 1, root.cursor + delta))
        const row = root.cursor - root.specialResults.length
        if (row >= 0) results.positionViewAtIndex(row, ListView.Contain)
    }

    function launchCurrent() {
        const row = root.cursor - root.specialResults.length
        if (row < 0) root.runSpecial(root.specialResults[root.cursor])
        else if (row < root.filteredApps.length) root.launch(root.filteredApps[row])
    }

    // Resetear al abrir y al pasar de una forma a la otra.
    onVisibleChanged: root.reset()
    onOverviewChanged: root.reset()

    function reset() {
        if (!root.visible) return
        search.text = Svc.UI.launcherPrefill
        Svc.UI.launcherPrefill = ""
        root.cursor = 0
        pointerGuard.reset()
        openAnimation.restart()
        Qt.callLater(() => search.focusInput())
    }

    Shortcut {
        sequence: "Escape"
        enabled: root.visible
        onActivated: Svc.UI.closeLauncher()
    }

    // ── Fondo y cierre al hacer click fuera ──────────────────────
    Rectangle {
        anchors.fill: parent
        color: Colors.overlayDim

        MouseArea {
            anchors.fill: parent
            onClicked: Svc.UI.closeLauncher()
        }
    }

    // ── Caja del launcher ────────────────────────────────────────
    RectangularShadow {
        anchors.fill: box
        radius: box.radius
        blur: 40
        color: Colors.shadow
        offset.x: 0
        offset.y: 10
        scale: box.scale
        opacity: box.opacity
    }

    Rectangle {
        id: box

        anchors.horizontalCenter: parent.horizontalCenter
        y: root.overview ? Math.max(48, (parent.height - height) / 2) : 120

        width: root.overview ? Math.max(Math.min(560, parent.width - 80),
                (gridLoader.item?.implicitWidth ?? 0) + 32)
            : Math.min(Settings.launcherWidth, parent.width - 80)
        height: root.overview ? (gridLoader.item?.implicitHeight ?? 0) + box.chromeHeight
            : Math.min(Settings.launcherHeight + sectionBar.height + 10, parent.height - 200)

        // Márgenes, buscador y pie alrededor de los escritorios.
        readonly property int chromeHeight: 16 + search.height + 10 + 10 + footer.height + 16
        // En la vista ancha, los resultados no se estiran de lado a lado.
        readonly property real resultsMargin: root.overview
            ? Math.max(16, (width - 720) / 2) : 16

        radius: Colors.shapeSheet
        color: Qt.rgba(Colors.bgAlt.r, Colors.bgAlt.g, Colors.bgAlt.b,
            Math.max(0.3, Math.min(1, Settings.launcherOpacity * Settings.panelOpacity)))
        transformOrigin: Item.Top

        ParallelAnimation {
            id: openAnimation
            NumberAnimation {
                target: box; property: "opacity"
                from: 0; to: 1; duration: Colors.animFast
            }
            NumberAnimation {
                target: box; property: "scale"
                from: 0.94; to: 1; duration: Colors.animShape
                easing.type: Easing.OutBack; easing.overshoot: Colors.overshoot
            }
        }

        // Absorber clicks dentro de la caja.
        MouseArea { anchors.fill: parent }

        TextBox {
            id: search
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 16
            implicitHeight: 52
            font.pixelSize: Colors.fontSizeXl
            icon: "󰍉"
            placeholder: root.overview
                ? "Buscar ventanas y aplicaciones…" : root.section.placeholder
            capturesTab: !root.overview
            capturesSides: root.inSection && root.section.value === "emojis"
            onTextChanged: {
                // Un prefijo a solas lleva a su sección.
                const target = root.overview ? undefined
                    : root.sections.find(item => item.prefix === search.text)
                if (target) {
                    search.text = ""
                    root.openSection(target.value)
                    return
                }
                root.cursor = 0
                results.positionViewAtBeginning()
            }
            onAccepted: {
                if (root.inSection) sectionLoader.item?.accept(false)
                else if (root.showGrid) gridLoader.item?.chooseCurrent()
                else root.launchCurrent()
            }
            onAlternateAccepted: if (root.inSection) sectionLoader.item?.accept(true)
            onErased: if (root.inSection) root.openSection("all")
            onTabbed: delta => root.stepSection(delta)
            onEscaped: Svc.UI.closeLauncher()
            onStepped: delta => {
                if (root.inSection) sectionLoader.item?.move(0, delta)
                else if (root.showGrid) gridLoader.item?.move(0, delta)
                else root.moveCursor(delta)
            }
            onSideStepped: delta => {
                if (root.inSection) sectionLoader.item?.move(delta, 0)
                else if (root.showGrid) gridLoader.item?.move(delta, 0)
            }
        }

        Segmented {
            id: sectionBar
            anchors.top: search.bottom
            anchors.topMargin: 10
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            visible: !root.overview
            stretch: true
            onCard: false
            options: root.sections
            current: root.section.value
            onSelected: value => root.openSection(value)
        }

        Loader {
            id: sectionLoader
            active: root.visible && root.inSection
            anchors.top: sectionBar.bottom
            anchors.topMargin: 10
            anchors.bottom: footer.top
            anchors.bottomMargin: 10
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 16
            anchors.rightMargin: 16

            sourceComponent: root.section.value === "files" ? filesSection
                : root.section.value === "clipboard" ? clipboardSection : emojisSection
        }

        Component {
            id: filesSection
            FileResults { query: search.text }
        }
        Component {
            id: clipboardSection
            ClipboardResults { query: search.text }
        }
        Component {
            id: emojisSection
            EmojiGrid { query: search.text }
        }

        // Solo existe con la vista abierta: cerrada no captura nada.
        Loader {
            id: gridLoader
            active: root.visible && root.overview
            visible: root.showGrid
            anchors.top: search.bottom
            anchors.topMargin: 10
            anchors.horizontalCenter: parent.horizontalCenter

            sourceComponent: WorkspaceGrid {
                width: implicitWidth
                height: implicitHeight
                monitor: Hyprland.monitorFor(root.screen)
                maxWidth: root.width - 112
                maxHeight: root.height - 96 - box.chromeHeight
                onWorkspaceChosen: target => root.goToWorkspace(target)
                onWindowChosen: window => root.goToWindow(window)
            }
        }

        // Calculadora y comandos rápidos
        Column {
            id: specials
            anchors.top: sectionBar.visible ? sectionBar.bottom : search.bottom
            anchors.topMargin: 10
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: box.resultsMargin
            anchors.rightMargin: box.resultsMargin
            spacing: 3
            visible: !root.showGrid && root.specialResults.length > 0

            Repeater {
                model: root.specialResults

                delegate: GroupRow {
                    id: special
                    required property var modelData
                    required property int index

                    implicitHeight: 50
                    first: index === 0
                    last: index === root.specialResults.length - 1
                    selected: index === root.cursor
                    accessibleName: modelData.title
                    onClicked: root.runSpecial(modelData)

                    Text {
                        id: glyph
                        width: 34
                        horizontalAlignment: Text.AlignHCenter
                        anchors.verticalCenter: parent.verticalCenter
                        text: special.modelData.icon ?? ""
                        color: special.selected ? special.ink : Colors.accent
                        font.family: Colors.iconFont
                        font.pixelSize: 20

                        IconImage {
                            anchors.centerIn: parent
                            visible: special.modelData.type === "window"
                            implicitSize: 26
                            source: special.modelData.image ?? ""
                        }
                    }

                    Text {
                        anchors.left: glyph.right
                        anchors.leftMargin: 12
                        anchors.right: hint.left
                        anchors.rightMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        text: special.modelData.title
                        textFormat: Text.PlainText
                        color: special.ink
                        font.family: Colors.fontUi
                        font.pixelSize: special.modelData.type === "calc"
                            ? Colors.fontSizeXl : Colors.fontSizeMd
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                    }

                    Text {
                        id: hint
                        anchors.right: parent.right
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: special.modelData.subtitle
                        color: special.softInk
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                    }
                }
            }
        }

        ListView {
            id: results
            anchors.top: specials.visible ? specials.bottom
                : sectionBar.visible ? sectionBar.bottom : search.bottom
            anchors.topMargin: 10
            anchors.bottom: footer.top
            anchors.bottomMargin: 10
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: box.resultsMargin
            anchors.rightMargin: box.resultsMargin
            clip: true
            spacing: 2
            visible: !root.showGrid && !root.inSection
            model: root.filteredApps
            boundsBehavior: Flickable.StopAtBounds

            delegate: Rectangle {
                id: entry
                required property var modelData
                required property int index

                readonly property int position: root.specialResults.length + index
                readonly property bool selected: position === root.cursor
                readonly property color ink: selected
                    ? Colors.inkOn(Colors.accent) : Colors.textStrong

                width: results.width
                height: 54
                radius: selected ? Colors.shapeActive : Colors.shapeCard
                color: selected ? Colors.accent : "transparent"

                Accessible.role: Accessible.ListItem
                Accessible.name: modelData.name
                Accessible.selected: selected
                Accessible.onPressAction: root.launch(modelData)

                Behavior on color { ColorAnimation { duration: Colors.animFast } }
                Behavior on radius {
                    NumberAnimation {
                        duration: Colors.animShape
                        easing.type: Easing.OutBack
                        easing.overshoot: Colors.overshoot
                    }
                }

                IconImage {
                    id: appIcon
                    x: 14
                    anchors.verticalCenter: parent.verticalCenter
                    implicitSize: 34
                    source: Quickshell.iconPath(entry.modelData.icon, "application-x-executable")
                }

                Column {
                    anchors.left: appIcon.right
                    anchors.leftMargin: 12
                    anchors.right: parent.right
                    anchors.rightMargin: 16
                    anchors.verticalCenter: parent.verticalCenter

                    Text {
                        width: parent.width
                        text: entry.modelData.name
                        color: entry.ink
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeMd
                        font.weight: Font.Medium
                        elide: Text.ElideRight
                    }

                    Text {
                        width: parent.width
                        visible: Settings.launcherDescriptions && text !== ""
                        text: entry.modelData.genericName || entry.modelData.comment || ""
                        color: entry.selected ? entry.ink : Colors.textOnCard
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                        elide: Text.ElideRight
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPositionChanged: mouse => {
                        if (pointerGuard.moved(mapToItem(null, mouse.x, mouse.y)))
                            root.cursor = entry.position
                    }
                    onClicked: root.launch(entry.modelData)
                }
            }
        }

        EmptyState {
            anchors.centerIn: results
            width: results.width
            visible: results.visible && root.filteredApps.length === 0
                && root.specialResults.length === 0
            icon: "󰍉"
            title: "Sin resultados"
            hint: "Prueba con otro término."
        }

        // Pie: ayudas de teclado + ajustes
        Item {
            id: footer
            readonly property int windowCount: gridLoader.item?.windowCount ?? 0

            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 16
            height: 34

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 4
                anchors.right: settingsButton.left
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                text: root.inSection ? sectionLoader.item?.summary ?? ""
                    : root.showGrid
                    ? footer.windowCount + (footer.windowCount === 1 ? " ventana" : " ventanas")
                        + "  ·  ↵ ir  ·  ←↑↓→ moverse  ·  arrastra para mover  ·  esc cerrar"
                    : results.count + (results.count === 1 ? " aplicación" : " aplicaciones")
                        + "  ·  ↵ abrir  ·  ↑↓ navegar"
                        + (root.overview ? "" : "  ·  ⇥ sección") + "  ·  esc cerrar"
                color: Colors.textOnCard
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                elide: Text.ElideRight
            }

            ExpressiveButton {
                id: settingsButton
                anchors.right: parent.right
                implicitHeight: 34
                icon: "󰒓"
                text: "Ajustes"
                onClicked: {
                    Svc.UI.settingsPage = "appearance"
                    Svc.UI.showSettings()
                }
            }
        }
    }

    Process {
        id: copyProc
        command: ["wl-copy", ""]
    }

    Process {
        id: execProc
        command: ["true"]
    }
}
