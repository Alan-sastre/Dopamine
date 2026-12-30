pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../Config" as Cfg

// Estado de los overlays de la shell.
// El launcher y los ajustes son mutuamente excluyentes.
Scope {
    id: root

    property bool launcherOpen: false
    // El lanzador tiene dos formas: compacto y con la vista de escritorios.
    property bool overviewOpen: false
    // Sección del lanzador compacto: "all", "files", "clipboard" o "emojis".
    property string launcherSection: "all"
    property bool settingsOpen: false
    property bool islandOpen: false
    property string islandPanel: "home"
    // X global del módulo que abrió la isla. -1 = centrada (inicio/reloj).
    property real islandAnchorX: -1
    // Módulo de la barra que abrió la isla, si fue uno.
    property string islandOwner: ""
    // Meses de diferencia entre el calendario visible y el actual.
    property int calendarOffset: 0
    property string settingsPage: "appearance"
    property string launcherPrefill: ""

    // ── Launcher ─────────────────────────────────────────────────
    function toggleLauncher(): void {
        if (root.launcherOpen && !root.overviewOpen) {
            root.launcherOpen = false
        } else {
            root.overviewOpen = false
            root.launcherSection = "all"
            root.launcherOpen = true
            root.settingsOpen = false
            root.islandOpen = false
        }
    }

    function showLauncher(): void {
        root.overviewOpen = false
        root.launcherSection = "all"
        root.launcherOpen = true
        root.settingsOpen = false
        root.islandOpen = false
        Popover.close()
    }

    function closeLauncher(): void {
        root.launcherOpen = false
    }

    function toggleLauncherSection(name): void {
        if (!["all", "files", "clipboard", "emojis"].includes(name))
            return
        if (root.launcherOpen && !root.overviewOpen) {
            if (root.launcherSection === name) root.closeLauncher()
            else root.launcherSection = name
            return
        }
        root.showLauncher()
        root.launcherSection = name
    }

    function toggleOverview(): void {
        if (root.launcherOpen && root.overviewOpen) root.closeLauncher()
        else root.showOverview()
    }

    function showOverview(): void {
        root.showLauncher()
        root.overviewOpen = true
    }

    // ── Ajustes ──────────────────────────────────────────────────
    function toggleSettings(): void {
        if (root.settingsOpen) {
            root.settingsOpen = false
        } else {
            root.settingsOpen = true
            root.launcherOpen = false
            root.islandOpen = false
        }
    }

    function showSettings(): void {
        root.settingsOpen = true
        root.launcherOpen = false
        root.islandOpen = false
        Popover.close()
    }

    function closeSettings(): void {
        root.settingsOpen = false
    }

    // ── Isla central ─────────────────────────────────────────────
    function openIsland(panel, anchorX): void {
        if (panel !== undefined && panel !== "")
            root.islandPanel = panel
        root.islandAnchorX = (anchorX === undefined || anchorX < 0) ? -1 : anchorX
        root.islandOwner = ""
        root.islandOpen = true
        root.launcherOpen = false
        root.settingsOpen = false
        Popover.close()
    }

    function toggleIsland(panel, anchorX): void {
        const target = (panel === undefined || panel === "") ? "home" : panel
        if (root.islandOpen && root.islandPanel === target) {
            root.islandOpen = false
        } else {
            root.openIsland(target, anchorX)
        }
    }

    // La cápsula central de la barra siempre abre el panel de inicio;
    // si la isla ya está abierta (en cualquier panel), la cierra.
    function toggleHome(): void {
        if (root.islandOpen) root.closeIsland()
        else root.openIsland("home")
    }

    function showIsland(panel, anchorX): void {
        root.openIsland(panel === undefined || panel === "" ? "home" : panel, anchorX)
    }

    function closeIsland(): void {
        root.islandOpen = false
    }

    // Escape: de un panel al inicio, y del inicio a cerrar.
    function islandBack(): void {
        if (root.islandPanel !== "home") root.openIsland("home")
        else root.closeIsland()
    }

    function showControlCenter(): void {
        const s = Quickshell.screens.length > 0 ? Quickshell.screens[0] : null
        Popover.show("control", s, s ? s.width / 2 : 960,
            Cfg.Settings.barHeight
                + (Cfg.Settings.barStyle !== "integrated"
                    ? Cfg.Settings.effectiveBarMarginY * 2 : 0),
            Cfg.Settings.barPosition !== "bottom")
        root.launcherOpen = false
        root.settingsOpen = false
        root.islandOpen = false
    }

    function closeAll(): void {
        root.launcherOpen = false
        root.settingsOpen = false
        root.islandOpen = false
        Popover.close()
    }

    // ── IPC ──────────────────────────────────────────────────────
    property var islandIpc: IpcHandler {
        target: "island"

        function toggle(): void { root.toggleIsland() }
        function togglePanel(name: string): void { root.toggleIsland(name) }
        function open(): void { root.showIsland() }
        function openPanel(name: string): void { root.showIsland(name) }
        function openAt(name: string, x: real): void { root.openIsland(name, x) }
        function close(): void { root.closeIsland() }
        function panel(name: string): void { root.openIsland(name) }
    }

    property var calendarIpc: IpcHandler {
        target: "calendar"

        function next(): void { root.calendarOffset++ }
        function previous(): void { root.calendarOffset-- }
        function today(): void { root.calendarOffset = 0 }
    }

    property var launcherIpc: IpcHandler {
        target: "launcher"

        function toggle(): void { root.toggleLauncher() }
        function open(): void { root.showLauncher() }
        function close(): void { root.closeLauncher() }
        function section(name: string): void { root.toggleLauncherSection(name) }

        function search(text: string): void {
            root.launcherPrefill = text
            root.showLauncher()
        }
    }

    property var overviewIpc: IpcHandler {
        target: "overview"

        function toggle(): void { root.toggleOverview() }
        function open(): void { root.showOverview() }
        function close(): void { root.closeLauncher() }
    }

    property var popoverIpc: IpcHandler {
        target: "popover"

        function open(name: string): void {
            const s = Quickshell.screens.length > 0 ? Quickshell.screens[0] : null
            Popover.show(name, s, s ? s.width / 2 : 960,
                Cfg.Settings.barHeight
                    + (Cfg.Settings.barStyle !== "integrated"
                        ? Cfg.Settings.effectiveBarMarginY * 2 : 0),
                Cfg.Settings.barPosition !== "bottom")
        }

        function close(): void { Popover.close() }
    }

    property var settingsIpc: IpcHandler {        target: "settings"

        function toggle(): void { root.toggleSettings() }
        function open(): void { root.showSettings() }
        function close(): void { root.closeSettings() }

        function setTheme(name: string): void {
            Cfg.Settings.theme = name
        }

        function setAccent(hex: string): void {
            Cfg.Settings.accent = hex
        }

        function page(name: string): void {
            root.settingsPage = name
            root.showSettings()
        }

        function setWallpaperSync(enabled: bool): void {
            Cfg.Settings.wallpaperSync = enabled
            if (enabled) Cfg.Wallpaper.refresh()
        }

        function setDesktopWidgets(enabled: bool): void {
            Cfg.Settings.desktopWidgetsEnabled = enabled
        }

        function reset(): void {
            Cfg.Settings.reset()
        }
    }
}
