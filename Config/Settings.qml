pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Ajustes persistentes de Dopamine.
// Se guardan en ~/.config/dopamine/settings.json y se aplican en caliente.
Scope {
    id: root

    readonly property string version: "0.14.0"
    readonly property string configDir: (Quickshell.env("XDG_CONFIG_HOME")
        || (Quickshell.env("HOME") + "/.config")) + "/dopamine"
    readonly property string configPath: configDir + "/settings.json"
    // Falso hasta leer el archivo; antes solo hay valores de fábrica.
    property bool ready: false

    // ── Apariencia ───────────────────────────────────────────────
    property alias theme:       adapter.theme
    property alias accent:      adapter.accent
    property alias fontFamily:  adapter.fontFamily
    property alias fontUi:      adapter.fontUi
    property alias fontScale:   adapter.fontScale
    property alias locale:      adapter.locale
    property alias githubUser:  adapter.githubUser
    property alias wallpaperDirs: adapter.wallpaperDirs
    property alias launcherOpacity: adapter.launcherOpacity
    property alias terminalApp: adapter.terminalApp
    property alias terminalFont: adapter.terminalFont
    property alias terminalFontSize: adapter.terminalFontSize
    property alias terminalOpacity: adapter.terminalOpacity
    property alias terminalPadding: adapter.terminalPadding
    property alias clock24h:    adapter.clock24h
    property alias pomodoroFocus:    adapter.pomodoroFocus
    property alias pomodoroShort:    adapter.pomodoroShort
    property alias pomodoroLong:     adapter.pomodoroLong
    property alias pomodoroInterval: adapter.pomodoroInterval
    property alias pomodoroAutoStart: adapter.pomodoroAutoStart
    property alias pomodoroNotify:   adapter.pomodoroNotify
    property alias animationsEnabled: adapter.animationsEnabled
    property alias menuOpacity: adapter.menuOpacity
    property alias panelOpacity: adapter.panelOpacity

    // ── Barra ────────────────────────────────────────────────────
    property alias barStyle:     adapter.barStyle
    property alias barPosition:  adapter.barPosition
    property alias barHeight:    adapter.barHeight
    property alias barOpacity:   adapter.barOpacity
    property alias chipOpacity:  adapter.chipOpacity
    property alias barColor:     adapter.barColor
    property alias chipColor:    adapter.chipColor
    property alias barInk:       adapter.barInk
    property alias barAccent:    adapter.barAccent
    property alias barDots:      adapter.barDots
    property alias barWave:      adapter.barWave
    property alias barMargin:    adapter.barMargin
    property alias barMarginX:   adapter.barMarginX
    property alias barMarginY:   adapter.barMarginY
    property alias barPadding:   adapter.barPadding
    property alias barBorderWidth: adapter.barBorderWidth
    property alias barRadius:    adapter.barRadius
    property alias radius:       adapter.radius
    property alias showSeparators: adapter.showSeparators
    property alias workspaceCount: adapter.workspaceCount
    property alias islandEnabled: adapter.islandEnabled
    property alias barAutohide: adapter.barAutohide
    property alias barReserveSpace: adapter.barReserveSpace
    property alias barSides: adapter.barSides
    property alias screenCorners: adapter.screenCorners
    property alias screenCornerRadius: adapter.screenCornerRadius
    property alias barShadow: adapter.barShadow
    property alias workspaceStyle: adapter.workspaceStyle
    property alias chipStyle: adapter.chipStyle
    property alias chipFigure: adapter.chipFigure
    property alias islandShowMedia: adapter.islandShowMedia
    property alias islandShowNotifications: adapter.islandShowNotifications
    property alias barPopovers: adapter.barPopovers
    property alias volumeMode: adapter.volumeMode
    property alias soundVisual: adapter.soundVisual
    property alias mediaVisual: adapter.mediaVisual
    property alias islandShowGithub: adapter.islandShowGithub
    property alias islandShowClipboard: adapter.islandShowClipboard
    property alias cpuVisual: adapter.cpuVisual
    property alias ramVisual: adapter.ramVisual
    property alias gpuVisual: adapter.gpuVisual

    // Márgenes efectivos: los valores nuevos empiezan en -1 para heredar
    // el margen antiguo y no romper configuraciones existentes.
    readonly property int effectiveBarMarginX: barMarginX >= 0 ? barMarginX : barMargin
    readonly property int effectiveBarMarginY: barMarginY >= 0 ? barMarginY : barMargin

    // ── Layout de módulos ───────────────────────────────────────
    property alias leftModules:   adapter.leftModules
    property alias centerModules: adapter.centerModules
    property alias rightModules:  adapter.rightModules
    property alias hiddenModules: adapter.hiddenModules

    // ── Wallpaper ───────────────────────────────────────────────
    property alias wallpaperSync: adapter.wallpaperSync

    // ── Widgets de escritorio ───────────────────────────────────
    property alias desktopWidgetsEnabled: adapter.desktopWidgetsEnabled
    property alias desktopClockEnabled:   adapter.desktopClockEnabled
    property alias desktopSystemEnabled:  adapter.desktopSystemEnabled
    property alias desktopClockX:         adapter.desktopClockX
    property alias desktopClockY:         adapter.desktopClockY
    property alias desktopSystemX:        adapter.desktopSystemX
    property alias desktopSystemY:        adapter.desktopSystemY
    property alias desktopWidgetsScale:   adapter.desktopWidgetsScale

    // ── Módulos visibles ─────────────────────────────────────────
    property alias showLauncherButton: adapter.showLauncherButton
    property alias showWorkspaces:     adapter.showWorkspaces
    property alias showClock:          adapter.showClock
    property alias showDate:           adapter.showDate
    property alias showCpu:            adapter.showCpu
    property alias showRam:            adapter.showRam
    property alias showBattery:        adapter.showBattery
    property alias showVolume:         adapter.showVolume
    property alias showTimeRight:      adapter.showTimeRight
    property alias showMedia:          adapter.showMedia
    property alias showNotifications:  adapter.showNotifications

    // ── Launcher ─────────────────────────────────────────────────
    property alias launcherWidth:        adapter.launcherWidth
    property alias launcherHeight:       adapter.launcherHeight
    property alias launcherDescriptions: adapter.launcherDescriptions
    property alias launcherFuzzy:        adapter.launcherFuzzy
    property alias overviewThumbnails:   adapter.overviewThumbnails

    // ── Dock ─────────────────────────────────────────────────────
    property alias dockEnabled:     adapter.dockEnabled
    // "bottom", "left" o "right".
    property alias dockPosition:    adapter.dockPosition
    property alias dockAutohide:    adapter.dockAutohide
    property alias dockSize:        adapter.dockSize
    // Cuánto crece el icono señalado, en tanto por ciento; 0 = nada.
    property alias dockGrowth:      adapter.dockGrowth
    property alias dockGap:         adapter.dockGap
    property alias dockPadding:     adapter.dockPadding
    property alias dockMargin:      adapter.dockMargin
    property alias dockRadius:      adapter.dockRadius
    property alias dockOpacity:     adapter.dockOpacity
    property alias dockBorder:      adapter.dockBorder
    property alias dockRunning:     adapter.dockRunning
    // Botón del lanzador: "start", "end" o "hidden".
    property alias dockLauncher:    adapter.dockLauncher
    property alias dockSeparators:  adapter.dockSeparators
    // Marca de las abiertas: "dots", "line" o "none".
    property alias dockIndicator:   adapter.dockIndicator
    property alias dockLabels:      adapter.dockLabels
    // Identificadores de las aplicaciones fijadas, separados por comas.
    property alias dockPinned:      adapter.dockPinned
    property alias trayOrder:       adapter.trayOrder

    // ── Clima ────────────────────────────────────────────────────
    property alias weatherEnabled: adapter.weatherEnabled
    property alias weatherCity: adapter.weatherCity
    property alias weatherLatitude: adapter.weatherLatitude
    property alias weatherLongitude: adapter.weatherLongitude
    property alias weatherFahrenheit: adapter.weatherFahrenheit

    // ── Pantalla ─────────────────────────────────────────────────
    // Minutos sin uso hasta apagarla; 0 = nunca.
    property alias screenOffMinutes: adapter.screenOffMinutes
    // Sonido al llegar una notificación.
    property alias notificationSound: adapter.notificationSound
    // Sonido de las grabaciones de pantalla.
    property alias recordAudio: adapter.recordAudio
    property alias recordMicrophone: adapter.recordMicrophone
    property alias nightLight: adapter.nightLight
    property alias nightLightTemperature: adapter.nightLightTemperature
    property alias nightLightSchedule: adapter.nightLightSchedule
    // Horas en minutos desde medianoche.
    property alias nightLightStart: adapter.nightLightStart
    property alias nightLightEnd: adapter.nightLightEnd
    // Con horario, hasta cuándo manda `nightLight` (ms); 0 = no manda.
    property alias nightLightUntil: adapter.nightLightUntil

    // Todo lo del dock salvo si se muestra, si se esconde y las aplicaciones fijadas.
    function resetDockStyle(): void {
        dockPosition = "bottom"
        dockSize = 48
        dockGrowth = 45
        dockGap = 8
        dockPadding = 8
        dockMargin = 6
        dockRadius = 16
        dockOpacity = 0.9
        dockBorder = true
        dockRunning = true
        dockLauncher = "end"
        dockSeparators = true
        dockIndicator = "dots"
        dockLabels = true
    }

    // ── Valores por defecto ──────────────────────────────────────
    function reset(): void {
        theme = "tokyonight"
        accent = ""
        fontFamily = "JetBrainsMono Nerd Font"
        fontUi = "Adwaita Sans"
        fontScale = 1.0
        locale = "es_MX"
        githubUser = ""
        wallpaperDirs = "~/Pictures/Wallpapers\n~/Imágenes/Wallpapers"
        launcherOpacity = 1.0
        terminalApp = "ghostty"
        terminalFont = "JetBrainsMono Nerd Font"
        terminalFontSize = 12
        terminalOpacity = 0.95
        terminalPadding = 12
        clock24h = true
        pomodoroFocus = 25
        pomodoroShort = 5
        pomodoroLong = 15
        pomodoroInterval = 4
        pomodoroAutoStart = true
        pomodoroNotify = true
        animationsEnabled = true
        menuOpacity = 0.9
        panelOpacity = 1.0

        barStyle = "integrated"
        barPosition = "top"
        barHeight = 34
        barOpacity = 0.85
        chipOpacity = 1
        barColor = ""
        chipColor = ""
        barInk = ""
        barAccent = ""
        barDots = ""
        barWave = ""
        barMargin = 8
        barMarginX = -1
        barMarginY = -1
        barPadding = 8
        barBorderWidth = 1
        barRadius = 16
        radius = 14
        showSeparators = true
        workspaceCount = 5
        islandEnabled = true
        barAutohide = false
        barReserveSpace = true
        barSides = "full"
        screenCorners = false
        screenCornerRadius = 18
        barShadow = true
        workspaceStyle = "numbers"
        chipStyle = "icon"
        chipFigure = "always"
        islandShowMedia = true
        islandShowNotifications = true
        barPopovers = true
        volumeMode = "full"
        soundVisual = "slider"
        mediaVisual = "wave"
        islandShowGithub = true
        islandShowClipboard = true
        cpuVisual = "default"
        ramVisual = "default"
        gpuVisual = "default"

        leftModules = "launcher,workspaces"
        centerModules = "clock,date"
        rightModules = "cpu,ram,battery,volume,notifications,media,settings"
        hiddenModules = ""

        wallpaperSync = false

        desktopWidgetsEnabled = false
        desktopClockEnabled = true
        desktopSystemEnabled = true
        desktopClockX = 0.07
        desktopClockY = 0.16
        desktopSystemX = 0.07
        desktopSystemY = 0.42
        desktopWidgetsScale = 1.0

        showLauncherButton = true
        showWorkspaces = true
        showClock = true
        showDate = true
        showCpu = true
        showRam = true
        showBattery = true
        showVolume = true
        showTimeRight = false
        showMedia = true
        showNotifications = true

        launcherWidth = 640
        launcherHeight = 460
        launcherDescriptions = true
        launcherFuzzy = true
        overviewThumbnails = true

        dockEnabled = true
        dockAutohide = false
        resetDockStyle()
        dockPinned = "firefox,thunar,com.mitchellh.ghostty"
        trayOrder = ""

        weatherEnabled = false
        weatherCity = ""
        weatherLatitude = 0
        weatherLongitude = 0
        weatherFahrenheit = false

        screenOffMinutes = 0
        notificationSound = true
        recordAudio = true
        recordMicrophone = false
        nightLight = false
        nightLightTemperature = 4000
        nightLightSchedule = false
        nightLightStart = 1140
        nightLightEnd = 420
        nightLightUntil = 0

        adapter.schemaVersion = 4
    }

    // Las configuraciones creadas antes de v0.4.0 no tienen las claves
    // nuevas. JsonAdapter las inicializa a 0, así que aplicamos los valores
    // por defecto una sola vez y marcamos el esquema como migrado.
    function migrate() {
        if (adapter.schemaVersion >= 4 || _migrating) return
        _migrating = true
        if (adapter.schemaVersion < 1) {
            barMarginX = -1
            barMarginY = -1
        }
        // Solo rellenamos geometría que nunca se ha tocado; así respetamos
        // a quien ya haya elegido 0 px conscientemente.
        if (barPadding === 0 && barBorderWidth === 0 && barRadius === 0) {
            barPadding = 8
            barBorderWidth = 1
            barRadius = 16
        }
        // Esquema 4: el diseño antiguo era demasiado cuadrado. Subimos los
        // radios solo si siguen en valores de esquinas duras.
        if (radius < 8) radius = 14
        if (barRadius < 10) barRadius = 16
        if (barHeight < 30) barHeight = 32
        adapter.schemaVersion = 4
        _migrating = false
        saveTimer.restart()
    }
    property bool _migrating: false

    // ── Layout de módulos ────────────────────────────────────────
    function modulesFor(side) {
        const raw = side === "left" ? leftModules
            : side === "center" ? centerModules
            : rightModules
        return raw.split(",")
            .map(id => id.trim())
            .filter(id => id.length > 0 && Modules.exists(id))
    }

    function setModulesFor(side, ids) {
        const clean = ids
            .filter((id, index, all) => Modules.exists(id) && all.indexOf(id) === index)
            .join(",")
        if (side === "left") leftModules = clean
        else if (side === "center") centerModules = clean
        else rightModules = clean
    }

    function moduleSide(id) {
        if (modulesFor("left").indexOf(id) !== -1) return "left"
        if (modulesFor("center").indexOf(id) !== -1) return "center"
        if (modulesFor("right").indexOf(id) !== -1) return "right"
        return ""
    }

    function moveModule(id, side, index) {
        if (!Modules.exists(id)) return
        const target = side === "left" || side === "center" || side === "right" ? side : "right"
        const layout = {
            left: modulesFor("left").filter(x => x !== id),
            center: modulesFor("center").filter(x => x !== id),
            right: modulesFor("right").filter(x => x !== id)
        }
        // Lo que se coloca desde la bandeja debe verse, aunque se ocultara antes.
        if (moduleSide(id) === "") setModuleVisible(id, true)
        const list = layout[target]
        const at = index === undefined || index < 0
            ? list.length
            : Math.max(0, Math.min(index, list.length))
        list.splice(at, 0, id)
        setModulesFor("left", layout.left)
        setModulesFor("center", layout.center)
        setModulesFor("right", layout.right)
    }

    function moveModuleStep(id, delta) {
        const side = moduleSide(id)
        if (side === "") return
        const ids = modulesFor(side)
        const from = ids.indexOf(id)
        const to = Math.max(0, Math.min(ids.length - 1, from + delta))
        if (from === to) return
        ids.splice(from, 1)
        ids.splice(to, 0, id)
        setModulesFor(side, ids)
    }

    function removeModule(id) {
        setModulesFor("left",   modulesFor("left").filter(x => x !== id))
        setModulesFor("center", modulesFor("center").filter(x => x !== id))
        setModulesFor("right",  modulesFor("right").filter(x => x !== id))
    }

    function resetModuleLayout() {
        leftModules   = "launcher,workspaces"
        centerModules = "clock,date"
        rightModules  = "cpu,ram,battery,volume,notifications,media,settings"
        for (const side of ["left", "center", "right"])
            modulesFor(side).forEach(id => setModuleVisible(id, true))
    }

    // Presets completos: además del layout, ajustan la forma de la barra.
    // Son un punto de partida; después todo sigue siendo editable.
    function applyPreset(name) {
        switch (name) {
        case "grouped":
            barStyle = "capsule"
            islandEnabled = true
            leftModules = ""
            centerModules = "launcher,workspaces,clock,date,cpu,ram,battery,volume,notifications,media,settings"
            rightModules = ""
            break
        case "spread":
            barStyle = "integrated"
            islandEnabled = true
            leftModules = "launcher,workspaces"
            centerModules = "clock"
            rightModules = "cpu,ram,battery,volume,notifications,media,settings"
            break
        case "minimal":
            barStyle = "floating"
            islandEnabled = true
            leftModules = "workspaces"
            centerModules = "clock"
            rightModules = "volume,settings"
            break
        case "bezel":
            barStyle = "integrated"
            islandEnabled = true
            leftModules = "launcher,workspaces"
            centerModules = "clock,date"
            rightModules = "cpu,ram,battery,volume,notifications,media,settings"
            break
        default: // island
            barStyle = "floating"
            islandEnabled = true
            leftModules = "launcher,workspaces"
            centerModules = "clock,date"
            rightModules = "cpu,ram,battery,volume,notifications,media,settings"
        }
    }

    function moduleVisible(id) {
        switch (id) {
        case "launcher":   return showLauncherButton
        case "workspaces": return showWorkspaces
        case "clock":      return showClock
        case "date":       return showDate
        case "time":       return showTimeRight
        case "cpu":        return showCpu
        case "ram":        return showRam
        case "battery":    return showBattery
        case "volume":     return showVolume
        case "media":      return showMedia
        case "notifications": return showNotifications
        default:           return hiddenModules.split(",").indexOf(id) === -1
        }
    }

    function setModuleVisible(id, value) {
        switch (id) {
        case "launcher":   showLauncherButton = value; break
        case "workspaces": showWorkspaces = value; break
        case "clock":      showClock = value; break
        case "date":       showDate = value; break
        case "time":       showTimeRight = value; break
        case "cpu":        showCpu = value; break
        case "ram":        showRam = value; break
        case "battery":    showBattery = value; break
        case "volume":     showVolume = value; break
        case "media":      showMedia = value; break
        case "notifications": showNotifications = value; break
        default: {
            const hidden = hiddenModules.split(",").filter(x => x !== "" && x !== id)
            hiddenModules = (value ? hidden : hidden.concat(id)).join(",")
        }
        }
    }

    // ── Persistencia ─────────────────────────────────────────────
    Process {
        id: mkdirProc
        command: ["mkdir", "-p", root.configDir]
        onExited: {
            if (root._pendingWrite) {
                root._pendingWrite = false
                file.writeAdapter()
            }
        }
    }
    property bool _pendingWrite: false

    FileView {
        id: file
        path: root.configPath
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: {
            reload()
            migrationTimer.restart()
        }
        onAdapterUpdated: saveTimer.restart()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound) {
                root._pendingWrite = true
                mkdirProc.running = true
            }
        }

        JsonAdapter {
            id: adapter

            property int schemaVersion: 0
            // Es lo primero que se lee: se espera a que lleguen los demás.
            onSchemaVersionChanged: Qt.callLater(() => root.ready = true)
            property string theme: "tokyonight"
            property string accent: ""
            property string fontFamily: "JetBrainsMono Nerd Font"
            property string fontUi: "Adwaita Sans"
            property real fontScale: 1.0
            property string locale: "es_MX"
            property string githubUser: ""
            property string wallpaperDirs: "~/Pictures/Wallpapers\n~/Imágenes/Wallpapers"
            property real launcherOpacity: 1.0
            property string terminalApp: "ghostty"
            property string terminalFont: "JetBrainsMono Nerd Font"
            property int terminalFontSize: 12
            property real terminalOpacity: 0.95
            property int terminalPadding: 12
            property bool clock24h: true
            property int pomodoroFocus: 25
            property int pomodoroShort: 5
            property int pomodoroLong: 15
            property int pomodoroInterval: 4
            property bool pomodoroAutoStart: true
            property bool pomodoroNotify: true
            property bool animationsEnabled: true
            property real menuOpacity: 0.9
            property real panelOpacity: 1.0

            property string barStyle: "integrated"
            property string barPosition: "top"
            property int barHeight: 36
            property real barOpacity: 1.0
            property real chipOpacity: 1.0
            // Colores propios de la barra; vacío, los del tema.
            property string barColor: ""
            property string chipColor: ""
            property string barInk: ""
            property string barAccent: ""
            property string barDots: ""
            property string barWave: ""
            property int barMargin: 6
            property int barMarginX: -1
            property int barMarginY: -1
            property int barPadding: 12
            property int barBorderWidth: 1
            property int barRadius: 8
            property int radius: 8
            property bool showSeparators: true
            property int workspaceCount: 5
            property bool islandEnabled: true
            property bool barAutohide: false
            property bool barReserveSpace: true
            property string barSides: "full"
            property bool screenCorners: false
            property int screenCornerRadius: 18
            property bool barShadow: true
            property string workspaceStyle: "numbers"
            property string chipStyle: "icon"
            property string chipFigure: "always"
            property bool islandShowMedia: true
            property bool islandShowNotifications: true
            property bool barPopovers: true
            property string volumeMode: "full"
            property string soundVisual: "slider"
            property string mediaVisual: "wave"
            property bool islandShowGithub: true
            property bool islandShowClipboard: true
            property string cpuVisual: "default"
            property string ramVisual: "default"
            property string gpuVisual: "default"

            property string leftModules: "launcher,workspaces"
            property string centerModules: "clock,date"
            property string rightModules: "cpu,ram,battery,volume,notifications,media,settings"
            property string hiddenModules: ""

            property bool wallpaperSync: false

            property bool desktopWidgetsEnabled: false
            property bool desktopClockEnabled: true
            property bool desktopSystemEnabled: true
            property real desktopClockX: 0.07
            property real desktopClockY: 0.16
            property real desktopSystemX: 0.07
            property real desktopSystemY: 0.42
            property real desktopWidgetsScale: 1.0

            property bool showLauncherButton: true
            property bool showWorkspaces: true
            property bool showClock: true
            property bool showDate: true
            property bool showCpu: true
            property bool showRam: true
            property bool showBattery: true
            property bool showVolume: true
            property bool showTimeRight: false
            property bool showMedia: true
            property bool showNotifications: true

            property int launcherWidth: 640
            property int launcherHeight: 460
            property bool launcherDescriptions: true
            property bool launcherFuzzy: true
            property bool overviewThumbnails: true

            property bool dockEnabled: true
            property string dockPosition: "bottom"
            property bool dockAutohide: false
            property int dockSize: 48
            property int dockGrowth: 45
            property int dockGap: 8
            property int dockPadding: 8
            property int dockMargin: 6
            property int dockRadius: 16
            property real dockOpacity: 0.9
            property bool dockBorder: true
            property bool dockRunning: true
            property string dockLauncher: "end"
            property bool dockSeparators: true
            property string dockIndicator: "dots"
            property bool dockLabels: true
            property string dockPinned: "firefox,thunar,com.mitchellh.ghostty"
            // Orden de los iconos de la bandeja, uno por línea.
            property string trayOrder: ""

            property bool weatherEnabled: false
            property string weatherCity: ""
            property real weatherLatitude: 0
            property real weatherLongitude: 0
            property bool weatherFahrenheit: false

            property int screenOffMinutes: 0
            property bool notificationSound: true
            property bool recordAudio: true
            property bool recordMicrophone: false
            property bool nightLight: false
            property int nightLightTemperature: 4000
            property bool nightLightSchedule: false
            property int nightLightStart: 1140
            property int nightLightEnd: 420
            property real nightLightUntil: 0
        }
    }

    Timer {
        id: saveTimer
        interval: 120
        onTriggered: file.writeAdapter()
    }

    Timer {
        id: migrationTimer
        interval: 300
        repeat: false
        onTriggered: root.migrate()
    }

    Component.onCompleted: {
        mkdirProc.running = true
        migrationTimer.start()
    }
}
