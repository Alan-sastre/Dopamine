import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "../Config"
import "../Services" as Svc
import "controls"
import "panels"

// Panel flotante anclado a un módulo de la barra. Se usa para los widgets
// que no necesitan la isla completa: reproductor, volumen, notificaciones
// y batería. La ventana mide solo lo que ocupa el panel, así que no roba
// clics al resto del escritorio.
PanelWindow {
    id: root

    readonly property var pop: Svc.Popover
    readonly property bool shown: pop.open && pop.screen !== null
    readonly property int contentWidth: pop.popupWidth

    screen: pop.screen
    visible: shown
    implicitWidth: contentWidth + 16
    implicitHeight: body.implicitHeight + 48

    anchors {
        top: shown && pop.atTop
        bottom: shown && !pop.atTop
        left: true
    }
    margins {
        top: pop.atTop ? pop.barExtent + pop.gap : 0
        bottom: pop.atTop ? 0 : pop.barExtent + pop.gap
        left: Math.max(4, pop.leftX - 8)
    }

    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    WlrLayershell.namespace: "dopamine-popover"

    property bool grabArmed: false
    Timer {
        id: armGrab
        interval: 280
        onTriggered: root.grabArmed = true
    }

    HyprlandFocusGrab {
        windows: [root]
        active: root.shown && root.grabArmed
        onCleared: Svc.Popover.close()
    }

    Item {
        id: focusScope
        anchors.fill: parent
        focus: true

        Keys.onEscapePressed: Svc.Popover.close()
    }

    onVisibleChanged: {
        root.grabArmed = false
        if (root.visible) {
            opened = false
            focusScope.forceActiveFocus()
            openDelay.restart()
            armGrab.restart()
        }
    }

    property bool opened: false

    Timer {
        id: openDelay
        interval: 16
        onTriggered: root.opened = true
    }

    RectangularShadow {
        anchors.fill: panel
        radius: panel.radius
        blur: 30
        color: Colors.shadow
        offset.x: 0
        offset.y: 8
        z: -1
    }

    Rectangle {
        id: panel
        anchors.fill: parent
        anchors.margins: 8
        radius: Colors.shapeSheet
        color: Colors.sheet
        clip: true

        Keys.onEscapePressed: Svc.Popover.close()

        opacity: root.opened ? 1 : 0
        scale: root.opened ? 1 : 0.94
        transformOrigin: root.pop.atTop ? Item.Top : Item.Bottom

        Behavior on opacity { NumberAnimation { duration: Colors.animNormal; easing.type: Easing.OutCubic } }
        Behavior on scale {
            NumberAnimation {
                duration: Colors.animShape
                easing.type: Easing.OutBack
                easing.overshoot: Colors.overshoot
            }
        }

        MouseArea { anchors.fill: parent }

        Column {
            id: body
            width: panel.width - 32
            x: 16
            y: 16
            spacing: 12

            Item {
                width: parent.width
                height: 30

                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 40
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                    text: root.pop.kind === "media" ? "Reproduciendo"
                        : root.pop.kind === "volume" ? "Audio"
                        : root.pop.kind === "notifications" ? "Notificaciones"
                        : root.pop.kind === "clipboard" ? "Portapapeles"
                        : root.pop.kind === "vpn" ? "VPN"
                        : root.pop.kind === "mouse" ? "Ratón"
                        : root.pop.kind === "microphone" ? "Micrófono"
                        : root.pop.kind === "updates" ? "Actualizaciones"
                        : root.pop.kind === "tray" ? Svc.Tray.label(Svc.Tray.selected)
                        : "Batería"
                    color: Colors.textStrong
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeLg
                    font.weight: Font.DemiBold
                }

                ExpressiveButton {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    implicitHeight: 30
                    icon: "󰅖"
                    iconPixelSize: 12
                    accessibleName: "Cerrar"
                    onClicked: Svc.Popover.close()
                }
            }

            Loader {
                width: parent.width
                sourceComponent: root.pop.kind === "media" ? mediaContent
                    : root.pop.kind === "volume" ? volumeContent
                    : root.pop.kind === "notifications" ? notificationsContent
                    : root.pop.kind === "clipboard" ? clipboardContent
                    : root.pop.kind === "vpn" ? vpnContent
                    : root.pop.kind === "mouse" ? mouseContent
                    : root.pop.kind === "microphone" ? microphoneContent
                    : root.pop.kind === "updates" ? updatesContent
                    : root.pop.kind === "tray" ? trayContent
                    : batteryContent
            }
        }
    }

    // ── Contenidos ──────────────────────────────────────────────
    Component { id: mediaContent; MediaPanel { compact: true } }
    Component { id: volumeContent; VolumePanel { compact: true } }
    Component { id: clipboardContent; ClipboardPanel {} }
    Component { id: vpnContent; VpnPanel {} }
    Component { id: batteryContent; BatteryPanel {} }
    Component { id: mouseContent; MousePanel {} }
    Component { id: microphoneContent; MicrophonePanel {} }
    Component { id: updatesContent; UpdatesPanel {} }
    Component { id: trayContent; TrayPanel {} }

    Component {
        id: notificationsContent

        NotificationsPanel {
            onOpenAll: Svc.UI.openIsland("notifications")
        }
    }
}
