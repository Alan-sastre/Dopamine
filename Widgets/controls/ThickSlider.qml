import QtQuick
import "../../Config"

// Slider grueso con el icono dentro del relleno y un tirador fino.
// Con `interactive` a false sirve de indicador (OSD).
Item {
    id: root

    property real value: 0
    property string icon: ""
    property string valueText: ""
    property string accessibleName: ""
    property color fill: Colors.accent
    property color track: Colors.card
    property bool interactive: true
    property bool iconClickable: false
    property real keyStep: 0.05
    property int iconPixelSize: 18
    signal moved(real value)
    signal iconClicked()

    readonly property real ratio: Math.max(0, Math.min(1, root.value))
    readonly property bool usable: root.enabled && root.interactive
    readonly property int gap: 5
    readonly property int handleWidth: 4
    readonly property real handleX: root.ratio * (root.width - root.handleWidth)
    readonly property real outer: Math.min(Colors.shapeActive + 1, height / 2)
    readonly property real inner: Math.min(4, root.outer)
    // El icono y el valor cambian de lado cuando el relleno no los cubre.
    readonly property bool iconCovered: root.handleX - root.gap >= 40
    readonly property bool valueCovered: root.handleX - root.gap
        > valueLabel.x + valueLabel.width / 2

    implicitHeight: 42
    height: implicitHeight
    opacity: root.enabled ? 1 : 0.5

    activeFocusOnTab: root.usable
    Accessible.role: Accessible.Slider
    Accessible.name: root.accessibleName
    Keys.onLeftPressed: if (root.usable) root.moved(Math.max(0, root.ratio - root.keyStep))
    Keys.onRightPressed: if (root.usable) root.moved(Math.min(1, root.ratio + root.keyStep))

    Rectangle {
        id: filled
        width: Math.max(0, root.handleX - root.gap)
        height: parent.height
        visible: width > 1
        color: root.fill
        topLeftRadius: Math.min(root.outer, width / 2)
        bottomLeftRadius: topLeftRadius
        topRightRadius: Math.min(root.inner, width / 2)
        bottomRightRadius: topRightRadius

        Behavior on color { ColorAnimation { duration: Colors.animFast } }
    }

    Rectangle {
        id: rest
        x: root.handleX + root.handleWidth + root.gap
        width: Math.max(0, root.width - x)
        height: parent.height
        visible: width > 1
        color: root.track
        topRightRadius: Math.min(root.outer, width / 2)
        bottomRightRadius: topRightRadius
        topLeftRadius: Math.min(root.inner, width / 2)
        bottomLeftRadius: topLeftRadius
    }

    Rectangle {
        x: root.handleX
        anchors.verticalCenter: parent.verticalCenter
        width: root.handleWidth
        height: root.height + (drag.pressed ? 8 : 0)
        radius: 2
        color: root.activeFocus ? Colors.textStrong : root.fill

        Behavior on height {
            NumberAnimation {
                duration: Colors.animShape
                easing.type: Easing.OutBack
                easing.overshoot: Colors.overshoot
            }
        }
    }

    Text {
        id: valueLabel
        visible: root.valueText !== ""
        anchors.right: parent.right
        anchors.rightMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        text: root.valueText
        color: root.valueCovered ? Colors.inkOn(root.fill) : Colors.textStrong
        font.family: Colors.fontUi
        font.pixelSize: Colors.fontSizeXs
        font.weight: Font.DemiBold
        font.features: { "tnum": 1 }
    }

    MouseArea {
        id: drag
        anchors.fill: parent
        enabled: root.usable
        cursorShape: root.usable ? Qt.PointingHandCursor : Qt.ArrowCursor
        function setAt(x) { root.moved(Math.max(0, Math.min(1, x / width))) }
        onPressed: mouse => setAt(mouse.x)
        onPositionChanged: mouse => { if (pressed) setAt(mouse.x) }
    }

    Text {
        x: root.iconCovered ? 13 : root.handleX + root.handleWidth + root.gap + 11
        anchors.verticalCenter: parent.verticalCenter
        text: root.icon
        color: root.iconCovered ? Colors.inkOn(root.fill) : Colors.textStrong
        font.family: Colors.iconFont
        font.pixelSize: root.iconPixelSize

        MouseArea {
            anchors.fill: parent
            anchors.margins: -9
            enabled: root.usable && root.iconClickable
            cursorShape: Qt.PointingHandCursor
            onClicked: root.iconClicked()
        }
    }
}
