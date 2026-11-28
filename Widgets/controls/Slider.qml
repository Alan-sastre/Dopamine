import QtQuick
import "../../Config"

// Slider horizontal con valor numérico. El valor se mantiene enlazado
// desde fuera; al arrastrar se emite `moved`.
Item {
    id: root

    property real from: 0
    property real to: 100
    property real value: 0
    property real step: 1
    property int decimals: 0
    property string suffix: ""
    property bool enabled: true

    signal moved(real value)

    implicitWidth:  240
    implicitHeight: 30
    opacity: enabled ? 1 : 0.45

    readonly property real ratio: root.to > root.from
        ? Math.max(0, Math.min(1, (root.value - root.from) / (root.to - root.from)))
        : 0

    Rectangle {
        id: track
        x: 0
        width: parent.width - valueText.width - 10
        height: 4
        radius: 2
        anchors.verticalCenter: parent.verticalCenter
        color: Colors.surface

        Rectangle {
            width:  track.width * root.ratio
            height: parent.height
            radius: parent.radius
            color:  Colors.accent

            Behavior on width { NumberAnimation { duration: Colors.animFast } }
        }

        Rectangle {
            width:  10
            height: 10
            radius: 5
            y: -3
            x: Math.max(-width / 2, Math.min(track.width - width / 2,
                track.width * root.ratio - width / 2))
            color: Colors.accent
            visible: pointer.containsMouse || pointer.pressed

            Behavior on x { NumberAnimation { duration: Colors.animFast } }
        }
    }

    Text {
        id: valueText
        width: 56
        anchors {
            right: parent.right
            verticalCenter: parent.verticalCenter
        }
        text: root.value.toFixed(root.decimals) + root.suffix
        horizontalAlignment: Text.AlignRight
        color: Colors.text
        font.family: Colors.fontFamily
        font.pixelSize: Colors.fontSizeSm
    }

    MouseArea {
        id: pointer
        x: 0
        width: track.width
        height: parent.height
        anchors.verticalCenter: parent.verticalCenter
        enabled: root.enabled
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        function updateFromX(x) {
            const ratio = Math.max(0, Math.min(1, x / width))
            let next = root.from + ratio * (root.to - root.from)
            if (root.step > 0)
                next = Math.round(next / root.step) * root.step
            next = Math.max(root.from, Math.min(root.to, next))
            next = Math.round(next * 1000) / 1000
            root.moved(next)
        }

        onPressed: mouse => updateFromX(mouse.x)
        onPositionChanged: mouse => {
            if (pressed) updateFromX(mouse.x)
        }
    }
}
