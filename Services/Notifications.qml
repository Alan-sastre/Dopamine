pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

// Daemon de notificaciones nativo de Dopamine.
// Sustituye a SwayNC: mantiene la lista de notificaciones para la isla y los
// popovers, y muestra avisos temporales en la esquina superior derecha.
Scope {
    id: root

    property bool dnd: false
    property var popupEntries: []

    readonly property var items: server.trackedNotifications
        ? server.trackedNotifications.values : []
    readonly property int count: items.length
    readonly property bool available: true

    function toggleDnd() {
        root.dnd = !root.dnd
    }

    function dismiss(id) {
        for (const item of root.items) {
            if (item.id === id) {
                item.dismiss()
                break
            }
        }
        root.removePopup(id)
    }

    function dismissIndex(index) {
        const item = root.items[index]
        if (item) root.dismiss(item.id)
    }

    function clearAll() {
        const current = root.items.slice()
        for (const item of current)
            item.dismiss()
        root.popupEntries = []
    }

    function invokeAction(item, identifier) {
        if (!item || !item.actions) return
        for (const action of item.actions) {
            if (action.identifier === identifier) {
                action.invoke()
                return
            }
        }
    }

    function invokeDefault(item) {
        if (!item || !item.actions || item.actions.length === 0) return
        item.actions[0].invoke()
    }

    function removePopup(id) {
        root.popupEntries = root.popupEntries.filter(entry => entry.notification
            && entry.notification.id !== id)
    }

    function prunePopups() {
        const now = Date.now()
        const kept = root.popupEntries.filter(entry => entry.notification
            && entry.until > now)
        if (kept.length !== root.popupEntries.length)
            root.popupEntries = kept
    }

    function clearPopups() {
        root.popupEntries = []
    }

    function openPanel() {
        root.clearPopups()
        UI.openIsland("notifications")
    }

    function closePanel() {}

    function refresh() {}

    NotificationServer {
        id: server
        keepOnReload: true
        bodySupported: true
        bodyMarkupSupported: true
        bodyHyperlinksSupported: true
        actionsSupported: true
        imageSupported: true

        onNotification: notification => {
            notification.tracked = true
            if (root.dnd)
                return
            const timeout = notification.expireTimeout > 0
                ? notification.expireTimeout : 6000
            const entries = root.popupEntries.slice()
            entries.unshift({ notification: notification, until: Date.now() + timeout })
            root.popupEntries = entries.slice(0, 3)
        }
    }

    Timer {
        interval: 400
        repeat: true
        running: true
        onTriggered: root.prunePopups()
    }

    IpcHandler {
        target: "notifications"

        function refresh(): void { root.refresh() }
        function toggleDnd(): void { root.toggleDnd() }
        function open(): void { root.openPanel() }
        function clear(): void { root.clearAll() }
        function dismiss(id: int): void { root.dismiss(id) }
        function action(id: int, identifier: string): void {
            for (const item of root.items) {
                if (item.id === id) {
                    root.invokeAction(item, identifier)
                    return
                }
            }
        }
    }
}
