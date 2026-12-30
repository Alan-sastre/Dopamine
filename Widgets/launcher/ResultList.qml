import QtQuick
import "../../Config"
import "../controls"

// Lista de resultados de una sección del lanzador. El teclado lo lleva el
// buscador, que llama a `move`; la selección sigue también al ratón.
ListView {
    id: root

    // Cada fila: { icon, title, detail, aside } y, opcional, `image`: la ruta
    // de una miniatura que sustituye al icono.
    property var rows: []
    property int cursor: 0
    // Con alguna miniatura, todos los iconos ocupan su ancho y los textos
    // quedan alineados.
    readonly property bool pictured: rows.some(row => (row.image ?? "") !== "")
    signal chosen(int index)

    readonly property PointerGuard guard: PointerGuard {}

    function move(delta) {
        root.cursor = Math.max(0, Math.min(root.rows.length - 1, root.cursor + delta))
        root.positionViewAtIndex(root.cursor, ListView.Contain)
    }

    onRowsChanged: {
        root.cursor = 0
        root.positionViewAtBeginning()
    }

    clip: true
    spacing: 2
    model: root.rows
    boundsBehavior: Flickable.StopAtBounds

    delegate: Rectangle {
        id: entry
        required property var modelData
        required property int index

        readonly property bool selected: index === root.cursor
        readonly property color ink: selected
            ? Colors.inkOn(Colors.accent) : Colors.textStrong
        readonly property color softInk: selected ? ink : Colors.textOnCard
        readonly property bool pictured: (modelData.image ?? "") !== ""

        width: root.width
        height: Math.max(pictured ? 56 : 48, labels.implicitHeight + 14)
        radius: selected ? Colors.shapeActive : Colors.shapeCard
        color: selected ? Colors.accent : "transparent"

        Accessible.role: Accessible.ListItem
        Accessible.name: modelData.title
        Accessible.selected: selected
        Accessible.onPressAction: root.chosen(index)

        Behavior on color { ColorAnimation { duration: Colors.animFast } }

        Thumbnail {
            id: thumbnail
            visible: entry.pictured
            x: 14
            anchors.verticalCenter: parent.verticalCenter
            source: entry.modelData.image ?? ""
        }

        Text {
            id: glyph
            visible: !entry.pictured
            x: 14
            width: root.pictured ? thumbnail.width : 24
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignHCenter
            text: entry.modelData.icon
            color: entry.selected ? entry.ink : Colors.accent
            font.family: Colors.iconFont
            font.pixelSize: 20
        }

        Column {
            id: labels
            anchors.left: glyph.right
            anchors.leftMargin: 12
            anchors.right: aside.left
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter

            Text {
                width: parent.width
                text: entry.modelData.title
                textFormat: Text.PlainText
                maximumLineCount: 1
                color: entry.ink
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeMd
                font.weight: Font.Medium
                elide: Text.ElideRight
            }

            Text {
                width: parent.width
                visible: text !== ""
                text: entry.modelData.detail
                textFormat: Text.PlainText
                maximumLineCount: 1
                color: entry.softInk
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                elide: Text.ElideMiddle
            }
        }

        Text {
            id: aside
            anchors.right: parent.right
            anchors.rightMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            text: entry.modelData.aside
            color: entry.softInk
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeXs
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onPositionChanged: mouse => {
                if (root.guard.moved(mapToItem(null, mouse.x, mouse.y)))
                    root.cursor = entry.index
            }
            onClicked: root.chosen(entry.index)
        }
    }
}
