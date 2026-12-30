import QtQuick
import QtQuick.Controls
import "../../Config"
import "../../Services" as Svc
import ".."
import "../controls"

// Inicio de la isla: calendario, controles rápidos, resumen y sesión.
Item {
    id: root

    // Sitio disponible: si el contenido no cabe, se desplaza sobre el pie.
    property real maxHeight: 0

    readonly property var links: {
        const list = []
        if (Svc.Weather.enabled)
            list.push({ panel: "weather", icon: Svc.Weather.icon,
                text: Svc.Weather.summary, detail: Svc.Weather.detail })
        if (Settings.islandShowNotifications)
            list.push({ panel: "notifications",
                icon: Svc.Notifications.dnd ? "󰂛" : "󰂚",
                text: Svc.Notifications.count === 0 ? "Sin notificaciones"
                    : Svc.Notifications.count === 1 ? "1 notificación"
                    : Svc.Notifications.count + " notificaciones",
                detail: Svc.Notifications.dnd ? "No molestar" : "" })
        if (Settings.islandShowClipboard)
            list.push({ panel: "clipboard", icon: "󰅍",
                text: Svc.Clipboard.count > 0 ? Svc.Clipboard.items[0].preview
                    : "Portapapeles vacío",
                detail: "" })
        if (Settings.islandShowGithub)
            list.push({ panel: "github", icon: "󰊤",
                text: Svc.Github.available
                    ? Svc.Github.totalLabel + " contribuciones" : "Actividad de GitHub",
                detail: "" })
        return list
    }

    width: parent ? parent.width : 0
    implicitHeight: scroller.contentHeight + 12 + session.height

    Flickable {
        id: scroller
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: Math.min(contentHeight, root.maxHeight - 12 - session.height)
        contentHeight: Math.max(calendarColumn.height, today.height)
        interactive: contentHeight > height
        clip: interactive
        boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: ThinScrollBar { visible: scroller.interactive }

        Column {
            id: calendarColumn
            width: 292
            spacing: 12

            Item {
                width: parent.width
                height: time.height

                Text {
                    id: time
                    x: 4
                    text: Svc.Clock.timeShort
                    color: Colors.textStrong
                    font.family: Colors.fontUi
                    font.pixelSize: Settings.clock24h ? 44 : 36
                    font.weight: Font.DemiBold
                    font.features: { "tnum": 1 }
                }

                ExpressiveButton {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    implicitHeight: 38
                    icon: "󰸉"
                    iconPixelSize: 17
                    accessibleName: "Cambiar fondo"
                    onClicked: {
                        Wallpaper.scan()
                        Svc.UI.openIsland("wallpaper")
                    }
                }
            }

            CalendarCard {}

            Row {
                id: stats
                readonly property int columns: Svc.SystemInfo.hasBattery ? 3 : 2
                readonly property real tileWidth: (width - spacing * (columns - 1)) / columns

                width: parent.width
                spacing: 8

                StatTile {
                    width: stats.tileWidth
                    icon: "󰻠"
                    label: "CPU"
                    value: Math.round(Svc.SystemInfo.cpuUsage) + "%"
                    ratio: Svc.SystemInfo.cpuUsage / 100
                    interactive: true
                    onClicked: Svc.UI.openIsland("system")
                }

                StatTile {
                    width: stats.tileWidth
                    icon: "󰍛"
                    label: "RAM"
                    value: Math.round(Svc.SystemInfo.memUsage) + "%"
                    ratio: Svc.SystemInfo.memUsage / 100
                    interactive: true
                    onClicked: Svc.UI.openIsland("system")
                }

                StatTile {
                    visible: Svc.SystemInfo.hasBattery
                    width: stats.tileWidth
                    icon: Svc.SystemInfo.batteryIcon
                    label: "Batería"
                    value: Math.round(Svc.SystemInfo.batteryPercent) + "%"
                    interactive: true
                    onClicked: Svc.UI.openIsland("battery")
                }
            }
        }

        Column {
            id: today
            anchors.left: calendarColumn.right
            anchors.leftMargin: 14
            anchors.right: parent.right
            anchors.rightMargin: scroller.interactive ? 14 : 0
            spacing: 10

            QuickControls {}

            GroupRow {
                visible: Settings.islandShowMedia
                implicitHeight: 72
                accessibleName: "Abrir reproductor"
                onClicked: Svc.UI.openIsland("media")

                MediaArt {
                    id: art
                    x: -3
                    anchors.verticalCenter: parent.verticalCenter
                    width: 50
                    height: 50
                    radius: Colors.shapeActive
                    background: Colors.control
                }

                Column {
                    anchors.left: art.right
                    anchors.leftMargin: 12
                    anchors.right: transport.left
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2

                    Text {
                        width: parent.width
                        text: Svc.Media.available
                            ? (Svc.Media.title || "Reproduciendo") : "Sin reproducción"
                        color: Colors.textStrong
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeSm
                        font.weight: Font.DemiBold
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                    }

                    Text {
                        width: parent.width
                        text: Svc.Media.available
                            ? (Svc.Media.artist || Svc.Media.identity) : "Abre algo en tu reproductor"
                        color: Colors.textOnControl
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                    }
                }

                Row {
                    id: transport
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 5

                    ExpressiveButton {
                        visible: Svc.Media.available
                        anchors.verticalCenter: parent.verticalCenter
                        implicitHeight: 34
                        onCard: true
                        icon: "󰒮"
                        accessibleName: "Anterior"
                        onClicked: Svc.Media.previous()
                    }

                    ExpressiveButton {
                        implicitHeight: 44
                        tone: "alt"
                        checked: Svc.Media.playing
                        enabled: Svc.Media.available
                        icon: Svc.Media.playing ? "󰏤" : "󰐊"
                        iconPixelSize: 20
                        accessibleName: Svc.Media.playing ? "Pausar" : "Reproducir"
                        onClicked: Svc.Media.toggle()
                    }

                    ExpressiveButton {
                        visible: Svc.Media.available
                        anchors.verticalCenter: parent.verticalCenter
                        implicitHeight: 34
                        onCard: true
                        icon: "󰒭"
                        accessibleName: "Siguiente"
                        onClicked: Svc.Media.next()
                    }
                }
            }

            Column {
                visible: root.links.length > 0
                width: parent.width
                spacing: 3

                Repeater {
                    model: root.links

                    delegate: GroupRow {
                        id: link
                        required property var modelData
                        required property int index

                        implicitHeight: 42
                        first: index === 0
                        last: index === root.links.length - 1
                        accessibleName: modelData.text
                        onClicked: Svc.UI.openIsland(modelData.panel)

                        Text {
                            id: glyph
                            width: 20
                            anchors.verticalCenter: parent.verticalCenter
                            text: link.modelData.icon
                            color: Colors.accent
                            font.family: Colors.iconFont
                            font.pixelSize: 16
                        }

                        Text {
                            anchors.left: glyph.right
                            anchors.leftMargin: 10
                            anchors.right: detail.left
                            anchors.rightMargin: 8
                            anchors.verticalCenter: parent.verticalCenter
                            text: link.modelData.text
                            color: link.ink
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeXs
                            textFormat: Text.PlainText
                            maximumLineCount: 1
                            elide: Text.ElideRight
                        }

                        Text {
                            id: detail
                            anchors.right: chevron.left
                            anchors.rightMargin: text !== "" ? 6 : 0
                            anchors.verticalCenter: parent.verticalCenter
                            text: link.modelData.detail
                            color: link.softInk
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeXs
                        }

                        Text {
                            id: chevron
                            anchors.right: parent.right
                            anchors.rightMargin: 4
                            anchors.verticalCenter: parent.verticalCenter
                            text: "󰅂"
                            color: link.softInk
                            font.family: Colors.iconFont
                            font.pixelSize: 14
                        }
                    }
                }
            }
        }
    }

    SessionBar {
        id: session
        anchors.top: scroller.bottom
        anchors.topMargin: 12
    }
}
