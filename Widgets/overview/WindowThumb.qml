import QtQuick
import Quickshell.Wayland
import Quickshell.Widgets
import "../../Config"
import "../../Services" as Svc
import "../controls"

// Miniatura de una ventana en su sitio. Se puede pulsar, arrastrar y cerrar.
Item {
    id: root

    required property var window
    property var monitor: null
    // Píxeles de miniatura por píxel de pantalla.
    property real ratio: 0.2
    // Elemento por encima de todas las tarjetas, para arrastrar sin recortes.
    property Item dragLayer: null

    signal activated()
    signal closeRequested()
    signal dragMoved(point position)
    signal dropped(point position)
    signal dragCanceled()

    readonly property var info: root.window.lastIpcObject
    readonly property bool known: root.info?.at !== undefined
    readonly property point origin: root.known
        ? Svc.Workspaces.originFor(root.info, root.monitor) : Qt.point(0, 0)
    readonly property bool dragging: pointer.dragging
    readonly property bool hovered: hover.hovered && !root.dragging
    readonly property string appName: Svc.Workspaces.appName(root.window)
    readonly property string title: root.window.title || root.appName

    visible: root.known
    x: root.known ? (root.info.at[0] - root.origin.x) * root.ratio : 0
    y: root.known ? (root.info.at[1] - root.origin.y) * root.ratio : 0
    width: root.known ? Math.max(24, root.info.size[0] * root.ratio) : 0
    height: root.known ? Math.max(20, root.info.size[1] * root.ratio) : 0
    // Orden real: pantalla completa, flotantes y, dentro de cada grupo, la
    // usada más recientemente.
    z: root.known ? (root.info.fullscreen ? 2000 : root.info.floating ? 1000 : 0)
        - (root.info.focusHistoryID ?? 0) : 0

    onInfoChanged: if (shot.hasContent) recapture.restart()

    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: root.appName + ": " + root.title
    Accessible.onPressAction: root.activated()
    Keys.onReturnPressed: root.activated()
    Keys.onSpacePressed: root.activated()
    Keys.onDeletePressed: root.closeRequested()

    // Si la ventana se cierra a medio arrastre, el destino no queda marcado.
    Component.onDestruction: if (pointer.dragging) root.dragCanceled()

    HoverHandler { id: hover }

    // La ventana puede seguir redibujándose justo después del cambio.
    Timer {
        id: recapture
        interval: 150
        onTriggered: shot.captureFrame()
    }

    ClippingRectangle {
        id: frame
        parent: root.dragging && root.dragLayer ? root.dragLayer : root
        width: root.width
        height: root.height
        radius: Math.min(Colors.shapeActive, height / 4)
        color: Colors.control
        opacity: root.dragging ? 0.9 : 1

        ScreencopyView {
            id: shot
            anchors.fill: parent
            captureSource: Settings.overviewThumbnails ? root.window.wayland : null
            visible: hasContent
            layer.enabled: true
            layer.smooth: true
            layer.mipmap: true
        }

        // Sin imagen (aún, o por ajuste): icono y título.
        Column {
            visible: !shot.hasContent
            anchors.centerIn: parent
            width: parent.width - 16
            spacing: 6

            IconImage {
                anchors.horizontalCenter: parent.horizontalCenter
                implicitSize: Math.max(16, Math.min(44, frame.height * 0.36))
                source: Svc.Workspaces.iconFor(root.window)
            }

            Text {
                width: parent.width
                visible: frame.height > 76
                text: root.title
                textFormat: Text.PlainText
                horizontalAlignment: Text.AlignHCenter
                color: Colors.textStrong
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                elide: Text.ElideRight
            }
        }

        Rectangle {
            anchors.fill: parent
            color: Colors.accent
            opacity: root.hovered || root.activeFocus ? 0.16 : 0

            Behavior on opacity { NumberAnimation { duration: Colors.animFast } }
        }

        // Etiqueta al pasar el ratón: qué ventana es.
        Rectangle {
            visible: shot.hasContent && (root.hovered || root.activeFocus) && frame.width > 90
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            anchors.margins: 6
            width: Math.min(parent.width - 12, labelRow.implicitWidth + 18)
            height: 28
            radius: Colors.pill(height)
            color: Colors.bgAlt

            Row {
                id: labelRow
                x: 7
                anchors.verticalCenter: parent.verticalCenter
                spacing: 6

                IconImage {
                    anchors.verticalCenter: parent.verticalCenter
                    implicitSize: 16
                    source: Svc.Workspaces.iconFor(root.window)
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(implicitWidth, frame.width - 54)
                    text: root.title
                    textFormat: Text.PlainText
                    color: Colors.readable(Colors.text, Colors.bgAlt)
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    elide: Text.ElideRight
                }
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        visible: root.activeFocus
        radius: frame.radius
        color: "transparent"
        border.width: 2
        border.color: Colors.accent
    }

    MouseArea {
        id: pointer

        property bool dragging: false
        property point start

        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        cursorShape: dragging ? Qt.ClosedHandCursor : Qt.PointingHandCursor
        preventStealing: true

        function layerPoint(mouse) {
            return pointer.mapToItem(root.dragLayer, mouse.x, mouse.y)
        }

        function reset() {
            pointer.dragging = false
            frame.x = 0
            frame.y = 0
        }

        onPressed: mouse => pointer.start = Qt.point(mouse.x, mouse.y)
        onPositionChanged: mouse => {
            if (!(pointer.pressedButtons & Qt.LeftButton) || !root.dragLayer)
                return
            // Umbral: un clic con pulso no es un arrastre.
            if (!pointer.dragging && Math.hypot(mouse.x - pointer.start.x,
                    mouse.y - pointer.start.y) > 10)
                pointer.dragging = true
            if (pointer.dragging) {
                const point = pointer.layerPoint(mouse)
                frame.x = point.x - pointer.start.x
                frame.y = point.y - pointer.start.y
                root.dragMoved(point)
            }
        }
        onReleased: mouse => {
            if (pointer.dragging) {
                const point = pointer.layerPoint(mouse)
                pointer.reset()
                root.dropped(point)
            } else if (pointer.containsMouse || pointer.contains(Qt.point(mouse.x, mouse.y))) {
                if (mouse.button === Qt.MiddleButton) root.closeRequested()
                else root.activated()
            }
        }
        onCanceled: {
            pointer.reset()
            root.dragCanceled()
        }
    }

    ExpressiveButton {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 5
        visible: root.hovered && root.width > 60 && root.height > 44
        activeFocusOnTab: false
        implicitHeight: 28
        icon: "󰅖"
        iconPixelSize: 11
        accessibleName: "Cerrar " + root.appName
        onClicked: root.closeRequested()
    }
}
