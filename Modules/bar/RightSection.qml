import QtQuick
import Quickshell
import "../../Config"
import "../../Services" as Svc

// Sección derecha — indicadores, volumen y acceso a ajustes.
Item {
    id: root

    implicitWidth:  rightRow.implicitWidth + Colors.spacingMd * 2
    implicitHeight: Colors.barHeight

    property var audio: Svc.Audio
    property var clock: Svc.Clock
    property var system: Svc.SystemInfo

    Row {
        id: rightRow
        anchors.centerIn: parent
        spacing: Colors.spacingSm

        // ── CPU ──────────────────────────────────────────────────
        StatChip {
            visible: Settings.showCpu
            icon:  "󰻠"
            value: Math.round(system.cpuUsage) + "%"
        }

        // ── RAM ──────────────────────────────────────────────────
        StatChip {
            visible: Settings.showRam
            icon:  "󰍛"
            value: Math.round(system.memUsage) + "%"
        }

        // ── Batería (solo si existe) ─────────────────────────────
        StatChip {
            visible: Settings.showBattery && system.hasBattery
            icon:    system.batteryIcon
            value:   Math.round(system.batteryPercent) + "%"
        }

        // ── Control de volumen ───────────────────────────────────
        Item {
            id: volumeChip
            visible: Settings.showVolume
            width:  volumeRow.implicitWidth + Colors.spacingMd * 2
            height: Colors.barHeight - 8

            readonly property bool hovered: volumeHover.hovered

            Rectangle {
                anchors.fill: parent
                radius: Colors.radiusSm
                color:  volumeChip.hovered ? Colors.surface : "transparent"

                Behavior on color { ColorAnimation { duration: Colors.animFast } }
            }

            Row {
                id: volumeRow
                anchors.centerIn: parent
                spacing: Colors.spacingXs

                // Icono: click para silenciar
                Item {
                    width:  22
                    height: Colors.barHeight - 8

                    Text {
                        anchors.centerIn: parent
                        text:           root.audio.icon
                        font.family:    Colors.iconFont
                        font.pixelSize: Colors.iconSize
                        color:          root.audio.muted ? Colors.textMuted : Colors.text
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.audio.toggleMute()
                    }
                }

                // Porcentaje con ancho fijo para evitar saltos
                Text {
                    width:  36
                    height: Colors.barHeight - 8
                    text:   root.audio.ready
                        ? (root.audio.muted ? "Mute" : root.audio.volume + "%")
                        : "—"
                    font.family:    Colors.fontFamily
                    font.pixelSize: Colors.fontSizeSm
                    color:          root.audio.muted ? Colors.textMuted : Colors.text
                    horizontalAlignment: Text.AlignRight
                    verticalAlignment:   Text.AlignVCenter
                }

                // Slider siempre visible: se puede arrastrar para cambiar
                // el volumen, no solo hacer scroll.
                Item {
                    id: volumeSlider
                    width:  56
                    height: Colors.barHeight - 8

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width:  parent.width
                        height: 4
                        radius: 2
                        color:  Colors.surface
                    }

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width:  volumeSlider.width * (root.audio.volume / 100)
                        height: 4
                        radius: 2
                        color:  root.audio.muted ? Colors.textSubtle : Colors.accent

                        Behavior on width { NumberAnimation { duration: Colors.animFast } }
                    }

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width:  6
                        height: 6
                        radius: 3
                        x: Math.max(0, Math.min(volumeSlider.width - width,
                            volumeSlider.width * (root.audio.volume / 100) - width / 2))
                        color: Colors.accent
                        visible: volumeChip.hovered || volumeSliderMouse.containsMouse
                    }

                    MouseArea {
                        id: volumeSliderMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor

                        function setFromX(x) {
                            const ratio = Math.max(0, Math.min(1, x / width))
                            root.audio.setVolume(Math.round(ratio * 100))
                        }

                        onPressed: mouse => setFromX(mouse.x)
                        onPositionChanged: mouse => {
                            if (pressed) setFromX(mouse.x)
                        }
                    }
                }
            }

            HoverHandler { id: volumeHover }

            WheelHandler {
                onWheel: event => {
                    if (event.angleDelta.y > 0)
                        root.audio.increaseVolume(5)
                    else
                        root.audio.decreaseVolume(5)
                }
            }
        }

        // ── Separador ────────────────────────────────────────────
        Item {
            visible: Settings.showSeparators
            width: 1
            height: Colors.barHeight - 8

            Rectangle {
                anchors.centerIn: parent
                width:  1
                height: 14
                color:  Colors.border
                opacity: 0.55
            }
        }

        // ── Hora compacta (opcional) ─────────────────────────────
        Text {
            visible: Settings.showTimeRight
            text:           root.clock.timeShort
            height:         Colors.barHeight - 8
            font.family:    Colors.fontFamily
            font.pixelSize: Colors.fontSizeSm
            color:          Colors.textMuted
            verticalAlignment: Text.AlignVCenter
        }

        // ── Ajustes ──────────────────────────────────────────────
        Item {
            id: settingsButton
            width:  28
            height: Colors.barHeight - 8

            Rectangle {
                anchors.fill: parent
                radius: Colors.radiusSm
                color:  settingsPointer.containsMouse ? Colors.surface : "transparent"

                Behavior on color { ColorAnimation { duration: Colors.animFast } }
            }

            Text {
                anchors.centerIn: parent
                text:           "󰒓"
                font.family:    Colors.iconFont
                font.pixelSize: Colors.iconSize
                color:          settingsPointer.containsMouse ? Colors.accent : Colors.textMuted

                Behavior on color { ColorAnimation { duration: Colors.animFast } }
            }

            MouseArea {
                id: settingsPointer
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Svc.UI.toggleSettings()
            }
        }
    }

    // ── Chip de indicador (icono + valor) ────────────────────────
    component StatChip: Item {
        id: chip

        property string icon
        property string value

        width:  chipRow.implicitWidth + Colors.spacingSm
        height: Colors.barHeight - 8

        Row {
            id: chipRow
            anchors.centerIn: parent
            spacing: 3

            Text {
                text:           chip.icon
                height:         Colors.barHeight - 8
                font.family:    Colors.iconFont
                font.pixelSize: Colors.fontSizeMd
                color:          Colors.textMuted
                verticalAlignment: Text.AlignVCenter
            }

            Text {
                text:           chip.value
                width:          32
                height:         Colors.barHeight - 8
                font.family:    Colors.fontFamily
                font.pixelSize: Colors.fontSizeSm
                color:          Colors.text
                horizontalAlignment: Text.AlignRight
                verticalAlignment:   Text.AlignVCenter
            }
        }
    }
}
