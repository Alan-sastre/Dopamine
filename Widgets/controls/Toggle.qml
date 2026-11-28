import QtQuick
import "../../Config"

// Interruptor animado. El estado se controla desde fuera mediante `checked`;
// al pulsar solo se emite la señal para no romper los bindings.
Item {
    id: root

    property bool checked: false
    signal toggled(bool value)

    implicitWidth:  46
    implicitHeight: 26

    Rectangle {
        id: track
        anchors.fill: parent
        radius: height / 2
        color: root.checked ? Colors.accent : Colors.surface
        border.width: 1
        border.color: root.checked ? Colors.accent
            : pointer.containsMouse ? Colors.textMuted : Colors.border

        Behavior on color { ColorAnimation { duration: Colors.animFast } }
        Behavior on border.color { ColorAnimation { duration: Colors.animFast } }

        Rectangle {
            id: knob
            width:  20
            height: 20
            radius: 10
            y: 3
            x: root.checked ? track.width - width - 3 : 3
            color: root.checked ? Colors.bg : Colors.textMuted

            Behavior on x { NumberAnimation { duration: Colors.animNormal; easing.type: Easing.OutCubic } }
            Behavior on color { ColorAnimation { duration: Colors.animFast } }
        }
    }

    MouseArea {
        id: pointer
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled(!root.checked)
    }
}
