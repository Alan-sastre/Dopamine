import QtQuick
import "../../Config"
import "../../Services" as Svc
import "../controls"

// Calendario del mes. El mes visible vive en Svc.UI para que el IPC lo mueva.
Rectangle {
    id: root

    readonly property var month: {
        Svc.Clock.dateIso
        const now = new Date()
        return new Date(now.getFullYear(), now.getMonth() + Svc.UI.calendarOffset, 1)
    }
    readonly property int today: {
        Svc.Clock.dateIso
        return Svc.UI.calendarOffset === 0 ? new Date().getDate() : -1
    }
    readonly property var cells: {
        const offset = (root.month.getDay() + 6) % 7
        const total = new Date(root.month.getFullYear(), root.month.getMonth() + 1, 0).getDate()
        const list = []
        for (let i = 0; i < offset; i++) list.push(0)
        for (let day = 1; day <= total; day++) list.push(day)
        return list
    }
    readonly property var weekdays: Settings.locale.startsWith("es")
        ? ["L", "M", "X", "J", "V", "S", "D"]
        : ["M", "T", "W", "T", "F", "S", "S"]
    readonly property real cellWidth: grid.width / 7

    width: parent ? parent.width : 0
    // Siempre seis semanas: el panel no salta al cambiar de mes.
    implicitHeight: 14 + 34 + 10 + 24 + 34 * 6 + 14
    height: implicitHeight
    radius: Colors.shapeCard
    color: Colors.card

    Item {
        id: heading
        x: 18
        y: 14
        width: parent.width - 32
        height: 34

        Text {
            anchors.left: parent.left
            anchors.right: buttons.left
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            text: Svc.Clock.capitalize(Qt.locale(Settings.locale).toString(root.month, "MMMM yyyy"))
            color: Colors.textStrong
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeMd
            font.weight: Font.DemiBold
            elide: Text.ElideRight
        }

        Row {
            id: buttons
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            ExpressiveButton {
                visible: Svc.UI.calendarOffset !== 0
                implicitHeight: 32
                tone: "accent"
                text: "Hoy"
                onClicked: Svc.UI.calendarOffset = 0
            }

            ExpressiveButton {
                implicitHeight: 32
                onCard: true
                icon: "󰅁"
                accessibleName: "Mes anterior"
                onClicked: Svc.UI.calendarOffset--
            }

            ExpressiveButton {
                implicitHeight: 32
                onCard: true
                icon: "󰅂"
                accessibleName: "Mes siguiente"
                onClicked: Svc.UI.calendarOffset++
            }
        }
    }

    Grid {
        id: grid
        x: 12
        anchors.top: heading.bottom
        anchors.topMargin: 10
        width: parent.width - 24
        columns: 7

        Repeater {
            model: root.weekdays

            delegate: Text {
                required property string modelData
                width: root.cellWidth
                height: 24
                text: modelData
                color: Colors.textOnCard
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }

        Repeater {
            model: root.cells

            delegate: Item {
                id: cell
                required property int modelData
                readonly property bool isToday: modelData > 0 && modelData === root.today

                width: root.cellWidth
                height: 34

                Rectangle {
                    anchors.centerIn: parent
                    visible: cell.isToday
                    width: 32
                    height: 32
                    radius: Colors.shapeActive
                    color: Colors.accent
                }

                Text {
                    anchors.centerIn: parent
                    text: cell.modelData > 0 ? cell.modelData : ""
                    color: cell.isToday ? Colors.inkOn(Colors.accent) : Colors.textStrong
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeSm
                    font.weight: cell.isToday ? Font.DemiBold : Font.Normal
                    font.features: { "tnum": 1 }
                }
            }
        }
    }
}
