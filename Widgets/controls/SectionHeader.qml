import QtQuick
import "../../Config"

// Título de sección con contador y acciones a la derecha.
Item {
    id: root

    property string title: ""
    property int count: 0
    property int titlePixelSize: Colors.fontSizeSm
    default property alias actions: actionRow.data

    implicitHeight: Math.max(28, actionRow.implicitHeight)
    height: implicitHeight

    Row {
        anchors.left: parent.left
        anchors.right: actionRow.left
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8

        Text {
            text: root.title
            color: Colors.textStrong
            font.family: Colors.fontUi
            font.pixelSize: root.titlePixelSize
            font.weight: Font.DemiBold
            anchors.verticalCenter: parent.verticalCenter
        }

        CountBadge {
            count: root.count
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    Row {
        id: actionRow
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6
    }
}
