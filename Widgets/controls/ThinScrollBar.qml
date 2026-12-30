import QtQuick
import QtQuick.Controls
import "../../Config"

// Barra de desplazamiento fina.
ScrollBar {
    id: root

    policy: ScrollBar.AsNeeded
    width: 10
    padding: 2

    contentItem: Rectangle {
        implicitWidth: 6
        radius: Colors.pill(width)
        color: root.pressed || root.hovered ? Colors.accent : Colors.textOnCard
        opacity: root.size < 1 ? (root.active ? 0.9 : 0.5) : 0

        Behavior on opacity { NumberAnimation { duration: Colors.animFast } }
    }

    background: Item {}
}
