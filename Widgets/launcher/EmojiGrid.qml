import QtQuick
import "../../Config"
import "../../Services" as Svc
import "../controls"

// Sección «Emojis» del lanzador: cuadrícula que se recorre con las flechas.
Item {
    id: root

    property string query: ""
    readonly property var results: Svc.Emojis.ready ? Svc.Emojis.search(root.query) : []
    property int cursor: 0
    readonly property var current: root.results[root.cursor] ?? null
    readonly property string summary: root.current
        ? root.current.name + "  ·  ↵ copiar  ·  ⇥ sección" : "⇥ sección  ·  esc cerrar"

    readonly property PointerGuard guard: PointerGuard {}

    function move(horizontal, vertical) {
        const target = root.cursor + horizontal + vertical * grid.columns
        // Desde la penúltima fila, bajar a un hueco lleva al último.
        const wanted = vertical > 0 && target >= root.results.length
            && Math.floor(root.cursor / grid.columns)
                < Math.floor((root.results.length - 1) / grid.columns)
            ? root.results.length - 1 : target
        if (wanted < 0 || wanted >= root.results.length) return
        root.cursor = wanted
        grid.positionViewAtIndex(wanted, GridView.Contain)
    }

    function accept() {
        if (!root.current) return
        Svc.Emojis.copy(root.current)
        Svc.UI.closeLauncher()
    }

    onResultsChanged: {
        root.cursor = 0
        grid.positionViewAtBeginning()
    }
    Component.onCompleted: Svc.Emojis.load()

    GridView {
        id: grid
        readonly property int columns: Math.max(1, Math.floor(root.width / 46))

        anchors.fill: parent
        clip: true
        model: root.results
        cellWidth: Math.floor(width / columns)
        cellHeight: 46
        boundsBehavior: Flickable.StopAtBounds

        delegate: Item {
            id: cell
            required property var modelData
            required property int index

            width: grid.cellWidth
            height: grid.cellHeight
            Accessible.role: Accessible.Button
            Accessible.name: modelData.name
            Accessible.selected: index === root.cursor
            Accessible.onPressAction: pointer.choose()

            Rectangle {
                anchors.centerIn: parent
                width: 42
                height: 42
                radius: Math.min(Colors.shapeActive, height / 2)
                color: cell.index === root.cursor ? Colors.accent : "transparent"
                Behavior on color { ColorAnimation { duration: Colors.animFast } }
            }

            Text {
                anchors.centerIn: parent
                text: cell.modelData.text
                textFormat: Text.PlainText
                color: Colors.textStrong
                font.family: "Noto Color Emoji"
                font.pixelSize: 24
            }

            MouseArea {
                id: pointer
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onPositionChanged: mouse => {
                    if (root.guard.moved(mapToItem(null, mouse.x, mouse.y)))
                        root.cursor = cell.index
                }
                onClicked: choose()

                function choose() {
                    root.cursor = cell.index
                    root.accept()
                }
            }
        }
    }

    EmptyState {
        anchors.centerIn: parent
        width: parent.width
        visible: Svc.Emojis.ready && root.results.length === 0
        icon: "󰞅"
        title: "Sin resultados"
        hint: "Prueba con otra palabra, en español o en inglés."
    }
}
