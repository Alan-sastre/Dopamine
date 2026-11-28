pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Ajustes persistentes de Dopamine.
// Se guardan en ~/.config/dopamine/settings.json y se aplican en caliente.
Scope {
    id: root

    readonly property string version: "0.4.0"
    readonly property string configDir: (Quickshell.env("XDG_CONFIG_HOME")
        || (Quickshell.env("HOME") + "/.config")) + "/dopamine"
    readonly property string configPath: configDir + "/settings.json"

    // ── Apariencia ───────────────────────────────────────────────
    property alias theme:       adapter.theme
    property alias accent:      adapter.accent
    property alias fontFamily:  adapter.fontFamily
    property alias fontUi:      adapter.fontUi
    property alias fontScale:   adapter.fontScale
    property alias locale:      adapter.locale

    // ── Barra ────────────────────────────────────────────────────
    property alias barStyle:     adapter.barStyle
    property alias barPosition:  adapter.barPosition
    property alias barHeight:    adapter.barHeight
    property alias barOpacity:   adapter.barOpacity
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

    // Márgenes efectivos: los valores nuevos empiezan en -1 para heredar
    // el margen antiguo y no romper configuraciones existentes.
    readonly property int effectiveBarMarginX: barMarginX >= 0 ? barMarginX : barMargin
    readonly property int effectiveBarMarginY: barMarginY >= 0 ? barMarginY : barMargin

    // ── Layout de módulos ───────────────────────────────────────
    property alias leftModules:   adapter.leftModules
    property alias centerModules: adapter.centerModules
    property alias rightModules:  adapter.rightModules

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

    // ── Launcher ─────────────────────────────────────────────────
    property alias launcherWidth:        adapter.launcherWidth
    property alias launcherHeight:       adapter.launcherHeight
    property alias launcherDescriptions: adapter.launcherDescriptions
    property alias launcherFuzzy:        adapter.launcherFuzzy

    // ── Valores por defecto ──────────────────────────────────────
    function reset(): void {
        theme = "tokyonight"
        accent = ""
        fontFamily = "JetBrainsMono Nerd Font"
        fontUi = "Adwaita Sans"
        fontScale = 1.0
        locale = "es_MX"

        barStyle = "integrated"
        barPosition = "top"
        barHeight = 36
        barOpacity = 1.0
        barMargin = 6
        barMarginX = -1
        barMarginY = -1
        barPadding = 12
        barBorderWidth = 1
        barRadius = 8
        radius = 8
        showSeparators = true
        workspaceCount = 5
        islandEnabled = true

        leftModules = "launcher,workspaces"
        centerModules = "clock,date"
        rightModules = "cpu,ram,battery,volume,settings"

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

        launcherWidth = 640
        launcherHeight = 460
        launcherDescriptions = true
        launcherFuzzy = true

        adapter.schemaVersion = 2
    }

    // Las configuraciones creadas antes de v0.4.0 no tienen las claves
    // nuevas. JsonAdapter las inicializa a 0, así que aplicamos los valores
    // por defecto una sola vez y marcamos el esquema como migrado.
    function migrate() {
        if (adapter.schemaVersion >= 2 || _migrating) return
        _migrating = true
        if (adapter.schemaVersion < 1) {
            barMarginX = -1
            barMarginY = -1
        }
        // Solo rellenamos geometría que nunca se ha tocado; así respetamos
        // a quien ya haya elegido 0 px conscientemente.
        if (barPadding === 0 && barBorderWidth === 0 && barRadius === 0) {
            barPadding = 12
            barBorderWidth = 1
            barRadius = 8
        }
        adapter.schemaVersion = 2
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
        rightModules  = "cpu,ram,battery,volume,settings"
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
        default:           return true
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
            property string theme: "tokyonight"
            property string accent: ""
            property string fontFamily: "JetBrainsMono Nerd Font"
            property string fontUi: "Adwaita Sans"
            property real fontScale: 1.0
            property string locale: "es_MX"

            property string barStyle: "integrated"
            property string barPosition: "top"
            property int barHeight: 36
            property real barOpacity: 1.0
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

            property string leftModules: "launcher,workspaces"
            property string centerModules: "clock,date"
            property string rightModules: "cpu,ram,battery,volume,settings"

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

            property int launcherWidth: 640
            property int launcherHeight: 460
            property bool launcherDescriptions: true
            property bool launcherFuzzy: true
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
