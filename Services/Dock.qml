pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../Config"

// Aplicaciones del dock: las fijadas y las que tienen ventanas abiertas.
Scope {
    id: root

    readonly property var pinnedIds: String(Settings.dockPinned || "").split(",")
        .map(id => id.trim()).filter(id => id !== "")

    // Cada aplicación: { key, entry, name, icon, pinned, windows }.
    readonly property var apps: {
        const list = []
        const byKey = ({})
        // La lista se lee para recalcular cuando terminan de cargar las apps.
        const loaded = DesktopEntries.applications.values.length > 0
        for (const id of root.pinnedIds) {
            const entry = loaded ? DesktopEntries.byId(id) : null
            // Una fijada que ya no está instalada no se enseña, pero se conserva.
            if (!entry || byKey[id]) continue
            byKey[id] = { key: id, entry: entry, name: entry.name, pinned: true, windows: [],
                icon: Quickshell.iconPath(entry.icon, "application-x-executable") }
            list.push(byKey[id])
        }
        for (const window of Hyprland.toplevels.values) {
            const appId = Workspaces.appId(window)
            if (appId === "") continue
            const entry = Workspaces.entryFor(window)
            const key = entry?.id || appId
            if (!byKey[key]) {
                byKey[key] = { key: key, entry: entry, name: Workspaces.appName(window),
                    pinned: false, windows: [], icon: Workspaces.iconFor(window) }
                list.push(byKey[key])
            }
            byKey[key].windows.push(window)
        }
        return list
    }

    readonly property var active: Hyprland.activeToplevel
    readonly property string activeKey: {
        // Al arrancar puede consultarse antes de que exista la lista.
        for (const app of root.apps ?? [])
            if (app.windows.includes(root.active)) return app.key
        return ""
    }

    // Última ventana usada de cada aplicación, para volver a ella.
    property var _lastUsed: ({})
    onActiveChanged: if (root.activeKey !== "") root._lastUsed[root.activeKey] = root.active.address

    // Aplicación recién lanzada, hasta que aparece su ventana.
    property string launching: ""
    property int _windowsBefore: 0

    onAppsChanged: {
        if (root.launching !== "" && (root.find(root.launching)?.windows.length ?? 0) > root._windowsBefore)
            root.launching = ""
    }

    Timer {
        interval: 6000
        running: root.launching !== ""
        onTriggered: root.launching = ""
    }

    function find(key) {
        return root.apps.find(app => app.key === key) ?? null
    }

    // Abre la aplicación, va a su ventana o pasa a la siguiente.
    function activate(key) {
        const app = root.find(key)
        if (!app) return
        if (app.windows.length === 0) {
            root.launch(key)
            return
        }
        const current = app.windows.indexOf(root.active)
        const window = current >= 0 ? app.windows[(current + 1) % app.windows.length]
            : app.windows.find(item => item.address === root._lastUsed[key]) ?? app.windows[0]
        // Por Wayland y no con `focuswindow`: tras esa orden, Hyprland puede no
        // avisar al dock de que el puntero ha vuelto, y se pierde el clic.
        if (window !== root.active)
            window.wayland?.activate()
    }

    function launch(key) {
        const app = root.find(key)
        if (!app?.entry || root.launching === key) return
        root._windowsBefore = app.windows.length
        root.launching = key
        // Algunas aplicaciones solo abren otra ventana con su propia acción.
        const action = app.windows.length > 0
            ? app.entry.actions.find(item => /^new-?window$/i.test(item.id)) : null
        if (action)
            action.execute()
        else if (app.entry.runInTerminal)
            Quickshell.execDetached([String(Settings.terminalApp || "ghostty").toLowerCase(), "-e"]
                .concat(app.entry.command))
        else
            app.entry.execute()
    }

    function closeAll(key) {
        for (const window of root.find(key)?.windows ?? [])
            Workspaces.closeWindow(window)
    }

    function setPinned(key, pinned) {
        const ids = root.pinnedIds.filter(id => id !== key)
        if (pinned) ids.push(key)
        Settings.dockPinned = ids.join(",")
    }

    // Sube (-1) o baja (1) una fijada entre las que se ven.
    function move(key, delta) {
        const keys = root.apps.filter(app => app.pinned).map(app => app.key)
        const from = keys.indexOf(key)
        const to = from + delta
        if (from < 0 || to < 0 || to >= keys.length) return
        keys.splice(to, 0, keys.splice(from, 1)[0])
        root.reorder(keys)
    }

    // Guarda el orden de las fijadas visibles; las no instaladas van al final.
    function reorder(keys) {
        Settings.dockPinned = keys.concat(root.pinnedIds.filter(id => !keys.includes(id))).join(",")
    }
}
