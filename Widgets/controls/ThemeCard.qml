import QtQuick
import "../../Config"

// Tarjeta de vista previa de un tema.
Rectangle {
    id: root

    property var theme: null
    property bool selected: false
    signal clicked()

    readonly property var palette: theme ? theme.palette : ({})
    readonly property bool hovered: pointer.containsMouse

    implicitWidth:  180
    implicitHeight: 90
    radius: Colors.radius
    color: palette.bg !== undefined ? palette.bg : Colors.bg
    border.width: selected ? 2 : 1
    border.color: selected ? Colors.accent
        : hovered ? Colors.textMuted : Colors.border

    Behavior on border.color { ColorAnimation { duration: Colors.animFast } }

    Column {
        anchors {
            fill: parent
            margins: 10
        }
        spacing: 6

        Row {
            spacing: 4

            Repeater {
                model: [
                    root.palette.bgAlt !== undefined ? root.palette.bgAlt : Colors.bgAlt,
                    root.palette.surface !== undefined ? root.palette.surface : Colors.surface,
                    root.palette.accent !== undefined ? root.palette.accent : Colors.accent,
                    root.palette.accentAlt !== undefined ? root.palette.accentAlt : Colors.accentAlt
                ]

                delegate: Rectangle {
                    required property var modelData
                    width: 18
                    height: 6
                    radius: 3
                    color: modelData
                }
            }
        }

        Text {
            width: parent.width
            text: root.theme ? root.theme.name : ""
            color: root.palette.text !== undefined ? root.palette.text : Colors.text
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeSm
            font.weight: Font.Medium
            elide: Text.ElideRight
        }

        Text {
            width: parent.width
            text: root.theme ? root.theme.id : ""
            color: root.palette.textMuted !== undefined ? root.palette.textMuted : Colors.textMuted
            font.family: Colors.fontFamily
            font.pixelSize: Colors.fontSizeXs
            elide: Text.ElideRight
        }
    }

    Rectangle {
        visible: root.selected
        width: 18
        height: 18
        radius: 9
        anchors {
            top: parent.top
            right: parent.right
            margins: 8
        }
        color: Colors.accent

        Text {
            anchors.centerIn: parent
            text: "󰄬"
            color: Colors.bg
            font.family: Colors.iconFont
            font.pixelSize: 12
        }
    }

    MouseArea {
        id: pointer
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
