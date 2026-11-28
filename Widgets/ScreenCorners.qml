import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import "../Config"

// Esquinas redondeadas de la pantalla. Es una capa transparente que solo
// dibuja cuatro recortes; no recibe entrada y no reserva espacio.
PanelWindow {
    id: root

    readonly property int r: Math.max(0, Settings.screenCornerRadius)

    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    visible: Settings.screenCorners && r > 0
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.namespace: "dopamine-corners"

    // Solo las cuatro esquinas capturan eventos; el resto de la pantalla
    // sigue siendo interactiva.
    mask: Region {
        Region { x: 0; y: 0; width: root.r; height: root.r }
        Region { x: root.width - root.r; y: 0; width: root.r; height: root.r }
        Region { x: root.width - root.r; y: root.height - root.r; width: root.r; height: root.r }
        Region { x: 0; y: root.height - root.r; width: root.r; height: root.r }
    }

    component Corner: Shape {
        width: root.r
        height: root.r
        ShapePath {
            fillColor: Colors.bg
            strokeColor: "transparent"
            PathMove { x: 0; y: 0 }
            PathLine { x: root.r; y: 0 }
            PathArc {
                x: 0
                y: root.r
                radiusX: root.r
                radiusY: root.r
                direction: PathArc.Counterclockwise
            }
            PathLine { x: 0; y: 0 }
        }
    }

    Corner { anchors.left: parent.left; anchors.top: parent.top }
    Corner {
        anchors.right: parent.right
        anchors.top: parent.top
        rotation: 90
    }
    Corner {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        rotation: 180
    }
    Corner {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        rotation: 270
    }
}
