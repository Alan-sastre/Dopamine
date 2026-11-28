import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import "../Config"
import "../Services" as Svc

// Panel que se abre desde la isla central de la barra. Es el equivalente
// ligero al "dynamic island" de Impasto: información y acciones rápidas
// sin salir del escritorio.
PanelWindow {
    id: root

    readonly property var focusedScreen: {
        const fm = Hyprland.focusedMonitor
        if (fm)
            for (const s of Quickshell.screens)
                if (Hyprland.monitorFor(s) === fm) return s
        return Quickshell.screens.length > 0 ? Quickshell.screens[0] : null
    }

    readonly property bool atTop: Settings.barPosition !== "bottom"
    readonly property int barTotal: Colors.barHeight
        + (Settings.barStyle !== "integrated" ? Settings.effectiveBarMarginY * 2 : 0)

    screen: root.focusedScreen
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    visible: Svc.UI.islandOpen
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer:         WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace:     "dopamine-island"

    onVisibleChanged: {
        if (root.visible) focusScope.forceActiveFocus()
    }

    Item {
        id: focusScope
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Svc.UI.closeIsland()
    }

    // Click fuera para cerrar.
    MouseArea {
        anchors.fill: parent
        onClicked: Svc.UI.closeIsland()
    }

    // ── Panel ────────────────────────────────────────────────────
    Rectangle {
        id: panel
        width: 380
        height: 272
        radius: Colors.radiusLg
        color: Colors.bgFloat
        border.width: 1
        border.color: Colors.border

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: root.atTop ? parent.top : undefined
        anchors.bottom: root.atTop ? undefined : parent.bottom
        anchors.topMargin: root.atTop ? root.barTotal + 10 : 0
        anchors.bottomMargin: root.atTop ? 0 : root.barTotal + 10

        MouseArea { anchors.fill: parent }

        Column {
            anchors.fill: parent
            anchors.margins: 18
            spacing: 12

            Item {
                width: parent.width
                height: 20

                Text {
                    text: "AHORA"
                    color: Colors.accent
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    font.weight: Font.Bold
                    font.letterSpacing: 1.2
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    width: 210
                    text: Svc.Clock.dateFull
                    color: Colors.textMuted
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    elide: Text.ElideRight
                    horizontalAlignment: Text.AlignRight
                    anchors.right: closeButton.left
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    id: closeButton
                    text: "󰅖"
                    color: closePointer.containsMouse ? Colors.red : Colors.textMuted
                    font.family: Colors.iconFont
                    font.pixelSize: 14
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter

                    MouseArea {
                        id: closePointer
                        anchors.fill: parent
                        anchors.margins: -6
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Svc.UI.closeIsland()
                    }
                }
            }

            Row {
                width: parent.width
                spacing: 12

                Text {
                    text: Svc.Clock.timeShort
                    color: Colors.text
                    font.family: Colors.fontFamily
                    font.pixelSize: 34
                    font.bold: true
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2

                    Text {
                        text: Svc.Clock.dateShort
                        color: Colors.text
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeSm
                    }

                    Text {
                        text: Settings.wallpaperSync && Wallpaper.ready
                            ? "Paleta del wallpaper activa"
                            : "Tema " + Themes.name(Settings.theme)
                        color: Colors.textMuted
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                    }
                }
            }

            Rectangle { width: parent.width; height: 1; color: Colors.border; opacity: 0.55 }

            Row {
                width: parent.width
                spacing: 8

                Stat {
                    width: (parent.width - 16) / 3
                    icon: "󰻠"
                    label: "CPU"
                    value: Math.round(Svc.SystemInfo.cpuUsage) + "%"
                }

                Stat {
                    width: (parent.width - 16) / 3
                    icon: "󰍛"
                    label: "RAM"
                    value: Math.round(Svc.SystemInfo.memUsage) + "%"
                }

                Stat {
                    width: (parent.width - 16) / 3
                    icon: Svc.SystemInfo.hasBattery ? Svc.SystemInfo.batteryIcon : "󰚥"
                    label: Svc.SystemInfo.hasBattery ? "Batería" : "Energía"
                    value: Svc.SystemInfo.hasBattery
                        ? Math.round(Svc.SystemInfo.batteryPercent) + "%"
                        : "AC"
                }
            }

            Row {
                width: parent.width
                spacing: 8

                Rectangle {
                    width: 30
                    height: 30
                    radius: Colors.radiusSm
                    color: mutePointer.containsMouse ? Colors.surface : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: Svc.Audio.icon
                        color: Svc.Audio.muted ? Colors.textMuted : Colors.text
                        font.family: Colors.iconFont
                        font.pixelSize: 15
                    }

                    MouseArea {
                        id: mutePointer
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Svc.Audio.toggleMute()
                    }
                }

                Item {
                    width: parent.width - 108
                    height: 30

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        height: 5
                        radius: 2.5
                        color: Colors.surface
                    }

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width * (Svc.Audio.volume / 100)
                        height: 5
                        radius: 2.5
                        color: Svc.Audio.muted ? Colors.textSubtle : Colors.accent
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        function setFromX(x) {
                            Svc.Audio.setVolume(Math.round(
                                Math.max(0, Math.min(1, x / width)) * 100))
                        }
                        onPressed: mouse => setFromX(mouse.x)
                        onPositionChanged: mouse => { if (pressed) setFromX(mouse.x) }
                    }
                }

                Text {
                    width: 44
                    height: 30
                    text: Svc.Audio.ready
                        ? (Svc.Audio.muted ? "Mute" : Svc.Audio.volume + "%")
                        : "—"
                    color: Colors.text
                    font.family: Colors.fontFamily
                    font.pixelSize: Colors.fontSizeSm
                    horizontalAlignment: Text.AlignRight
                    verticalAlignment: Text.AlignVCenter
                }
            }

            Row {
                width: parent.width
                spacing: 8

                QuickAction {
                    width: (parent.width - 8) / 2
                    icon: "󰀻"
                    label: "Abrir launcher"
                    onClicked: { Svc.UI.closeIsland(); Svc.UI.showLauncher() }
                }

                QuickAction {
                    width: (parent.width - 8) / 2
                    icon: "󰒓"
                    label: "Personalizar"
                    onClicked: { Svc.UI.closeIsland(); Svc.UI.showSettings() }
                }
            }
        }
    }

    component Stat: Rectangle {
        id: stat
        property string icon
        property string label
        property string value
        height: 46
        radius: Colors.radiusSm
        color: Colors.surface

        Row {
            anchors.centerIn: parent
            spacing: 7

            Text {
                text: stat.icon
                color: Colors.textMuted
                font.family: Colors.iconFont
                font.pixelSize: 15
                anchors.verticalCenter: parent.verticalCenter
            }

            Column {
                spacing: 1
                anchors.verticalCenter: parent.verticalCenter

                Text {
                    text: stat.label
                    color: Colors.textMuted
                    font.family: Colors.fontUi
                    font.pixelSize: 9
                }

                Text {
                    text: stat.value
                    color: Colors.text
                    font.family: Colors.fontFamily
                    font.pixelSize: Colors.fontSizeSm
                    font.bold: true
                }
            }
        }
    }

    component QuickAction: Rectangle {
        id: action
        property string icon
        property string label
        signal clicked()
        height: 32
        radius: Colors.radiusSm
        color: actionPointer.containsMouse ? Colors.surface : "transparent"
        border.width: 1
        border.color: Colors.border

        Row {
            anchors.centerIn: parent
            spacing: 7

            Text {
                text: action.icon
                color: Colors.accent
                font.family: Colors.iconFont
                font.pixelSize: 14
            }

            Text {
                text: action.label
                color: Colors.text
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
            }
        }

        MouseArea {
            id: actionPointer
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: action.clicked()
        }
    }
}
