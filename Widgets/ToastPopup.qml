import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import "../Config"
import "../Services" as Svc

// Avisos de acciones apilados en la esquina inferior derecha.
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
    visible: Svc.Toast.items.length > 0
    implicitWidth: 332
    implicitHeight: stack.implicitHeight + 20
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.namespace: "dopamine-toast"

    anchors {
        bottom: true
        right: true
    }
    margins {
        bottom: Settings.barPosition === "bottom" ? root.barTotal + 12 : 14
        right: 14
    }

    mask: Region {
        Region {
            x: 0
            y: 0
            width: root.width
            height: stack.height + 20
        }
    }

    RectangularShadow {
        anchors.fill: panel
        radius: panel.radius
        blur: 24
        color: Qt.rgba(0, 0, 0, 0.45)
        offset.y: 7
        z: -1
    }

    Rectangle {
        id: panel
        anchors.fill: parent
        anchors.margins: 5
        radius: Math.max(12, Colors.radius + 2)
        color: Colors.menuSurface
        border.width: 1
        border.color: Qt.rgba(Colors.border.r, Colors.border.g, Colors.border.b, 0.55)

        Column {
            id: stack
            width: parent.width - 16
            x: 8
            y: 8
            spacing: 6

            Repeater {
                model: Svc.Toast.items

                delegate: Rectangle {
                    id: toastCard
                    required property var modelData

                    readonly property color tone: Svc.Toast.toneColor(modelData.tone)

                    width: stack.width
                    height: Math.max(38, toastText.implicitHeight + 16)
                    radius: Math.max(9, Colors.radiusSm)
                    color: Qt.rgba(Colors.overlay.r, Colors.overlay.g, Colors.overlay.b, 0.94)
                    border.width: 1
                    border.color: Qt.rgba(tone.r, tone.g, tone.b, 0.32)

                    Row {
                        anchors.fill: parent
                        anchors.leftMargin: 11
                        anchors.rightMargin: 8
                        spacing: 9

                        Rectangle {
                            width: 22
                            height: 22
                            radius: 7
                            anchors.verticalCenter: parent.verticalCenter
                            color: Qt.rgba(toastCard.tone.r, toastCard.tone.g, toastCard.tone.b, 0.16)

                            Text {
                                anchors.centerIn: parent
                                text: toastCard.modelData.icon || "󰋽"
                                color: toastCard.tone
                                font.family: Colors.iconFont
                                font.pixelSize: 13
                            }
                        }

                        Text {
                            id: toastText
                            width: parent.width - 22 - 9 - 16
                            anchors.verticalCenter: parent.verticalCenter
                            text: toastCard.modelData.text
                            color: Colors.text
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeXs
                            wrapMode: Text.Wrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "󰅖"
                            color: closeToast.containsMouse ? Colors.text : Colors.textSubtle
                            font.family: Colors.iconFont
                            font.pixelSize: 10

                            MouseArea {
                                id: closeToast
                                anchors.fill: parent
                                anchors.margins: -5
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Svc.Toast.dismiss(toastCard.modelData.id)
                            }
                        }
                    }
                }
            }
        }
    }
}
