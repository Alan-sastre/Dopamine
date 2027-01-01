pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.SystemTray
import "../Config"

// Iconos de la bandeja del sistema: su orden y las acciones sobre la
// aplicación que hay detrás de cada uno.
Scope {
    id: root

    readonly property var savedOrder: String(Settings.trayOrder || "").split("\n")
        .filter(key => key !== "")

    // Cada icono: { key, item }. Varios pueden compartir id, así que a partir
    // del segundo la clave lleva un número.
    readonly property var entries: {
        const seen = ({})
        const list = SystemTray.items.values.map(item => {
            const id = String(item.id).replace(/\n/g, " ")
            seen[id] = (seen[id] ?? 0) + 1
            return { key: seen[id] > 1 ? id + "#" + seen[id] : id, item: item }
        })
        // Los que aún no tienen puesto van al final, por orden de llegada.
        const known = root.savedOrder.map(key => list.find(entry => entry.key === key))
            .filter(entry => entry !== undefined)
        return known.concat(list.filter(entry => !known.includes(entry)))
    }
    readonly property var keys: root.entries.map(entry => entry.key)

    // Icono cuyo panel está abierto. Se guarda el propio icono y no su clave,
    // que puede pasar a otro con el mismo id cuando este se cierra.
    property var _chosen: null
    readonly property var _entry: root.entries.find(entry => entry.item === root._chosen) ?? null
    readonly property var selected: root._entry?.item ?? null
    readonly property string selectedKey: root._entry?.key ?? ""
    // Proceso del icono elegido: { pid, name } o { reason }.
    property var process: null
    readonly property bool closable: (root.process?.pid ?? 0) > 0
    readonly property bool busy: action.running

    onSelectedChanged: {
        if (!root.selected && Popover.open && Popover.kind === "tray")
            Popover.close()
    }

    function label(item) {
        if (!item) return ""
        return item.title || item.tooltipTitle
            || DesktopEntries.heuristicLookup(item.id)?.name || item.id || "Aplicación"
    }

    function select(item) {
        root._chosen = item
        root.process = null
        if (!root.selected) return
        info.running = false
        info.command = root.command("info")
        info.running = true
    }

    function command(name) {
        return ["python3", Quickshell.shellPath("scripts/tray.py"), name,
            root.selected.id, root.selected.tooltipTitle]
    }

    function close(force) {
        if (!root.selected || action.running) return
        action.label = root.label(root.selected)
        action.force = force
        action.command = root.command(force ? "kill" : "close")
        action.running = true
    }

    function canMove(key, delta) {
        const inside = (list, index) => index >= 0 && index + delta >= 0 && index + delta < list.length
        const modules = Settings.modulesFor(Settings.moduleSide("tray"))
        return inside(root.keys, root.keys.indexOf(key))
            || root.keys.includes(key) && inside(modules, modules.indexOf("tray"))
    }

    // Mueve un icono un puesto a la izquierda (-1) o a la derecha (1). Si ya
    // está en el extremo de la bandeja, se mueve ella entre los módulos.
    function move(key, delta) {
        const order = root.keys.slice()
        const from = order.indexOf(key)
        const to = from + delta
        if (from < 0) return
        if (to < 0 || to >= order.length) {
            Settings.moveModuleStep("tray", delta)
            return
        }
        order.splice(to, 0, order.splice(from, 1)[0])
        root.reorder(order)
    }

    // Las aplicaciones cerradas conservan su puesto para cuando vuelvan.
    function reorder(order) {
        const queue = order.slice()
        Settings.trayOrder = root.savedOrder
            .map(key => order.includes(key) ? queue.shift() : key)
            .concat(queue).join("\n")
    }

    function parse(text) {
        try {
            return JSON.parse(text)
        } catch (error) {
            return { reason: "missing" }
        }
    }

    Process {
        id: info
        stdout: StdioCollector {
            onStreamFinished: if (text !== "") root.process = root.parse(text)
        }
    }

    Process {
        id: action
        property string label: ""
        property bool force: false
        stdout: StdioCollector {
            onStreamFinished: {
                const reason = root.parse(text).reason
                if (!reason)
                    Toast.success(action.label + (action.force ? ": cierre forzado." : " se ha cerrado."))
                else if (reason === "alive")
                    Toast.warning(action.label + " no responde. Prueba con «Forzar cierre».")
                else
                    Toast.error("No se ha podido cerrar " + action.label + ".")
            }
        }
    }
}
