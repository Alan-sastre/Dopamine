import QtQuick
import QtQuick.Shapes
import "../Config"

// Un dibujo sobre la captura: flecha, recuadro, texto o bloque que tapa.
Item {
    id: root

    // { kind, x0, y0, x1, y1, color, text }, en coordenadas del monitor.
    property var mark: null
    readonly property string kind: root.mark?.kind ?? ""
    readonly property color ink: root.mark?.color ?? "transparent"
    readonly property real startX: Math.min(root.mark?.x0 ?? 0, root.mark?.x1 ?? 0)
    readonly property real startY: Math.min(root.mark?.y0 ?? 0, root.mark?.y1 ?? 0)
    readonly property real wide: Math.abs((root.mark?.x1 ?? 0) - (root.mark?.x0 ?? 0))
    readonly property real tall: Math.abs((root.mark?.y1 ?? 0) - (root.mark?.y0 ?? 0))

    Rectangle {
        visible: root.kind === "box"
        x: root.startX
        y: root.startY
        width: root.wide
        height: root.tall
        radius: 4
        color: "transparent"
        border.width: 4
        border.color: root.ink
    }

    // Opaco a propósito: un desenfoque o un pixelado se pueden deshacer.
    Rectangle {
        visible: root.kind === "hide"
        x: root.startX
        y: root.startY
        width: root.wide
        height: root.tall
        color: "#16161a"
    }

    Text {
        visible: root.kind === "text"
        x: root.startX
        y: root.startY
        text: root.mark?.text ?? ""
        textFormat: Text.PlainText
        color: root.ink
        style: Text.Outline
        styleColor: Colors.inkOn(root.ink)
        font.family: Colors.fontUi
        font.pixelSize: 24
        font.weight: Font.Bold
    }

    Shape {
        id: arrow
        visible: root.kind === "arrow"
        preferredRendererType: Shape.CurveRenderer

        readonly property real endX: root.mark?.x1 ?? 0
        readonly property real endY: root.mark?.y1 ?? 0
        readonly property real angle: Math.atan2(endY - (root.mark?.y0 ?? 0),
            endX - (root.mark?.x0 ?? 0))
        // En flechas cortas la punta no puede ser más larga que la flecha.
        readonly property real head: Math.min(22, Math.hypot(root.wide, root.tall))

        ShapePath {
            strokeColor: root.ink
            strokeWidth: 5
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            startX: root.mark?.x0 ?? 0
            startY: root.mark?.y0 ?? 0
            PathLine {
                x: arrow.endX - Math.cos(arrow.angle) * arrow.head * 0.7
                y: arrow.endY - Math.sin(arrow.angle) * arrow.head * 0.7
            }
        }

        ShapePath {
            strokeColor: "transparent"
            fillColor: root.ink
            startX: arrow.endX
            startY: arrow.endY
            PathLine {
                x: arrow.endX - Math.cos(arrow.angle - 0.48) * arrow.head
                y: arrow.endY - Math.sin(arrow.angle - 0.48) * arrow.head
            }
            PathLine {
                x: arrow.endX - Math.cos(arrow.angle + 0.48) * arrow.head
                y: arrow.endY - Math.sin(arrow.angle + 0.48) * arrow.head
            }
        }
    }
}
