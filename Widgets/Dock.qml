import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import "../Config"
import "../Services" as Svc

// Dock, abajo o en un lado: aplicaciones fijadas, abiertas y acceso al lanzador.
// Se calcula a lo largo del dock (`along`), sea horizontal o vertical. Las
// posiciones se calculan sobre el tamaño en reposo; al aumentar, el punto
// bajo el puntero no se mueve, así que el icono señalado nunca cambia solo.
PanelWindow {
    id: root

    readonly property string side: ["left", "right"].includes(Settings.dockPosition)
        ? Settings.dockPosition : "bottom"
    readonly property bool vertical: root.side !== "bottom"
    readonly property real span: root.vertical ? root.height : root.width

    readonly property int gap: Settings.dockGap
    readonly property int padding: Settings.dockPadding
    readonly property int edge: Settings.dockMargin
    readonly property int separatorWidth: root.gap + 9
    // Franja junto al borde para la marca de las abiertas.
    readonly property int markRoom: Settings.dockIndicator === "none" ? 0 : 4
    // Si no caben todos, los iconos se encogen.
    readonly property real iconSize: {
        const icons = Math.max(1, root.keys.filter(key => !key.startsWith("|")).length)
        const separators = root.keys.length - icons
        const room = root.span - 60 - separators * root.separatorWidth
        return Math.max(16, Math.min(Settings.dockSize, room / icons - root.gap))
    }
    readonly property real thickness: root.iconSize + root.padding * 2 + root.markRoom
    readonly property real growth: root.iconSize * Settings.dockGrowth / 100

    // ── Contenido ────────────────────────────────────────────────
    // Una clave por hueco: las que empiezan por «|» son separadores.
    readonly property var keys: {
        const pinned = root.pinnedOrder
        const running = Settings.dockRunning
            ? Svc.Dock.apps.filter(app => !app.pinned).map(app => app.key) : []
        const groups = [pinned, running]
        if (Settings.dockLauncher === "start") groups.unshift([root.launcherKey])
        else if (Settings.dockLauncher !== "hidden") groups.push([root.launcherKey])
        return groups.filter(group => group.length > 0).reduce((all, group, index) =>
            all.concat(index > 0 && Settings.dockSeparators ? ["|" + index] : [], group), [])
    }
    readonly property string launcherKey: "*lanzador"
    readonly property var pinnedOrder: {
        const pinned = Svc.Dock.apps.filter(app => app.pinned).map(app => app.key)
        if (root.dragKey === "" || !pinned.includes(root.dragKey)) return pinned
        const order = pinned.filter(key => key !== root.dragKey)
        order.splice(root.dragIndex, 0, root.dragKey)
        return order
    }

    function restWidth(key) {
        return key.startsWith("|") ? root.separatorWidth : root.iconSize + root.gap
    }

    // ── Posiciones ───────────────────────────────────────────────
    property real pointerAt: 0
    property real boost: pointer.containsMouse && root.menuKey === "" && root.dragKey === ""
        ? 1 : 0
    Behavior on boost {
        NumberAnimation { duration: Colors.animNormal; easing.type: Easing.OutCubic }
    }

    readonly property real restTotal: root.keys.reduce((sum, key) => sum + root.restWidth(key), 0)
    readonly property real restStart: (root.span - root.restTotal) / 2

    readonly property var places: {
        const at = Math.max(root.restStart, Math.min(root.restStart + root.restTotal, root.pointerAt))
        const reach = (root.iconSize + root.gap) * 2.3
        const list = []
        let rest = root.restStart
        let grown = 0
        let fixed = 0
        for (const key of root.keys) {
            const base = root.restWidth(key)
            const distance = Math.abs(at - rest - base / 2)
            const wave = distance < reach ? Math.pow(Math.cos(distance / reach * Math.PI / 2), 2) : 0
            const size = base + (key.startsWith("|") ? 0 : root.growth * wave * root.boost)
            if (at >= rest) fixed = grown + Math.min(1, (at - rest) / base) * size
            list.push({ key: key, start: grown, length: size, center: rest + base / 2 })
            rest += base
            grown += size
        }
        const result = ({ start: at - fixed, length: grown, byKey: ({}) })
        for (const place of list) {
            place.start += result.start
            result.byKey[place.key] = place
        }
        return result
    }

    function keyAt(at) {
        let limit = root.restStart
        for (const key of root.keys) {
            limit += root.restWidth(key)
            if (at < limit) return key
        }
        return root.keys[root.keys.length - 1]
    }

    readonly property string hoveredKey: pointer.containsMouse && root.dragKey === ""
        ? root.keyAt(root.pointerAt) : ""

    // ── Arrastre de las fijadas ──────────────────────────────────
    property string dragKey: ""
    property int dragIndex: 0

    // ── Menú ─────────────────────────────────────────────────────
    property string menuKey: ""
    readonly property var menuApp: root.menuKey === "" ? null : Svc.Dock.find(root.menuKey)
    onMenuAppChanged: if (!root.menuApp) root.menuKey = ""

    function labelFor(key) {
        return key.startsWith("|") ? "" : key === root.launcherKey ? "Todas las aplicaciones"
            : Svc.Dock.find(key)?.name ?? ""
    }

    function trigger(key) {
        if (key === root.launcherKey) Svc.UI.toggleLauncher()
        else if (!key.startsWith("|")) Svc.Dock.activate(key)
    }

    // ── Visibilidad ──────────────────────────────────────────────
    property bool revealed: true
    readonly property bool wanted: !Settings.dockAutohide || pointer.containsMouse
        || root.menuKey !== "" || root.dragKey !== ""
        // Con su página de ajustes abierta se queda a la vista.
        || (Svc.UI.settingsOpen && Svc.UI.settingsPage === "dock")
    onWantedChanged: if (root.wanted) root.revealed = true

    Timer {
        interval: 450
        running: root.revealed && !root.wanted
        onTriggered: root.revealed = false
    }

    // Espera a los ajustes: Hyprland no suelta el sitio reservado si la ventana
    // nace reservándolo y pasa a 0 mientras aparece.
    visible: Settings.ready && Settings.dockEnabled && root.keys.length > 0
    anchors {
        left: root.side !== "right"
        right: root.side !== "left"
        top: root.vertical
        bottom: true
    }
    // Sitio para el nombre y el menú; solo recibe clics lo que se ve. Se mide
    // con los iconos sin encoger, porque encogerlos depende de la ventana.
    readonly property real largest: Settings.dockSize + root.padding * 2 + root.markRoom + root.edge
    readonly property real largestGrowth: Settings.dockSize * Settings.dockGrowth / 100
    implicitWidth: root.largest + root.largestGrowth + 300
    implicitHeight: root.largest + Math.max(210, root.largestGrowth + 50)
    exclusiveZone: Settings.dockAutohide ? 0 : root.thickness + root.edge
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: root.menuKey !== ""
        ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    WlrLayershell.namespace: "dopamine-dock"
    mask: Region {
        Region { item: pointer }
        Region { item: root.menuKey !== "" ? menu : null }
    }

    HyprlandFocusGrab {
        windows: [root]
        active: root.menuKey !== ""
        onCleared: root.menuKey = ""
    }

    // Coloca un globo (nombre o menú) junto al dock, centrado en `at`.
    function bubbleX(width, at, distance) {
        return root.side === "left" ? root.edge + root.thickness + distance
            : root.side === "right" ? root.width - root.edge - root.thickness - distance - width
            : Math.max(8, Math.min(root.width - width - 8, at - width / 2))
    }

    function bubbleY(height, at, distance) {
        return root.vertical ? Math.max(8, Math.min(root.height - height - 8, at - height / 2))
            : root.height - root.edge - root.thickness - distance - height
    }

    Item {
        id: body
        readonly property real hidden: root.revealed ? 0 : root.thickness + root.edge
        width: parent.width
        height: parent.height
        x: root.side === "left" ? -hidden : root.side === "right" ? hidden : 0
        y: root.vertical ? 0 : hidden
        Behavior on x {
            NumberAnimation { duration: Colors.animNormal; easing.type: Easing.OutCubic }
        }
        Behavior on y {
            NumberAnimation { duration: Colors.animNormal; easing.type: Easing.OutCubic }
        }

        Rectangle {
            id: panel
            readonly property real start: root.places.start - root.padding
            readonly property real length: root.places.length + root.padding * 2
            x: root.side === "left" ? root.edge
                : root.side === "right" ? parent.width - width - root.edge : start
            y: root.vertical ? start : parent.height - height - root.edge
            width: root.vertical ? root.thickness : length
            height: root.vertical ? length : root.thickness
            radius: Math.min(Settings.dockRadius, root.thickness / 2)
            color: Qt.rgba(Colors.bgAlt.r, Colors.bgAlt.g, Colors.bgAlt.b, Settings.dockOpacity)
            border.width: Settings.dockBorder ? 1 : 0
            border.color: Colors.border
        }

        Repeater {
            model: ScriptModel { values: root.keys }

            delegate: DockItem {
                required property string modelData
                readonly property var place: root.places.byKey[modelData] ?? null
                readonly property real length: place?.length ?? 0
                readonly property real start: dragging ? root.pointerAt - length / 2
                    : place?.start ?? 0

                key: modelData
                app: Svc.Dock.find(modelData)
                launcher: modelData === root.launcherKey
                label: root.labelFor(modelData)
                side: root.side
                inset: root.padding
                markRoom: root.markRoom
                iconSize: Math.max(0, length - root.gap)
                largestIcon: root.iconSize + root.growth
                hovered: root.hoveredKey === modelData
                pressed: hovered && pointer.pressed
                dragging: root.dragKey === modelData
                settling: root.dragKey !== "" && !dragging
                width: root.vertical ? panel.width : length
                height: root.vertical ? length : panel.height
                x: root.vertical ? panel.x : start
                y: root.vertical ? start : panel.y
                onActivated: root.trigger(modelData)
            }
        }

        // Nombre de la aplicación señalada.
        Rectangle {
            readonly property var place: root.places.byKey[root.hoveredKey] ?? null
            readonly property real center: place ? place.start + place.length / 2 : 0
            readonly property real distance: 8 + root.growth * root.boost
            visible: Settings.dockLabels && root.menuKey === "" && name.text !== ""
            x: root.bubbleX(width, center, distance)
            y: root.bubbleY(height, center, distance)
            width: name.width + 24
            height: 28
            radius: Colors.pill(height)
            color: Colors.sheet
            border.width: 1
            border.color: Colors.border

            Text {
                id: name
                anchors.centerIn: parent
                width: Math.min(implicitWidth, 250)
                text: root.labelFor(root.hoveredKey)
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: Colors.text
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                font.weight: Font.Medium
            }
        }

        DockMenu {
            id: menu
            readonly property real center: root.places.byKey[root.menuKey]?.center ?? 0
            visible: root.menuKey !== ""
            app: root.menuApp
            x: root.bubbleX(width, center, 8)
            y: root.bubbleY(height, center, 8)
            onClosed: root.menuKey = ""
        }
    }

    MouseArea {
        id: pointer
        property real pressAt: 0

        // Llega hasta el borde de la pantalla; escondido queda una franja.
        readonly property real reach: root.revealed
            ? root.thickness + root.edge + root.growth * root.boost : 3
        x: root.side === "left" ? 0 : root.side === "right" ? parent.width - width : panel.start
        y: root.vertical ? panel.start : parent.height - height
        width: root.vertical ? reach : panel.length
        height: root.vertical ? panel.length : reach

        function along(mouseX, mouseY) {
            return root.vertical ? pointer.y + mouseY : pointer.x + mouseX
        }

        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: root.dragKey !== "" ? Qt.ClosedHandCursor : Qt.PointingHandCursor

        onEntered: root.pointerAt = pointer.along(mouseX, mouseY)
        onPositionChanged: mouse => {
            root.pointerAt = pointer.along(mouse.x, mouse.y)
            if (!(mouse.buttons & Qt.LeftButton) || root.menuKey !== "") return
            if (root.dragKey === "" && Math.abs(root.pointerAt - pressAt) > 8) {
                const key = root.keyAt(pressAt)
                const index = root.pinnedOrder.indexOf(key)
                if (index < 0) return
                root.dragIndex = index
                root.dragKey = key
            }
            if (root.dragKey !== "") {
                // Las fijadas pueden tener delante el botón del lanzador.
                const first = root.keys.slice(0, root.keys.indexOf(root.pinnedOrder[0]))
                    .reduce((sum, key) => sum + root.restWidth(key), root.restStart)
                const slot = Math.floor((root.pointerAt - first) / (root.iconSize + root.gap))
                root.dragIndex = Math.max(0, Math.min(root.pinnedOrder.length - 1, slot))
            }
        }
        onPressed: mouse => {
            root.pointerAt = pointer.along(mouse.x, mouse.y)
            pressAt = root.pointerAt
        }
        onClicked: mouse => {
            if (root.dragKey !== "") return
            const key = root.keyAt(root.pointerAt)
            if (root.menuKey !== "") {
                root.menuKey = ""
            } else if (mouse.button === Qt.RightButton) {
                if (Svc.Dock.find(key)) root.menuKey = key
            } else if (root.keyAt(pressAt) === key) {
                root.trigger(key)
            }
        }
        onReleased: {
            if (root.dragKey === "") return
            const order = root.pinnedOrder
            // Primero se guarda: así el icono no vuelve un instante a su sitio.
            Svc.Dock.reorder(order)
            Qt.callLater(() => root.dragKey = "")
        }
        onCanceled: root.dragKey = ""
    }
}
