import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../../Config"
import "../../Services" as Svc

// Un escritorio en miniatura con sus ventanas.
Item {
    id: root

    required property var workspace
    property var monitor: null
    property bool selected: false
    property bool dropTarget: false
    property Item dragLayer: null
    property real ratio: 0.2

    signal opened()
    signal windowActivated(var window)
    signal windowDragged(point position)
    signal windowDropped(var window, point position)
    signal dragCanceled()

    readonly property int headerHeight: 32
    readonly property bool current: root.monitor?.activeWorkspace?.id === root.workspace.id
    readonly property var windows: Hyprland.toplevels.values
        .filter(window => window.workspace?.id === root.workspace.id)

    Accessible.role: Accessible.ListItem
    Accessible.name: "Escritorio " + root.workspace.label + ", "
        + (root.windows.length === 1 ? "1 ventana" : root.windows.length + " ventanas")
    Accessible.selected: root.selected
    Accessible.onPressAction: root.opened()

    Rectangle {
        id: tag
        x: 2
        width: Math.min(root.width - 4, Math.max(34, tagLabel.implicitWidth + 22))
        height: 25
        radius: root.current ? Math.min(Colors.shapeActive, height / 2) : Colors.pill(height)
        color: root.current ? Colors.accent : "transparent"

        Text {
            id: tagLabel
            anchors.centerIn: parent
            width: Math.min(implicitWidth, parent.width - 12)
            text: root.workspace.label
            color: root.current ? Colors.inkOn(Colors.accent)
                : root.windows.length > 0 ? Colors.textStrong : Colors.textOnCard
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeSm
            font.weight: Font.DemiBold
            elide: Text.ElideRight
        }
    }

    Rectangle {
        id: desk
        y: root.headerHeight
        width: root.width
        height: root.height - y
        radius: Math.min(Colors.shapeCard, height / 4)
        color: root.dropTarget
            ? Qt.tint(Colors.card, Qt.rgba(Colors.accent.r, Colors.accent.g, Colors.accent.b, 0.3))
            : deskMouse.containsMouse ? Colors.control : Colors.card

        Behavior on color { ColorAnimation { duration: Colors.animFast } }

        MouseArea {
            id: deskMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.opened()
        }

        Text {
            anchors.centerIn: parent
            visible: root.windows.length === 0
            text: root.dropTarget ? "Soltar aquí" : "Vacío"
            color: root.dropTarget ? Colors.textStrong : Colors.textOnCard
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeXs
        }

        // Una ventana puede sobresalir de su monitor.
        Item {
            anchors.fill: parent
            clip: true

            Repeater {
                model: ScriptModel { values: root.windows }

                delegate: WindowThumb {
                    required property var modelData
                    window: modelData
                    ratio: root.ratio
                    monitor: root.monitor
                    dragLayer: root.dragLayer
                    onActivated: root.windowActivated(modelData)
                    onCloseRequested: Svc.Workspaces.closeWindow(modelData)
                    onDragMoved: position => root.windowDragged(position)
                    onDropped: position => root.windowDropped(modelData, position)
                    onDragCanceled: root.dragCanceled()
                }
            }
        }

        // Selección de teclado, o destino de lo que se arrastra.
        Rectangle {
            anchors.fill: parent
            anchors.margins: -4
            visible: root.selected || root.dropTarget
            radius: parent.radius > 0 ? parent.radius + 4 : 0
            color: "transparent"
            border.width: 2
            border.color: Colors.accent
        }
    }
}
