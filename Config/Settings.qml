pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Ajustes persistentes de Dopamine.
// Se guardan en ~/.config/dopamine/settings.json y se aplican en caliente.
Scope {
    id: root

    readonly property string version: "0.3.0"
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
    property alias radius:       adapter.radius
    property alias showSeparators: adapter.showSeparators
    property alias workspaceCount: adapter.workspaceCount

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
        radius = 8
        showSeparators = true
        workspaceCount = 5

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
        onFileChanged: reload()
        onAdapterUpdated: saveTimer.restart()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound) {
                root._pendingWrite = true
                mkdirProc.running = true
            }
        }

        JsonAdapter {
            id: adapter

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
            property int radius: 8
            property bool showSeparators: true
            property int workspaceCount: 5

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

    Component.onCompleted: mkdirProc.running = true
}
