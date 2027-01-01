import QtQuick
import "../../Config"

// Chip base: píldora en reposo y bloque de acento con su panel abierto.
Rectangle {
    id: chip

    property bool active: false
    property string accessibleName: ""
    default property alias content: chipRow.data
    signal clicked()

    readonly property bool hovered: chipHover.hovered
    readonly property color ink: chip.active
        ? Colors.inkOn(Colors.barAccent) : Colors.barInk
    readonly property color softInk: chip.active ? chip.ink
        : chip.hovered ? Colors.chipHoverInk : Colors.chipSoftInk

    implicitWidth: chipRow.implicitWidth + 16
    implicitHeight: Math.max(20, Colors.barHeight - 6)
    radius: chip.active ? Math.min(Colors.shapeInner + 1, height / 2) : Colors.pill(height)
    color: chip.active ? Colors.barAccent
        : chip.hovered ? Colors.chipHover : Colors.chipRest

    Accessible.role: Accessible.Button
    Accessible.name: chip.accessibleName
    Accessible.onPressAction: chip.clicked()

    Behavior on color { ColorAnimation { duration: Colors.animFast } }
    Behavior on radius {
        NumberAnimation {
            duration: Colors.animShape
            easing.type: Easing.OutBack
            easing.overshoot: Colors.overshoot
        }
    }

    HoverHandler { id: chipHover }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: chip.clicked()
    }

    Row {
        id: chipRow
        anchors.centerIn: parent
        height: parent.height
        spacing: 5
    }
}
