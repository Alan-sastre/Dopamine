import QtQuick
import "../../Config"

// Selector de opciones: segmentos unidos; el elegido se llena de acento.
Row {
    id: root

    property var options: []
    property string current: ""
    // Reparte el ancho disponible a partes iguales.
    property bool stretch: false
    property bool onCard: true
    signal selected(string value)

    spacing: 3

    Repeater {
        model: root.options

        delegate: Rectangle {
            id: segment
            required property var modelData
            required property int index

            readonly property bool active: root.current === modelData.value
            readonly property real outer: Colors.pill(height)
            readonly property real start: active || index === 0 ? outer : Colors.shapeInner
            readonly property real end: active || index === root.options.length - 1
                ? outer : Colors.shapeInner
            readonly property color fill: root.onCard ? Colors.control : Colors.card

            width: root.stretch
                ? (root.width - root.spacing * (root.options.length - 1)) / root.options.length
                : Math.max(44, label.implicitWidth + 26)
            height: 34
            topLeftRadius: start
            bottomLeftRadius: start
            topRightRadius: end
            bottomRightRadius: end
            radius: outer
            color: active ? Colors.accent
                : pointer.containsMouse ? Qt.lighter(fill, 1.15) : fill

            activeFocusOnTab: true
            Accessible.role: Accessible.RadioButton
            Accessible.name: modelData.label
            Accessible.checked: active
            Accessible.onPressAction: root.selected(modelData.value)
            Keys.onSpacePressed: root.selected(modelData.value)
            Keys.onReturnPressed: root.selected(modelData.value)

            Behavior on color { ColorAnimation { duration: Colors.animFast } }

            FocusRing { control: segment }

            Text {
                id: label
                anchors.centerIn: parent
                width: Math.min(implicitWidth, segment.width - 12)
                text: segment.modelData.label
                color: segment.active ? Colors.inkOn(Colors.accent) : Colors.textStrong
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                font.weight: segment.active ? Font.DemiBold : Font.Medium
                elide: Text.ElideRight
            }

            MouseArea {
                id: pointer
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.selected(segment.modelData.value)
            }
        }
    }
}
