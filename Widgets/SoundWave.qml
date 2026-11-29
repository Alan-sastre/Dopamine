import QtQuick
import "../Config"

// Ondas de sonido animadas para el reproductor.
Item {
    id: root

    property int bars: 5
    property real level: 0.6
    property bool active: false
    property color barColor: Colors.accent
    property int seed: 0
    property int tick: 0

    readonly property int gap: 3
    readonly property int barWidth: Math.max(2,
        Math.floor((width - gap * (bars - 1)) / Math.max(1, bars)))

    Timer {
        interval: 170
        repeat: true
        running: Colors.animations && root.active
        onTriggered: root.tick++
    }

    Row {
        anchors.centerIn: parent
        spacing: root.gap

        Repeater {
            model: root.bars

            delegate: Rectangle {
                required property int index

                width: root.barWidth
                height: Math.max(3, root.height * root._level(index))
                radius: width / 2
                color: root.barColor
                anchors.verticalCenter: parent.verticalCenter

                Behavior on height { NumberAnimation { duration: 150; easing.type: Easing.OutQuad } }
            }
        }
    }

    function _level(index) {
        if (!Colors.animations || !root.active)
            return 0.2 + 0.6 * Math.abs(Math.sin(index * 1.2)) * (0.4 + 0.6 * root.level)
        const offset = (root.seed % 89) / 89 * Math.PI * 2
        const tempo = 1 + (root.seed % 7) * 0.055
        const wave = 0.22 + 0.78 * Math.abs(
            Math.sin(root.tick * 0.42 * tempo + index * 1.3 + offset))
        return Math.max(0.12, wave * (0.35 + 0.65 * root.level))
    }
}
