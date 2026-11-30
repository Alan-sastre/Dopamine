import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import "../Config"
import "../Services" as Svc

// Avisos temporales de notificaciones en la esquina superior derecha.
// La lista completa vive en la isla y en el popover de la barra.
PanelWindow {
    id: root

    readonly property var focusedScreen: {
        const fm = Hyprland.focusedMonitor
        if (fm)
            for (const s of Quickshell.screens)
                if (Hyprland.monitorFor(s) === fm) return s
        return Quickshell.screens.length > 0 ? Quickshell.screens[0] : null
    }

    readonly property int barTotal: Colors.barHeight
        + (Settings.barStyle !== "integrated" ? Settings.effectiveBarMarginY * 2 : 0)

    screen: root.focusedScreen
    visible: Svc.Notifications.popupEntries.length > 0
    implicitWidth: 348
    implicitHeight: stack.implicitHeight + 24
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.namespace: "dopamine-notification-popup"

    anchors {
        top: true
        right: true
    }
    margins {
        top: root.barTotal + 10
        right: 12
    }

    RectangularShadow {
        anchors.fill: panel
        radius: panel.radius
        blur: 30
        color: Qt.rgba(0, 0, 0, 0.5)
        offset.y: 8
        z: -1
    }

    Rectangle {
        id: panel
        anchors.fill: parent
        anchors.margins: 6
        radius: Math.max(14, Colors.radiusLg)
        color: Colors.menuSurface
        border.width: 1
        border.color: Qt.rgba(Colors.border.r, Colors.border.g, Colors.border.b, 0.55)
        clip: true

        Column {
            id: stack
            width: parent.width - 24
            x: 12
            y: 12
            spacing: 8

            Repeater {
                model: Svc.Notifications.popupEntries

                delegate: NotificationCard {
                    required property var modelData

                    notification: modelData.notification
                    compact: false
                    interactive: true
                    onDismissRequested: Svc.Notifications.removePopup(modelData.notification.id)
                    onActivated: Svc.Notifications.removePopup(modelData.notification.id)
                }
            }
        }
    }
}
