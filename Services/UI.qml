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
    property string settingsPage: "appearance"

    // ── Launcher ─────────────────────────────────────────────────
    function toggleLauncher(): void {
        if (root.launcherOpen) {
            root.launcherOpen = false
        } else {
            root.launcherOpen = true
            root.settingsOpen = false
        }
    }

    function showLauncher(): void {
        root.launcherOpen = true
        root.settingsOpen = false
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
        }
    }

    function showSettings(): void {
        root.settingsOpen = true
        root.launcherOpen = false
    }

    function closeSettings(): void {
        root.settingsOpen = false
    }

    function closeAll(): void {
        root.launcherOpen = false
        root.settingsOpen = false
    }

    // ── IPC ──────────────────────────────────────────────────────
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

        function reset(): void {
            Cfg.Settings.reset()
        }
    }
}
