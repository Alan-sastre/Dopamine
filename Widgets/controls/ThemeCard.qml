import QtQuick
import "../../Config"

// Tarjeta de vista previa de un tema.
Rectangle {
    id: root

    property var theme: null
    property bool selected: false
    signal clicked()

    readonly property var palette: theme ? theme.palette : ({})
    readonly property bool hovered: pointer.containsMouse

    implicitWidth:  180
    implicitHeight: 90
    radius: selected ? Colors.shapeActive : Colors.shapeCard
    color: palette.bg !== undefined ? palette.bg : Colors.bg
    scale: pointer.pressed ? 0.97 : hovered ? 1.02 : 1

    activeFocusOnTab: true
    Accessible.role: Accessible.RadioButton
    Accessible.name: theme ? theme.name : ""
    Accessible.checked: selected
    Keys.onSpacePressed: root.clicked()
    Keys.onReturnPressed: root.clicked()

    Behavior on radius {
        NumberAnimation {
            duration: Colors.animShape
            easing.type: Easing.OutBack
            easing.overshoot: Colors.overshoot
        }
    }
    Behavior on scale { NumberAnimation { duration: Colors.animFast } }

    FocusRing { control: root }

    Column {
        anchors {
            fill: parent
            margins: 14
        }
        spacing: 7

        Row {
            spacing: 4

            Repeater {
                model: [
                    root.palette.bgAlt !== undefined ? root.palette.bgAlt : Colors.bgAlt,
                    root.palette.surface !== undefined ? root.palette.surface : Colors.surface,
                    root.palette.accent !== undefined ? root.palette.accent : Colors.accent,
                    root.palette.accentAlt !== undefined ? root.palette.accentAlt : Colors.accentAlt
                ]

                delegate: Rectangle {
                    required property var modelData
                    width: 16
                    height: 16
                    radius: Colors.pill(height)
                    color: modelData
                }
            }
        }

        Text {
            width: parent.width
            text: root.theme ? root.theme.name : ""
            color: root.palette.text !== undefined ? root.palette.text : Colors.text
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeSm
            font.weight: Font.Medium
            elide: Text.ElideRight
        }
    }

    Rectangle {
        visible: root.selected
        width: 24
        height: 24
        radius: Colors.pill(height)
        anchors {
            top: parent.top
            right: parent.right
            margins: 10
        }
        color: Colors.accent

        Text {
            anchors.centerIn: parent
            text: "󰄬"
            color: Colors.inkOn(Colors.accent)
            font.family: Colors.iconFont
            font.pixelSize: 14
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
