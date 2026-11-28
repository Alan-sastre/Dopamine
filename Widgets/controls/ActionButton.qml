import QtQuick
import "../../Config"

// Botón compacto con icono y texto.
Rectangle {
    id: root

    property string text: ""
    property string icon: ""
    property bool danger: false
    signal clicked()

    implicitWidth:  content.implicitWidth + 22
    implicitHeight: 30
    radius: Colors.radiusSm
    color: root.danger
        ? (pointer.containsMouse ? Qt.lighter(Colors.red, 1.1) : Colors.red)
        : (pointer.containsMouse ? Colors.overlay : Colors.surface)
    border.width: 1
    border.color: root.danger ? Colors.red : Colors.border

    Behavior on color { ColorAnimation { duration: Colors.animFast } }

    Row {
        id: content
        anchors.centerIn: parent
        spacing: 6

        Text {
            visible: root.icon !== ""
            text:           root.icon
            color:          root.danger ? Colors.bg : Colors.textMuted
            font.family:    Colors.iconFont
            font.pixelSize: 13
        }

        Text {
            text:           root.text
            color:          root.danger ? Colors.bg : Colors.text
            font.family:    Colors.fontUi
            font.pixelSize: Colors.fontSizeSm
            font.weight:    Font.Medium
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
