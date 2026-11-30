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

                delegate: Rectangle {
                    required property var modelData
                    readonly property var entry: modelData

                    width: stack.width
                    height: itemColumn.implicitHeight + 20
                    radius: Colors.radiusSm
                    color: Colors.overlay

                    Column {
                        id: itemColumn
                        width: parent.width - 24
                        x: 12
                        y: 10
                        spacing: 3

                        Row {
                            width: parent.width
                            spacing: 6

                            Text {
                                width: parent.width - 20
                                text: entry.notification.appName || "Notificación"
                                color: Colors.textMuted
                                font.family: Colors.fontUi
                                font.pixelSize: Colors.fontSizeXs
                                elide: Text.ElideRight
                            }

                            Text {
                                text: "󰅖"
                                color: closePointer.containsMouse ? Colors.red : Colors.textSubtle
                                font.family: Colors.iconFont
                                font.pixelSize: 11

                                MouseArea {
                                    id: closePointer
                                    anchors.fill: parent
                                    anchors.margins: -4
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Svc.Notifications.removePopup(entry.notification.id)
                                }
                            }
                        }

                        Text {
                            width: parent.width
                            text: entry.notification.summary || ""
                            color: Colors.text
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeSm
                            font.weight: Font.Medium
                            elide: Text.ElideRight
                        }

                        Text {
                            width: parent.width
                            visible: text.length > 0
                            text: entry.notification.body || ""
                            color: Colors.textMuted
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeXs
                            textFormat: Text.PlainText
                            wrapMode: Text.Wrap
                            maximumLineCount: 3
                            elide: Text.ElideRight
                        }

                        Row {
                            visible: entry.notification.actions
                                && entry.notification.actions.length > 0
                            spacing: 6

                            Repeater {
                                model: entry.notification.actions
                                    ? entry.notification.actions.slice(0, 3) : []

                                delegate: Rectangle {
                                    required property var modelData

                                    height: 22
                                    width: actionLabel.implicitWidth + 18
                                    radius: 6
                                    color: actionPointer.containsMouse ? Colors.surface : "transparent"
                                    border.width: 1
                                    border.color: Colors.border

                                    Text {
                                        id: actionLabel
                                        anchors.centerIn: parent
                                        text: modelData.text
                                        color: Colors.text
                                        font.family: Colors.fontUi
                                        font.pixelSize: Colors.fontSizeXs
                                    }

                                    MouseArea {
                                        id: actionPointer
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: modelData.invoke()
                                    }
                                }
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        z: -1
                        onClicked: Svc.Notifications.removePopup(entry.notification.id)
                    }
                }
            }
        }
    }
}
