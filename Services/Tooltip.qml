pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Estado compartido del tooltip de la barra. El widget vive en su propia
// ventana overlay para poder salir de los límites de la barra.
Scope {
    id: root

    property bool visible: false
    property string text: ""
    property var targetScreen: null
    property real anchorX: 0
    property real barExtent: 0
    property bool atTop: true
    property var owner: null

    Connections {
        target: UI
        function onLauncherOpenChanged() { if (UI.launcherOpen) root.hide() }
        function onSettingsOpenChanged() { if (UI.settingsOpen) root.hide() }
        function onIslandOpenChanged() { if (UI.islandOpen) root.hide() }
    }

    Connections {
        target: Popover
        function onOpenChanged() { if (Popover.open) root.hide() }
    }

    Timer {
        id: safetyTimer
        interval: 9000
        onTriggered: root.hide()
    }

    function show(tipText, screen, x, extent, top, ownerToken) {
        if (!tipText || String(tipText).length === 0)
            return
        root.text = String(tipText)
        root.targetScreen = screen
        root.anchorX = Number(x) || 0
        root.barExtent = Number(extent) || 0
        root.atTop = top !== false
        root.owner = ownerToken !== undefined ? ownerToken : null
        root.visible = true
        safetyTimer.restart()
    }

    function hideIfOwner(ownerToken) {
        if (root.owner === ownerToken)
            root.hide()
    }

    function hide() {
        if (!root.visible)
            return
        safetyTimer.stop()
        root.owner = null
        root.visible = false
    }

    IpcHandler {
        target: "tooltip"

        // La CLI de qs confunde una función llamada «show» con `qs ipc show`.
        function preview(text: string): void {
            root.show(text, Quickshell.screens.length > 0 ? Quickshell.screens[0] : null,
                400, 28, true)
        }
        function hide(): void { root.hide() }
    }
}
