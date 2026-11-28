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
    property bool settingsOpen: false
    property bool islandOpen: false
    property string settingsPage: "appearance"

    // ── Launcher ─────────────────────────────────────────────────
    function toggleLauncher(): void {
        if (root.launcherOpen) {
            root.launcherOpen = false
        } else {
            root.launcherOpen = true
            root.settingsOpen = false
            root.islandOpen = false
        }
    }

    function showLauncher(): void {
        root.launcherOpen = true
        root.settingsOpen = false
        root.islandOpen = false
    }

    function closeLauncher(): void {
        root.launcherOpen = false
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
    }

    function closeSettings(): void {
        root.settingsOpen = false
    }

    // ── Isla central ─────────────────────────────────────────────
    function toggleIsland(): void {
        if (root.islandOpen) {
            root.islandOpen = false
        } else {
            root.islandOpen = true
            root.launcherOpen = false
            root.settingsOpen = false
        }
    }

    function showIsland(): void {
        root.islandOpen = true
        root.launcherOpen = false
        root.settingsOpen = false
    }

    function closeIsland(): void {
        root.islandOpen = false
    }

    function closeAll(): void {
        root.launcherOpen = false
        root.settingsOpen = false
        root.islandOpen = false
    }

    // ── IPC ──────────────────────────────────────────────────────
    property var islandIpc: IpcHandler {
        target: "island"

        function toggle(): void { root.toggleIsland() }
        function open(): void { root.showIsland() }
        function close(): void { root.closeIsland() }
    }

    property var launcherIpc: IpcHandler {
        target: "launcher"

        function toggle(): void { root.toggleLauncher() }
        function open(): void { root.showLauncher() }
        function close(): void { root.closeLauncher() }
    }

    property var settingsIpc: IpcHandler {
        target: "settings"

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
