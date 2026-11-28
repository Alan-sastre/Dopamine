import QtQuick
import Quickshell
import Quickshell.Wayland
import "../Config"
import "../Services" as Svc

// Widgets que viven directamente sobre el escritorio. Se dibujan en la capa
// inferior y usan una máscara para no bloquear los clics fuera de las tarjetas.
PanelWindow {
    id: root

    readonly property real sc: Settings.desktopWidgetsScale

    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    visible: Settings.desktopWidgetsEnabled
        && (Settings.desktopClockEnabled || Settings.desktopSystemEnabled)
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "dopamine-desktop"

    // Solo las tarjetas reciben eventos; el resto del escritorio sigue libre.
    mask: Region {
        Region {
            x: Settings.desktopClockEnabled ? clockAnchor.x : 0
            y: Settings.desktopClockEnabled ? clockAnchor.y : 0
            width: Settings.desktopClockEnabled ? clockAnchor.width : 0
            height: Settings.desktopClockEnabled ? clockAnchor.height : 0
        }
        Region {
            x: Settings.desktopSystemEnabled ? systemAnchor.x : 0
            y: Settings.desktopSystemEnabled ? systemAnchor.y : 0
            width: Settings.desktopSystemEnabled ? systemAnchor.width : 0
            height: Settings.desktopSystemEnabled ? systemAnchor.height : 0
        }
    }

    // ── Reloj ───────────────────────────────────────────────────
    Item {
        id: clockAnchor
        visible: Settings.desktopClockEnabled
        x: Math.round(Settings.desktopClockX * root.width)
        y: Math.round(Settings.desktopClockY * root.height)
        width: clockCard.width
        height: clockCard.height

        Rectangle {
            id: clockCard
            width: 300 * root.sc
            height: 144 * root.sc
            radius: Colors.radiusLg
            color: Qt.rgba(Colors.bgFloat.r, Colors.bgFloat.g, Colors.bgFloat.b, 0.88)
            border.width: 1
            border.color: clockPointer.containsMouse ? Colors.accent : Colors.border

            Behavior on border.color { ColorAnimation { duration: Colors.animFast } }

            Column {
                anchors {
                    fill: parent
                    margins: 18 * root.sc
                }
                spacing: 4 * root.sc

                Text {
                    text: "DOPAMINE"
                    color: Colors.accent
                    font.family: Colors.fontUi
                    font.pixelSize: 9 * root.sc
                    font.weight: Font.Bold
                    font.letterSpacing: 1.5
                }

                Text {
                    text: Svc.Clock.timeShort
                    color: Colors.text
                    font.family: Colors.fontFamily
                    font.pixelSize: 46 * root.sc
                    font.bold: true
                }

                Text {
                    width: parent.width
                    text: Svc.Clock.dateFull
                    color: Colors.textMuted
                    font.family: Colors.fontUi
                    font.pixelSize: 12 * root.sc
                    elide: Text.ElideRight
                }
            }

            MouseArea {
                id: clockPointer
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.SizeAllCursor
                drag.target: clockCard
                drag.axis: Drag.XAndYAxis
                onReleased: {
                    const maxX = Math.max(0, root.width - clockCard.width)
                    const maxY = Math.max(0, root.height - clockCard.height)
                    Settings.desktopClockX = Math.max(0, Math.min(1,
                        (clockAnchor.x + clockCard.x) / root.width))
                    Settings.desktopClockY = Math.max(0, Math.min(1,
                        (clockAnchor.y + clockCard.y) / root.height))
                    clockCard.x = 0
                    clockCard.y = 0
                }
            }
        }
    }

    // ── Sistema ─────────────────────────────────────────────────
    Item {
        id: systemAnchor
        visible: Settings.desktopSystemEnabled
        x: Math.round(Settings.desktopSystemX * root.width)
        y: Math.round(Settings.desktopSystemY * root.height)
        width: systemCard.width
        height: systemCard.height

        Rectangle {
            id: systemCard
            width: 280 * root.sc
            height: 156 * root.sc
            radius: Colors.radiusLg
            color: Qt.rgba(Colors.bgFloat.r, Colors.bgFloat.g, Colors.bgFloat.b, 0.88)
            border.width: 1
            border.color: systemPointer.containsMouse ? Colors.accent : Colors.border

            Behavior on border.color { ColorAnimation { duration: Colors.animFast } }

            Column {
                anchors {
                    fill: parent
                    margins: 16 * root.sc
                }
                spacing: 8 * root.sc

                Text {
                    text: "SISTEMA"
                    color: Colors.accent
                    font.family: Colors.fontUi
                    font.pixelSize: 9 * root.sc
                    font.weight: Font.Bold
                    font.letterSpacing: 1.5
                }

                Row {
                    width: parent.width
                    spacing: 10 * root.sc

                    Rectangle {
                        width: (parent.width - 10 * root.sc) / 2
                        height: 50 * root.sc
                        radius: Colors.radiusSm
                        color: Colors.surface

                        Column {
                            anchors.centerIn: parent
                            spacing: 1

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: "CPU"
                                color: Colors.textMuted
                                font.family: Colors.fontUi
                                font.pixelSize: 9 * root.sc
                            }

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: Math.round(Svc.SystemInfo.cpuUsage) + "%"
                                color: Colors.text
                                font.family: Colors.fontFamily
                                font.pixelSize: 16 * root.sc
                                font.bold: true
                            }
                        }
                    }

                    Rectangle {
                        width: (parent.width - 10 * root.sc) / 2
                        height: 50 * root.sc
                        radius: Colors.radiusSm
                        color: Colors.surface

                        Column {
                            anchors.centerIn: parent
                            spacing: 1

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: "RAM"
                                color: Colors.textMuted
                                font.family: Colors.fontUi
                                font.pixelSize: 9 * root.sc
                            }

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: Math.round(Svc.SystemInfo.memUsage) + "%"
                                color: Colors.text
                                font.family: Colors.fontFamily
                                font.pixelSize: 16 * root.sc
                                font.bold: true
                            }
                        }
                    }
                }

                Row {
                    width: parent.width
                    spacing: 6 * root.sc

                    Text {
                        text: Svc.SystemInfo.hasBattery ? Svc.SystemInfo.batteryIcon : "󰚥"
                        color: Colors.textMuted
                        font.family: Colors.iconFont
                        font.pixelSize: 14 * root.sc
                    }

                    Text {
                        text: Svc.SystemInfo.hasBattery
                            ? Math.round(Svc.SystemInfo.batteryPercent) + "% · "
                                + (Svc.SystemInfo.batteryCharging ? "cargando" : "batería")
                            : "Conectado a corriente"
                        color: Colors.text
                        font.family: Colors.fontUi
                        font.pixelSize: 11 * root.sc
                        elide: Text.ElideRight
                        width: parent.width - 24 * root.sc
                    }
                }
            }

            MouseArea {
                id: systemPointer
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.SizeAllCursor
                drag.target: systemCard
                drag.axis: Drag.XAndYAxis
                onReleased: {
                    Settings.desktopSystemX = Math.max(0, Math.min(1,
                        (systemAnchor.x + systemCard.x) / root.width))
                    Settings.desktopSystemY = Math.max(0, Math.min(1,
                        (systemAnchor.y + systemCard.y) / root.height))
                    systemCard.x = 0
                    systemCard.y = 0
                }
            }
        }
    }
}
