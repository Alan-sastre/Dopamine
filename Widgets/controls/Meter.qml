import QtQuick
import "../../Config"

// Barra de nivel gruesa, partida entre lo usado y lo libre.
Item {
    id: root

    property real ratio: 0
    property color fill: Colors.accent
    property color track: Colors.control

    readonly property real level: Math.max(0, Math.min(1, root.ratio))
    readonly property int gap: 3

    implicitHeight: 8
    height: implicitHeight

    Rectangle {
        id: used
        width: root.level <= 0 ? 0 : Math.max(height, root.width * root.level)
        height: parent.height
        radius: Colors.pill(height)
        color: root.fill

        Behavior on width {
            NumberAnimation { duration: Colors.animNormal; easing.type: Easing.OutCubic }
        }
    }

    Rectangle {
        x: used.width > 0 ? used.width + root.gap : 0
        width: Math.max(0, root.width - x)
        height: parent.height
        radius: Colors.pill(Math.min(width, height))
        color: root.track
    }
}
