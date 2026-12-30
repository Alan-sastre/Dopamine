pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../Config"

// Avisos breves de acciones (copiar, matar procesos, cambiar ajustes…).
// Se muestran apilados en la esquina inferior derecha y desaparecen solos.
Scope {
    id: root

    property var items: []
    property int _nextId: 1

    function toneColor(tone) {
        switch (tone) {
        case "success": return Colors.green
        case "warning": return Colors.yellow
        case "error":   return Colors.red
        default:        return Colors.accent
        }
    }

    function toneIcon(tone, icon) {
        if (icon && icon.length > 0)
            return icon
        switch (tone) {
        case "success": return "󰄬"
        case "warning": return "󰀦"
        case "error":   return "󰅖"
        default:        return "󰋽"
        }
    }

    function show(text, tone, icon, duration) {
        const message = String(text || "")
        if (message.length === 0)
            return
        const kind = tone || "info"
        const toast = {
            id: root._nextId++,
            text: message,
            tone: kind,
            icon: root.toneIcon(kind, icon),
            created: Date.now(),
            until: Date.now() + (duration > 0 ? duration : 2800)
        }
        const list = root.items.slice()
        list.unshift(toast)
        root.items = list.slice(0, 4)
    }

    function info(text, icon, duration) { root.show(text, "info", icon, duration) }
    function success(text, icon, duration) { root.show(text, "success", icon, duration) }
    function warning(text, icon, duration) { root.show(text, "warning", icon, duration) }
    function error(text, icon, duration) { root.show(text, "error", icon, duration) }

    function dismiss(id) {
        root.items = root.items.filter(item => item.id !== id)
    }

    function clear() {
        root.items = []
    }

    function prune() {
        const now = Date.now()
        const kept = root.items.filter(item => item.until > now)
        if (kept.length !== root.items.length)
            root.items = kept
    }

    Timer {
        interval: 250
        repeat: true
        running: root.items.length > 0
        onTriggered: root.prune()
    }

    IpcHandler {
        target: "toast"

        // La CLI de qs confunde una función llamada «show» con `qs ipc show`.
        function notify(text: string, tone: string, duration: int): void {
            root.show(text, tone, "", duration)
        }
        function info(text: string): void { root.info(text) }
        function success(text: string): void { root.success(text) }
        function warning(text: string): void { root.warning(text) }
        function error(text: string): void { root.error(text) }
        function clear(): void { root.clear() }
    }
}
