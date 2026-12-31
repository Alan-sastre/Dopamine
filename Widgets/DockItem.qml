import QtQuick
import QtQuick.Window
import "../Config"
import "../Services" as Svc

// Un hueco del dock: aplicación, botón del lanzador o separador.
Item {
    id: root

    property string key: ""
    property var app: null
    property bool launcher: false
    property string label: ""
    // Borde de la pantalla donde está el dock: "bottom", "left" o "right".
    property string side: "bottom"
    // Margen interior y franja de la marca, del lado de ese borde.
    property int inset: 8
    property int markRoom: 4
    property real iconSize: 48
    property real largestIcon: 70
    property bool hovered: false
    property bool pressed: false
    property bool dragging: false
    // Se aparta mientras se arrastra otro icono.
    property bool settling: false
    signal activated()

    readonly property bool vertical: root.side !== "bottom"
    readonly property bool line: Settings.dockIndicator === "line"
    readonly property bool separator: root.key.startsWith("|")
    readonly property int windowCount: root.app?.windows.length ?? 0
    readonly property bool active: root.app !== null && Svc.Dock.activeKey === root.key
    readonly property bool launching: Svc.Dock.launching === root.key

    z: root.dragging ? 1 : 0
    Accessible.role: root.separator ? Accessible.Separator : Accessible.Button
    Accessible.name: root.label
    Accessible.onPressAction: if (!root.separator) root.activated()

    Behavior on x {
        enabled: root.settling && !root.vertical
        NumberAnimation { duration: Colors.animNormal; easing.type: Easing.OutCubic }
    }
    Behavior on y {
        enabled: root.settling && root.vertical
        NumberAnimation { duration: Colors.animNormal; easing.type: Easing.OutCubic }
    }

    // Posición de algo de tamaño `size` a `distance` del borde de la pantalla.
    function fromEdge(size, distance) {
        return root.side === "left" ? distance
            : (root.vertical ? root.width : root.height) - size - distance
    }

    Rectangle {
        visible: root.separator
        anchors.centerIn: parent
        width: root.vertical ? parent.width * 0.5 : 1
        height: root.vertical ? 1 : parent.height * 0.5
        color: Colors.border
    }

    Item {
        id: tile
        visible: !root.separator
        width: root.iconSize
        height: root.iconSize
        x: root.vertical ? root.fromEdge(width, root.inset + root.markRoom) : (root.width - width) / 2
        y: root.vertical ? (root.height - height) / 2 : root.fromEdge(height, root.inset + root.markRoom)
        scale: root.pressed && !root.dragging ? 0.92 : 1
        Behavior on scale { NumberAnimation { duration: Colors.animFast } }

        Image {
            anchors.fill: parent
            visible: !root.launcher
            source: root.app?.icon ?? ""
            sourceSize: Qt.size(Math.ceil(root.largestIcon * Screen.devicePixelRatio),
                Math.ceil(root.largestIcon * Screen.devicePixelRatio))
            asynchronous: true
            smooth: true
            mipmap: true

            SequentialAnimation on opacity {
                running: root.launching && Colors.animations
                loops: Animation.Infinite
                alwaysRunToEnd: true
                NumberAnimation { to: 0.45; duration: 450; easing.type: Easing.InOutSine }
                NumberAnimation { to: 1; duration: 450; easing.type: Easing.InOutSine }
            }
        }

        Rectangle {
            anchors.fill: parent
            anchors.margins: parent.width * 0.06
            visible: root.launcher
            radius: width * 0.28
            color: root.hovered ? Colors.control : Colors.card
            Behavior on color { ColorAnimation { duration: Colors.animFast } }

            Text {
                anchors.centerIn: parent
                text: "󰀻"
                color: Colors.textStrong
                font.family: Colors.iconFont
                font.pixelSize: parent.width * 0.55
            }
        }
    }

    // Marca de abierta: un punto por ventana, hasta cuatro, o una línea. Se
    // alarga en la aplicación que se está usando.
    Grid {
        id: mark
        visible: root.markRoom > 0
        columns: root.vertical ? 1 : 4
        spacing: 3
        x: root.vertical ? root.fromEdge(width, root.inset / 2) : (root.width - width) / 2
        y: root.vertical ? (root.height - height) / 2 : root.fromEdge(height, root.inset / 2)

        Repeater {
            model: root.line ? Math.min(1, root.windowCount) : Math.min(4, root.windowCount)

            Rectangle {
                required property int index
                property real length: root.line ? (root.active ? 24 : 12)
                    : root.active && index === 0 ? 14 : 4
                width: root.vertical ? thick : length
                height: root.vertical ? length : thick
                readonly property int thick: root.line ? 3 : 4
                radius: thick / 2
                color: root.active ? Colors.accent : Colors.textOnCard
                Behavior on length { NumberAnimation { duration: Colors.animNormal } }
            }
        }
    }
}
