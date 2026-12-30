import QtQuick
import "../../Config"

// Interruptor grande de los controles rápidos. Apagado es una píldora gris;
// encendido, un bloque de acento. Si tiene detalle, la flecha lo despliega.
Rectangle {
    id: root

    property string icon: ""
    property string label: ""
    property string detail: ""
    property bool active: false
    property bool expandable: false
    property bool expanded: false
    signal clicked()
    signal expandClicked()

    readonly property color ink: root.active ? Colors.inkOn(Colors.accent) : Colors.textStrong
    readonly property color softInk: root.active ? root.ink : Colors.textOnCard

    implicitHeight: 54
    height: implicitHeight
    radius: pointer.pressed ? Colors.shapePressed
        : root.active ? Colors.shapeActive : Colors.pill(height)
    color: root.active
        ? (pointer.containsMouse ? Qt.lighter(Colors.accent, 1.06) : Colors.accent)
        : (pointer.containsMouse ? Colors.control : Colors.card)
    opacity: root.enabled ? 1 : 0.45

    activeFocusOnTab: root.enabled
    Accessible.role: Accessible.Button
    Accessible.name: root.label + ", " + root.detail
    Accessible.checked: root.active
    Accessible.onPressAction: root.clicked()
    Keys.onSpacePressed: root.clicked()
    Keys.onReturnPressed: root.clicked()

    Behavior on color { ColorAnimation { duration: Colors.animFast } }
    Behavior on radius {
        NumberAnimation {
            duration: Colors.animShape
            easing.type: Easing.OutBack
            easing.overshoot: Colors.overshoot
        }
    }

    FocusRing { control: root }

    MouseArea {
        id: pointer
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }

    Text {
        id: glyph
        x: 17
        width: 22
        anchors.verticalCenter: parent.verticalCenter
        text: root.icon
        color: root.ink
        font.family: Colors.iconFont
        font.pixelSize: 20
        horizontalAlignment: Text.AlignHCenter
    }

    Column {
        anchors.left: glyph.right
        anchors.leftMargin: 11
        anchors.right: root.expandable ? chevron.left : parent.right
        anchors.rightMargin: root.expandable ? 4 : 16
        anchors.verticalCenter: parent.verticalCenter

        Text {
            width: parent.width
            text: root.label
            color: root.ink
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeSm
            font.weight: Font.DemiBold
            elide: Text.ElideRight
        }

        Text {
            width: parent.width
            visible: text.length > 0
            text: root.detail
            color: root.softInk
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeXs
            elide: Text.ElideRight
        }
    }

    Rectangle {
        id: chevron
        visible: root.expandable
        anchors.right: parent.right
        anchors.rightMargin: 9
        anchors.verticalCenter: parent.verticalCenter
        width: 34
        height: 34
        radius: Colors.pill(height)
        color: Qt.rgba(root.ink.r, root.ink.g, root.ink.b,
            chevronMouse.containsMouse ? 0.2 : root.expanded ? 0.14 : 0)

        activeFocusOnTab: root.expandable
        Accessible.role: Accessible.Button
        Accessible.name: (root.expanded ? "Ocultar " : "Mostrar ") + root.label
        Accessible.onPressAction: root.expandClicked()
        Keys.onSpacePressed: root.expandClicked()
        Keys.onReturnPressed: root.expandClicked()

        Behavior on color { ColorAnimation { duration: Colors.animFast } }

        FocusRing { control: chevron }

        Text {
            anchors.centerIn: parent
            text: "󰅀"
            color: root.ink
            font.family: Colors.iconFont
            font.pixelSize: 15
            rotation: root.expanded ? 180 : 0

            Behavior on rotation {
                NumberAnimation { duration: Colors.animNormal; easing.type: Easing.OutCubic }
            }
        }

        MouseArea {
            id: chevronMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.expandClicked()
        }
    }
}
