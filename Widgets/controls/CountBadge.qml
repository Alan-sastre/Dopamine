import QtQuick
import "../../Config"

// Contador redondo. Se oculta cuando no hay nada que contar.
Rectangle {
    id: root

    property int count: 0

    visible: root.count > 0
    implicitHeight: 20
    implicitWidth: Math.max(height, label.implicitWidth + 12)
    width: implicitWidth
    height: implicitHeight
    radius: Colors.pill(height)
    color: Colors.control

    Text {
        id: label
        anchors.centerIn: parent
        text: root.count > 99 ? "99+" : root.count
        color: Colors.textStrong
        font.family: Colors.fontUi
        font.pixelSize: Math.max(9, Colors.fontSizeXs - 1)
        font.weight: Font.DemiBold
    }
}
