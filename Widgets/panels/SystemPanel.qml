import QtQuick
import "../../Config"
import "../../Services" as Svc
import "../controls"

// Uso del sistema y los procesos que más consumen.
Column {
    id: root

    readonly property var processes: Svc.Processes.items.slice(0, 6)

    width: parent ? parent.width : 0
    spacing: 12

    Row {
        id: stats
        readonly property int columns: Svc.Gpu.available ? 3 : 2
        readonly property real tileWidth: (width - spacing * (columns - 1)) / columns
        width: parent.width
        spacing: 8

        StatTile {
            width: stats.tileWidth
            icon: stats.columns < 3 ? "󰻠" : ""
            label: "CPU"
            value: Math.round(Svc.SystemInfo.cpuUsage) + "%"
            ratio: Svc.SystemInfo.cpuUsage / 100
        }

        StatTile {
            width: stats.tileWidth
            icon: stats.columns < 3 ? "󰍛" : ""
            label: "RAM · " + (Svc.SystemInfo.memUsedKb / 1048576).toFixed(1) + " GB"
            value: Math.round(Svc.SystemInfo.memUsage) + "%"
            ratio: Svc.SystemInfo.memUsage / 100
        }

        StatTile {
            visible: Svc.Gpu.available
            width: stats.tileWidth
            label: "GPU"
            value: Math.round(Svc.Gpu.usage) + "%"
            ratio: Svc.Gpu.usage / 100
        }
    }

    StatTile {
        visible: Svc.SystemInfo.hasBattery
        width: parent.width
        icon: Svc.SystemInfo.batteryIcon
        label: "Batería"
        value: Math.round(Svc.SystemInfo.batteryPercent) + "%"
        interactive: true
        onClicked: Svc.UI.openIsland("battery")
    }

    SectionHeader {
        width: parent.width
        title: "Procesos"

        ExpressiveButton {
            implicitHeight: 30
            icon: "󰑐"
            iconPixelSize: 13
            accessibleName: "Actualizar procesos"
            onClicked: Svc.Processes.refresh()
        }

        ExpressiveButton {
            implicitHeight: 30
            text: "Ver todos"
            onClicked: Svc.UI.openIsland("processes")
        }
    }

    Column {
        width: parent.width
        spacing: 3

        Repeater {
            model: root.processes

            delegate: GroupRow {
                id: row
                required property var modelData
                required property int index
                readonly property bool killable: Svc.Processes.canKill(modelData.pid)

                implicitHeight: 40
                interactive: false
                first: index === 0
                last: index === root.processes.length - 1

                Text {
                    anchors.left: parent.left
                    anchors.right: usage.left
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: row.modelData.name
                    color: Colors.textStrong
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                }

                Text {
                    id: usage
                    anchors.right: actions.left
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: row.modelData.cpu.toFixed(0) + "% CPU · "
                        + row.modelData.mem.toFixed(0) + "% RAM"
                    color: Colors.textOnCard
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    font.features: { "tnum": 1 }
                }

                Row {
                    id: actions
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 3

                    ExpressiveButton {
                        implicitHeight: 28
                        onCard: true
                        enabled: row.killable
                        icon: "󰅖"
                        iconPixelSize: 11
                        accessibleName: "Finalizar " + row.modelData.name
                        onClicked: Svc.Processes.terminate(row.modelData.pid)
                    }

                    ExpressiveButton {
                        implicitHeight: 28
                        onCard: true
                        enabled: row.killable
                        icon: "󰚃"
                        iconPixelSize: 12
                        accessibleName: "Forzar el cierre de " + row.modelData.name
                        onClicked: Svc.Processes.forceKill(row.modelData.pid)
                    }
                }
            }
        }
    }

    Text {
        visible: root.processes.length === 0
        width: parent.width
        text: "Cargando procesos…"
        color: Colors.textOnCard
        font.family: Colors.fontUi
        font.pixelSize: Colors.fontSizeXs
        horizontalAlignment: Text.AlignHCenter
    }
}
