import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../../Config"
import "../../Services" as Svc

// Todos los escritorios de un monitor, con el tamaño de miniatura que mejor
// llena el espacio disponible.
Item {
    id: root

    property var monitor: null
    property real maxWidth: 1200
    property real maxHeight: 700

    signal workspaceChosen(string target)
    signal windowChosen(var window)

    readonly property var workspaces: Svc.Workspaces.forMonitor(root.monitor)
    readonly property int spacing: 16
    // Margen para que el recuadro de selección no se corte.
    readonly property int edge: 6
    readonly property int headerHeight: 32
    readonly property real screenWidth: root.monitor
        ? root.monitor.width / root.monitor.scale : 1920
    readonly property real screenHeight: root.monitor
        ? root.monitor.height / root.monitor.scale : 1080
    readonly property real aspect: root.screenHeight / root.screenWidth

    readonly property var fit: {
        const total = Math.max(1, root.workspaces.length)
        let best = { columns: 1, width: 0 }
        // Reparto equilibrado, algo más ancho que alto.
        const ideal = total <= 3 ? total : Math.round(Math.sqrt(total * 1.3))
        for (let columns = 1; columns <= Math.min(6, total); columns++) {
            const rows = Math.ceil(total / columns)
            const byWidth = (root.maxWidth - root.edge * 2
                - root.spacing * (columns - 1)) / columns
            const byHeight = ((root.maxHeight - root.edge * 2 - root.spacing * (rows - 1))
                / rows - root.headerHeight) / root.aspect
            const width = Math.min(400, byWidth, byHeight)
            if (width > best.width + 1 || (columns === ideal && width > best.width * 0.85))
                best = { columns: columns, width: width }
        }
        // Con muchísimos escritorios se desplaza antes que encoger más.
        if (best.width < 190) {
            const columns = Math.max(1, Math.floor((root.maxWidth - root.edge * 2 + root.spacing)
                / (190 + root.spacing)))
            best = { columns: columns, width: 190 }
        }
        return best
    }
    readonly property int columns: root.fit.columns
    readonly property real cardWidth: Math.floor(root.fit.width)
    readonly property real cardHeight: Math.round(root.cardWidth * root.aspect) + root.headerHeight

    readonly property int windowCount: Hyprland.toplevels.values
        .filter(window => root.workspaces.some(ws => ws.id === window.workspace?.id)).length

    property int cursor: 0
    property string dropTarget: ""

    implicitWidth: root.columns * root.cardWidth + (root.columns - 1) * root.spacing + root.edge * 2
    implicitHeight: Math.min(root.maxHeight, cards.height + root.edge * 2)

    Component.onCompleted: root.selectCurrent()

    function selectCurrent() {
        const id = root.monitor?.activeWorkspace?.id
        root.cursor = Math.max(0, root.workspaces.findIndex(ws => ws.id === id))
        root.reveal()
    }

    function move(dx, dy) {
        const next = root.cursor + dx + dy * root.columns
        if (next < 0 || next >= root.workspaces.length) return
        root.cursor = next
        root.reveal()
    }

    function chooseCurrent() {
        const ws = root.workspaces[root.cursor]
        if (ws) root.workspaceChosen(ws.target)
    }

    function reveal() {
        const top = Math.floor(root.cursor / root.columns) * (root.cardHeight + root.spacing)
        if (top < flick.contentY) flick.contentY = top
        else if (top + root.cardHeight + root.edge * 2 > flick.contentY + flick.height)
            flick.contentY = Math.max(0, top + root.cardHeight + root.edge * 2 - flick.height)
    }

    // Escritorio bajo un punto de la capa de arrastre, o null.
    function workspaceAt(position) {
        const point = floatLayer.mapToItem(cards, position.x, position.y)
        for (let i = 0; i < repeater.count; i++) {
            const card = repeater.itemAt(i)
            if (card && point.x >= card.x && point.x < card.x + card.width
                    && point.y >= card.y && point.y < card.y + card.height)
                return card.workspace
        }
        return null
    }

    function dropWindow(window, position) {
        const ws = root.workspaceAt(position)
        root.dropTarget = ""
        if (ws && window.workspace?.id !== ws.id)
            Svc.Workspaces.moveWindow(window, ws.target)
    }

    Flickable {
        id: flick
        anchors.fill: parent
        contentWidth: width
        contentHeight: cards.height + root.edge * 2
        clip: true
        interactive: contentHeight > height
        boundsBehavior: Flickable.StopAtBounds

        Grid {
            id: cards
            x: root.edge
            y: root.edge
            columns: root.columns
            spacing: root.spacing

            Repeater {
                id: repeater
                // Compara por escritorio: un cambio en uno no rehace los demás.
                model: ScriptModel {
                    objectProp: "target"
                    values: root.workspaces
                }

                delegate: WorkspaceCard {
                    required property var modelData
                    required property int index

                    width: root.cardWidth
                    height: root.cardHeight
                    workspace: modelData
                    monitor: root.monitor
                    ratio: root.cardWidth / root.screenWidth
                    selected: index === root.cursor && root.dropTarget === ""
                    dropTarget: root.dropTarget === modelData.target
                    dragLayer: floatLayer
                    onOpened: root.workspaceChosen(modelData.target)
                    onWindowActivated: window => root.windowChosen(window)
                    onWindowDragged: position =>
                        root.dropTarget = root.workspaceAt(position)?.target ?? ""
                    onWindowDropped: (window, position) => root.dropWindow(window, position)
                    onDragCanceled: root.dropTarget = ""
                }
            }
        }
    }

    Item {
        id: floatLayer
        anchors.fill: parent
    }
}
