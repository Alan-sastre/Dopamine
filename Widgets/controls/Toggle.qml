import QtQuick
import "../../Config"

// Interruptor animado. El estado se controla desde fuera mediante `checked`;
// al pulsar solo se emite la señal para no romper los bindings.
Rectangle {
    id: root

    property bool checked: false
    property string accessibleName: ""
    signal toggled(bool value)

    implicitWidth: 50
    implicitHeight: 30
    width: implicitWidth
    height: implicitHeight
    radius: Colors.pill(height)
    color: root.checked ? Colors.accent
        : pointer.containsMouse ? Qt.lighter(Colors.control, 1.12) : Colors.control

    activeFocusOnTab: true
    Accessible.role: Accessible.CheckBox
    Accessible.name: root.accessibleName
    Accessible.checked: root.checked
    Accessible.onPressAction: root.toggled(!root.checked)
    Keys.onSpacePressed: root.toggled(!root.checked)
    Keys.onReturnPressed: root.toggled(!root.checked)

    Behavior on color { ColorAnimation { duration: Colors.animFast } }

    FocusRing { control: root }

    Rectangle {
        id: knob
        readonly property int size: root.checked ? 22 : 16

        width: pointer.pressed ? size + 4 : size
        height: size
        radius: Colors.pill(height)
        anchors.verticalCenter: parent.verticalCenter
        x: root.checked ? root.width - width - 4 : (root.height - size) / 2
        color: root.checked ? Colors.inkOn(Colors.accent) : Colors.textOnControl

        Behavior on x {
            NumberAnimation {
                duration: Colors.animShape
                easing.type: Easing.OutBack
                easing.overshoot: Colors.overshoot
            }
        }
        Behavior on width { NumberAnimation { duration: Colors.animFast } }
        Behavior on height { NumberAnimation { duration: Colors.animFast } }

        Text {
            anchors.centerIn: parent
            opacity: root.checked ? 1 : 0
            text: "󰄬"
            color: Colors.accent
            font.family: Colors.iconFont
            font.pixelSize: 13

            Behavior on opacity { NumberAnimation { duration: Colors.animFast } }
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
