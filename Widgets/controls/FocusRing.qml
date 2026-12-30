import QtQuick
import "../../Config"

// Anillo de foco de teclado. Solo aparece al navegar con Tab.
Rectangle {
    id: root

    required property Item control

    anchors.fill: parent
    anchors.margins: -3
    radius: root.control.radius > 0 ? root.control.radius + 3 : 0
    color: "transparent"
    border.width: 2
    border.color: Colors.accent
    visible: root.control.activeFocus
}
