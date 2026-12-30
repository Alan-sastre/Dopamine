pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../Config"

// Escritorios y ventanas de Hyprland: qué hay en cada uno y cómo ir,
// mover o cerrar. Lo comparten la barra y la vista de escritorios.
Scope {
    id: root

    // Con la vista abierta hace falta la geometría de cada ventana, que
    // Quickshell solo actualiza si se le pide.
    readonly property bool watching: UI.launcherOpen && UI.overviewOpen

    onWatchingChanged: if (root.watching) root.refresh()

    function refresh() {
        Hyprland.refreshWorkspaces()
        Hyprland.refreshToplevels()
    }

    function byId(id) {
        for (const ws of Hyprland.workspaces.values)
            if (ws.id === id) return ws
        return null
    }

    // Cuántos escritorios normales se enseñan: el mínimo elegido en ajustes,
    // ampliado hasta el último ocupado o activo.
    function count(monitor) {
        let maxId = Math.max(1, Settings.workspaceCount)
        const activeId = monitor?.activeWorkspace?.id ?? -1
        for (const ws of Hyprland.workspaces.values) {
            const occupied = ws.toplevels ? ws.toplevels.values.length > 0 : false
            if (ws.id > maxId && (occupied || ws.id === activeId))
                maxId = ws.id
        }
        return maxId
    }

    // Escritorios de un monitor, con los especiales ocupados al final.
    function forMonitor(monitor) {
        const list = []
        const total = root.count(monitor)
        for (let id = 1; id <= total; id++) {
            const ws = root.byId(id)
            if (!ws || !ws.monitor || ws.monitor === monitor)
                list.push({ id: id, target: String(id), label: String(id), special: false })
        }
        for (const ws of Hyprland.workspaces.values) {
            if (ws.name.startsWith("special") && ws.monitor === monitor
                    && ws.toplevels.values.length > 0) {
                const name = ws.name.replace(/^special:?/, "")
                list.push({ id: ws.id, target: ws.name,
                    label: name === "" ? "Especial" : "Especial · " + name, special: true })
            }
        }
        return list
    }

    // Origen al que se refiere la posición de una ventana. Si su escritorio
    // cambió de monitor sin mostrarse, Hyprland aún da la del anterior.
    function originFor(info, monitor) {
        const x = info.at[0] + info.size[0] / 2
        const y = info.at[1] + info.size[1] / 2
        const inside = m => m && x >= m.x && x < m.x + m.width / m.scale
            && y >= m.y && y < m.y + m.height / m.scale
        const source = inside(monitor) ? monitor
            : Hyprland.monitors.values.find(inside) ?? monitor
        return Qt.point(source?.x ?? 0, source?.y ?? 0)
    }

    function appId(window) {
        return window?.wayland?.appId || window?.lastIpcObject?.class || ""
    }

    function entryFor(window) {
        // La lista se lee para recalcular cuando terminan de cargar las apps.
        const id = root.appId(window)
        return id !== "" && DesktopEntries.applications.values.length > 0
            ? DesktopEntries.heuristicLookup(id) : null
    }

    function appName(window) {
        return root.entryFor(window)?.name || root.appId(window) || "Ventana"
    }

    function iconFor(window) {
        return Quickshell.iconPath(root.entryFor(window)?.icon || root.appId(window),
            "application-x-executable")
    }

    // ── Acciones ─────────────────────────────────────────────────
    function focusWorkspace(target) {
        const special = target.startsWith("special")
        const name = target.replace(/^special:?/, "")
        if (!Hyprland.usingLua)
            Hyprland.dispatch(special ? "togglespecialworkspace " + name : "workspace " + target)
        else if (special)
            Hyprland.dispatch(`hl.dsp.workspace.toggle_special(${JSON.stringify(name)})`)
        else
            Hyprland.dispatch(`hl.dsp.focus({ workspace = ${JSON.stringify(target)} })`)
    }

    function focusWindow(window) {
        const address = "address:0x" + window.address
        Hyprland.dispatch(Hyprland.usingLua
            ? `hl.dsp.focus({ window = "${address}" })` : "focuswindow " + address)
    }

    // Mueve la ventana sin cambiar de escritorio.
    function moveWindow(window, target) {
        const address = "address:0x" + window.address
        Hyprland.dispatch(Hyprland.usingLua
            ? `hl.dsp.window.move({ workspace = ${JSON.stringify(target)}, window = "${address}", follow = false })`
            : "movetoworkspacesilent " + target + "," + address)
    }

    // Cierre normal: la aplicación puede preguntar si hay algo sin guardar.
    function closeWindow(window) {
        const address = "address:0x" + window.address
        Hyprland.dispatch(Hyprland.usingLua
            ? `hl.dsp.window.close({ window = "${address}" })` : "closewindow " + address)
    }

    Timer {
        id: refreshSoon
        interval: 80
        onTriggered: root.refresh()
    }

    Connections {
        target: Hyprland
        enabled: root.watching

        function onRawEvent(event) {
            if (/^(openwindow|closewindow|movewindow|changefloatingmode|fullscreen|togglegroup|moveworkspace)/
                    .test(event.name))
                refreshSoon.restart()
        }
    }
}
