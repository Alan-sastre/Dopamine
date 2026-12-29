import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import "../Config"
import "../Services" as Svc

// Aviso breve de volumen o brillo. Vive en una capa sin foco para no
// interrumpir la ventana activa y solo captura la zona de la tarjeta.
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

    readonly property bool isBrightness: Svc.Osd.kind === "brightness"
    readonly property color tone: Svc.Osd.muted ? Colors.yellow : Colors.accent

    screen: root.focusedScreen
    visible: Svc.Osd.visible
    implicitHeight: 96
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.namespace: "dopamine-osd"

    anchors {
        top: true
        left: true
        right: true
    }
    margins {
        top: root.barTotal + 12
    }

    mask: Region {
        Region {
            x: Math.round((root.width - panel.width) / 2)
            y: 6
            width: panel.width
            height: panel.height
        }
    }

    onVisibleChanged: {
        if (root.visible) {
            if (Colors.animations) {
                panel.opacity = 0
                panel.y = 2
                openAnim.restart()
            } else {
                panel.opacity = 1
                panel.y = 6
            }
        }
    }

    RectangularShadow {
        anchors.fill: panel
        radius: panel.radius
        blur: 28
        color: Qt.rgba(0, 0, 0, 0.45)
        offset.x: 0
        offset.y: 8
        z: -1
    }

    Rectangle {
        id: panel
        width: Math.min(320, root.width - 24)
        height: 76
        anchors.horizontalCenter: parent.horizontalCenter
        y: 6
        radius: Math.max(16, Colors.radiusLg)
        color: Colors.menuSurface
        border.width: 1
        border.color: Qt.rgba(Colors.border.r, Colors.border.g, Colors.border.b, 0.6)
        opacity: 0

        ParallelAnimation {
            id: openAnim
            NumberAnimation {
                target: panel
                property: "opacity"
                from: 0
                to: 1
                duration: Colors.animations ? 130 : 0
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                target: panel
                property: "y"
                from: 2
                to: 6
                duration: Colors.animations ? 180 : 0
                easing.type: Easing.OutCubic
            }
        }

        Row {
            anchors.fill: parent
            anchors.leftMargin: 14
            anchors.rightMargin: 16
            anchors.topMargin: 12
            anchors.bottomMargin: 12
            spacing: 12

            Rectangle {
                width: 40
                height: 40
                radius: 12
                anchors.verticalCenter: parent.verticalCenter
                color: Qt.rgba(root.tone.r, root.tone.g, root.tone.b, 0.16)

                Text {
                    anchors.centerIn: parent
                    text: Svc.Osd.icon
                    color: root.tone
                    font.family: Colors.iconFont
                    font.pixelSize: 21
                }
            }

            Column {
                width: parent.width - 52
                anchors.verticalCenter: parent.verticalCenter
                spacing: 5

                Item {
                    width: parent.width
                    height: 22

                    Text {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        text: Svc.Osd.label
                        color: Colors.textMuted
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeSm
                        font.weight: Font.Medium
                    }

                    Text {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.isBrightness
                            ? Math.round(Svc.Osd.value * 100) + "%"
                            : Svc.Osd.muted
                                ? "Silenciado"
                                : Math.round(Svc.Osd.value * 100) + "%"
                        color: Svc.Osd.muted ? Colors.yellow : Colors.text
                        font.family: Colors.fontFamily
                        font.pixelSize: Colors.fontSizeMd
                        font.bold: true
                        font.features: { "tnum": 1 }
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 6
                    radius: 3
                    color: Colors.overlay

                    Rectangle {
                        width: parent.width * Math.max(0, Math.min(1, Svc.Osd.value))
                        height: parent.height
                        radius: 3
                        color: root.tone

                        Behavior on width {
                            NumberAnimation {
                                duration: Colors.animations ? 140 : 0
                                easing.type: Easing.OutCubic
                            }
                        }
                    }
                }
            }
        }
    }
}
