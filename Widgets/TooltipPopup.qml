import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import "../Config"
import "../Services" as Svc

// Tooltip ligero para los módulos de la barra. No acepta foco ni clics.
PanelWindow {
    id: root

    readonly property var focusedScreen: {
        const fm = Hyprland.focusedMonitor
        if (fm)
            for (const s of Quickshell.screens)
                if (Hyprland.monitorFor(s) === fm) return s
        return Quickshell.screens.length > 0 ? Quickshell.screens[0] : null
    }

    readonly property real tipWidth: Math.min(280,
        Math.max(86, tipText.implicitWidth + 24))
    readonly property real screenWidth: screen ? screen.width : (Svc.Tooltip.targetScreen
        ? Svc.Tooltip.targetScreen.width : 0)
    readonly property real desiredLeft: Math.max(8,
        Math.min(Math.max(8, screenWidth - root.tipWidth - 8),
            Svc.Tooltip.anchorX - root.tipWidth / 2))

    screen: Svc.Tooltip.targetScreen || root.focusedScreen
    visible: Svc.Tooltip.visible
        && !Svc.UI.launcherOpen && !Svc.UI.settingsOpen
        && !Svc.UI.islandOpen && !Svc.Popover.open
    implicitWidth: root.tipWidth
    implicitHeight: 32
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.namespace: "dopamine-tooltip"

    anchors {
        top: Svc.Tooltip.atTop
        bottom: !Svc.Tooltip.atTop
        left: true
    }
    margins {
        top: Svc.Tooltip.barExtent + 8
        bottom: Svc.Tooltip.barExtent + 8
        left: root.desiredLeft
    }

    RectangularShadow {
        anchors.fill: panel
        radius: panel.radius
        blur: 20
        color: Qt.rgba(0, 0, 0, 0.45)
        offset.y: 5
        z: -1
    }

    Rectangle {
        id: panel
        anchors.fill: parent
        radius: Math.max(8, Colors.radiusSm)
        color: Colors.menuSurface
        border.width: 1
        border.color: Qt.rgba(Colors.border.r, Colors.border.g, Colors.border.b, 0.65)

        Text {
            id: tipText
            anchors.centerIn: parent
            text: Svc.Tooltip.text
            color: Colors.text
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeXs
            font.weight: Font.Medium
            elide: Text.ElideRight
            maximumLineCount: 1
            width: Math.min(implicitWidth, 256)
        }
    }
}
