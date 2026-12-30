import QtQuick
import "../../Config"

// Fila de un grupo: las esquinas exteriores son grandes y las interiores
// pequeñas, para que varias filas seguidas se lean como un solo bloque.
Rectangle {
    id: root

    property bool first: true
    property bool last: true
    property bool selected: false
    property bool interactive: true
    // Sobre una tarjeta necesita un tono más para distinguirse.
    property bool onCard: false
    property string accessibleName: ""
    default property alias content: slot.data
    signal clicked()

    readonly property bool hovered: hover.hovered
    readonly property color fill: root.onCard ? Colors.control : Colors.card
    readonly property color hoverFill: root.onCard
        ? Qt.lighter(Colors.control, 1.12) : Colors.control
    readonly property color ink: root.selected
        ? Colors.inkOn(Colors.accent) : Colors.textStrong
    readonly property color softInk: root.selected ? root.ink
        : root.onCard || root.hovered ? Colors.textOnControl : Colors.textOnCard
    readonly property real outer: Math.min(Colors.shapeCard, height / 2)
    readonly property real topCorner: root.selected ? Math.min(Colors.shapeActive, height / 2)
        : root.first ? root.outer : Colors.shapeInner
    readonly property real bottomCorner: root.selected ? Math.min(Colors.shapeActive, height / 2)
        : root.last ? root.outer : Colors.shapeInner

    width: parent ? parent.width : 0
    implicitHeight: 48
    height: implicitHeight
    topLeftRadius: root.topCorner
    topRightRadius: root.topCorner
    bottomLeftRadius: root.bottomCorner
    bottomRightRadius: root.bottomCorner
    color: root.selected ? Colors.accent
        : root.interactive && root.hovered ? root.hoverFill : root.fill

    activeFocusOnTab: root.interactive
    Accessible.role: Accessible.Button
    Accessible.name: root.accessibleName
    Accessible.onPressAction: if (root.interactive) root.clicked()
    Keys.onSpacePressed: if (root.interactive) root.clicked()
    Keys.onReturnPressed: if (root.interactive) root.clicked()

    Behavior on color { ColorAnimation { duration: Colors.animFast } }

    HoverHandler { id: hover }

    MouseArea {
        anchors.fill: parent
        enabled: root.interactive
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }

    Item {
        id: slot
        anchors.fill: parent
        anchors.leftMargin: 14
        anchors.rightMargin: 9
    }

    Rectangle {
        anchors.fill: parent
        visible: root.activeFocus
        color: "transparent"
        topLeftRadius: root.topCorner
        topRightRadius: root.topCorner
        bottomLeftRadius: root.bottomCorner
        bottomRightRadius: root.bottomCorner
        border.width: 2
        border.color: root.selected ? Colors.textStrong : Colors.accent
    }
}
