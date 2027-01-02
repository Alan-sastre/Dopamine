pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Notifications
import "../Config"

// Daemon de notificaciones nativo de Dopamine.
// Mantiene las notificaciones activas, el historial persistente, las apps
// silenciadas y los avisos temporales de la esquina superior derecha.
Scope {
    id: root

    readonly property string scriptPath: Quickshell.shellPath("scripts/notifications.py")
    readonly property string stateHome: Quickshell.env("XDG_STATE_HOME")
        || ((Quickshell.env("HOME") || "") + "/.local/state")
    readonly property string statePath: root.stateHome
        + "/dopamine/notifications.json"

    property bool dnd: false
    property var popupEntries: []
    property var history: []
    property var mutedApps: []
    property bool stateReady: false
    property real _lastPrune: Date.now()
    property var _changed: []

    readonly property var items: server.trackedNotifications
        ? server.trackedNotifications.values : []
    readonly property int count: items.length
    readonly property int historyCount: history.length
    readonly property bool available: true

    // Los avisos no caducan mientras el puntero está encima.
    property bool popupsPaused: false
    property real popupClock: Date.now()
    property real now: Date.now()

    function recordId(notification) {
        return Quickshell.instanceId + ":" + notification.id
    }

    function timeOf(notification) {
        if (!notification)
            return 0
        const id = root.recordId(notification)
        const entry = root.history.find(item => item.id === id)
        return entry ? Number(entry.time) : 0
    }

    function relativeTime(value) {
        const time = Number(value || 0)
        if (time <= 0)
            return ""
        const minutes = Math.floor((root.now - time) / 60000)
        if (minutes < 1) return "ahora"
        if (minutes < 60) return minutes + " min"
        if (minutes < 1440) return Math.floor(minutes / 60) + " h"
        if (minutes < 2880) return "ayer"
        return Qt.formatDateTime(new Date(time), "dd/MM")
    }

    function applyState(raw) {
        let data = ({})
        try {
            data = JSON.parse(raw)
        } catch (error) {
            data = ({})
        }
        if (!data || typeof data !== "object")
            data = ({})
        root.history = Array.isArray(data.history) ? data.history : []
        root.mutedApps = Array.isArray(data.muted) ? data.muted : []
        root.stateReady = true
    }

    function refreshState() {
        store.reload()
    }

    function runAction(args, input) {
        actions.run(args, input)
    }

    // Nombre visible de la app; las que no se identifican comparten uno genérico.
    function appLabel(app) {
        return String(app || "").trim() || "Notificación"
    }

    function isMuted(app) {
        const key = String(app || "").trim()
        return key.length > 0 && root.mutedApps.indexOf(key) >= 0
    }

    function mute(app) {
        const key = String(app || "").trim()
        if (key.length === 0 || root.isMuted(key))
            return
        root.mutedApps = root.mutedApps.concat([key])
        root.runAction(["mute", key])
    }

    function unmute(app) {
        const key = String(app || "").trim()
        if (key.length === 0 || !root.isMuted(key))
            return
        root.mutedApps = root.mutedApps.filter(item => item !== key)
        root.runAction(["unmute", key])
    }

    function toggleMute(app) {
        const key = String(app || "").trim()
        if (key.length === 0)
            return
        if (root.isMuted(key)) {
            root.unmute(key)
            Toast.info("Notificaciones reactivadas para " + key)
        } else {
            root.mute(key)
            Toast.info("Notificaciones silenciadas para " + key)
        }
    }

    function toggleDnd() {
        root.dnd = !root.dnd
    }

    // Al activarlo suena una vez, para saber cómo es.
    function setSound(value) {
        Settings.notificationSound = value
        root.playSound()
    }

    // Varias a la vez suenan una sola vez: no se repite mientras está sonando.
    function playSound() {
        if (Settings.notificationSound && !chime.running)
            chime.running = true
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

    function clearHistory() {
        root.history = []
        root.runAction(["clear-history"])
    }

    function clearAll() {
        const current = root.items.slice()
        for (const item of current)
            item.dismiss()
        root.popupEntries = []
        root.clearHistory()
        Toast.success("Notificaciones limpiadas")
    }

    // Ejecuta la acción y espera un momento por si la app pide pasar al frente.
    function invoke(action) {
        focusWait.restart()
        action.invoke()
    }

    function invokeAction(item, identifier) {
        if (!item || !item.actions) return
        for (const action of item.actions) {
            if (action.identifier === identifier) {
                root.invoke(action)
                return
            }
        }
    }

    function invokeDefault(item) {
        if (!item || !item.actions || item.actions.length === 0) return
        root.invoke(item.actions[0])
    }

    function removePopup(id) {
        root.popupEntries = root.popupEntries.filter(entry => entry.id !== id)
    }

    function prunePopups() {
        const now = Date.now()
        if (root.popupsPaused) {
            for (const entry of root.popupEntries)
                entry.until += now - root._lastPrune
            root._lastPrune = now
            return
        }
        root._lastPrune = now
        root.popupClock = now
        const kept = root.popupEntries.filter(entry => entry.until > now)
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

    function refresh() {
        store.reload()
    }

    function recordNotification(notification) {
        // El servidor reinicia los id en cada arranque: se combinan con la
        // instancia para no pisar entradas de sesiones anteriores.
        const record = {
            "id": root.recordId(notification),
            "appName": root.appLabel(notification.appName),
            "appIcon": String(notification.appIcon || ""),
            "summary": String(notification.summary || "").slice(0, 240),
            "body": String(notification.body || "").slice(0, 1200),
            "urgency": Number(notification.urgency ?? 1),
            "time": Date.now()
        }
        root.history = [record].concat(root.history.filter(item =>
            String(item.id) !== record.id)).slice(0, 60)
        root.runAction(["add"], JSON.stringify(record))
    }

    function announce(notification) {
        root.now = Date.now()
        root.recordNotification(notification)
        if (root.dnd || root.isMuted(root.appLabel(notification.appName)))
            return
        const timeout = notification.expireTimeout > 0
            ? notification.expireTimeout : 6000
        const id = notification.id
        root.popupClock = Date.now()
        // Si ya está en pantalla conserva `created`: así no repite la entrada.
        const shown = root.popupEntries.find(entry => entry.id === id)
        // Hay apps que ya ponen su propio sonido y piden que no se añada otro.
        if (!shown && !notification.hints["suppress-sound"])
            root.playSound()
        root.popupEntries = [{
            id: id,
            notification: notification,
            created: shown ? shown.created : root.popupClock,
            duration: timeout,
            until: root.popupClock + timeout
        }].concat(root.popupEntries.filter(entry => entry.id !== id)).slice(0, 3)
    }

    // Atiende lo que le pase a una notificación después de llegar.
    function follow(notification) {
        const id = notification.id
        // Si la app la retira, el aviso se va con ella: sin la notificación
        // quedaría una tarjeta vacía.
        notification.closed.connect(() => root.removePopup(id))
        // Algunas apps cambian el texto de la anterior en vez de enviar otra.
        // Título y cuerpo avisan por separado: se juntan en un solo aviso.
        const changed = () => {
            if (!root._changed.includes(id))
                root._changed.push(id)
            Qt.callLater(root._announceChanged)
        }
        notification.summaryChanged.connect(changed)
        notification.bodyChanged.connect(changed)
    }

    function _announceChanged() {
        const ids = root._changed
        root._changed = []
        for (const item of root.items) {
            // Una barra de progreso cambia sin parar: no es un mensaje nuevo.
            if (ids.includes(item.id) && item.hints["value"] === undefined)
                root.announce(item)
        }
    }

    FileView {
        id: store
        path: root.statePath
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.applyState(text())
    }

    ScriptQueue {
        id: actions
        script: root.scriptPath
        onFinished: {
            store.reload()
            stateTimer.restart()
        }
    }

    Timer {
        id: stateTimer
        interval: 140
        onTriggered: store.reload()
    }

    NotificationServer {
        id: server
        keepOnReload: true
        bodySupported: true
        bodyMarkupSupported: true
        bodyHyperlinksSupported: true
        actionsSupported: true
        imageSupported: true
        inlineReplySupported: true

        onNotification: notification => {
            notification.tracked = true
            root.follow(notification)
            // Al recargar la shell se reemiten las notificaciones conservadas.
            if (!notification.lastGeneration)
                root.announce(notification)
        }
    }

    Process {
        id: chime
        command: ["timeout", "5", "paplay",
            "/usr/share/sounds/freedesktop/stereo/message-new-instant.oga"]
    }

    Timer {
        id: focusWait
        interval: 3000
    }

    // De fábrica, Hyprland no cambia de ventana cuando una app lo pide: solo la
    // marca como urgente. Tras pulsar una acción, eso es lo que se esperaba.
    Connections {
        target: Hyprland
        enabled: focusWait.running

        function onRawEvent(event) {
            if (event.name !== "urgent") return
            focusWait.stop()
            UI.closeIsland()
            Workspaces.focusWindow({ address: event.data })
        }
    }

    Timer {
        interval: 400
        repeat: true
        running: root.popupEntries.length > 0
        onRunningChanged: {
            root._lastPrune = Date.now()
            if (!running)
                root.popupsPaused = false
        }
        onTriggered: root.prunePopups()
    }

    Timer {
        interval: 30000
        repeat: true
        running: root.count > 0 || root.historyCount > 0
        onTriggered: root.now = Date.now()
    }

    IpcHandler {
        target: "notifications"

        function refresh(): void { root.refresh() }
        function toggleDnd(): void { root.toggleDnd() }
        function toggleSound(): void { root.setSound(!Settings.notificationSound) }
        function open(): void { root.openPanel() }
        function clear(): void { root.clearAll() }
        function clearHistory(): void { root.clearHistory() }
        function mute(app: string): void { root.mute(app) }
        function unmute(app: string): void { root.unmute(app) }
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
