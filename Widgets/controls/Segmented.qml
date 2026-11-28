import QtQuick
import "../../Config"

// Selector de opciones tipo “segmented control”.
Item {
    id: root

    property var options: []
    property string current: ""
    signal selected(string value)

    implicitWidth:  segmentRow.implicitWidth
    implicitHeight: 30

    Row {
        id: segmentRow
        anchors.fill: parent
        spacing: 4

        Repeater {
            model: root.options

            delegate: Rectangle {
                required property var modelData

                width:  Math.max(38, segmentLabel.implicitWidth + 20)
                height: 30
                radius: Colors.radiusSm
                color: root.current === modelData.value
                    ? Colors.accent
                    : segmentMouse.containsMouse ? Colors.overlay : Colors.surface
                border.width: 1
                border.color: root.current === modelData.value ? Colors.accent : Colors.border

                Behavior on color { ColorAnimation { duration: Colors.animFast } }

                Text {
                    id: segmentLabel
                    anchors.centerIn: parent
                    text:           modelData.label
                    font.family:    Colors.fontUi
                    font.pixelSize: Colors.fontSizeSm
                    color: root.current === modelData.value ? Colors.bg : Colors.textMuted
                }

                MouseArea {
                    id: segmentMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.selected(modelData.value)
                }
            }
        }
    }
}
