pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

// Sonidos en marcha, uno por vídeo o programa, con su propio volumen.
//
// WirePlumber recuerda el último ajuste por aplicación y se lo pone a los
// sonidos nuevos: silenciar un vídeo dejaría mudo el siguiente. Por eso se
// guarda cómo estaba la aplicación y se le devuelve a cada sonido nuevo.
Singleton {
    id: root

    readonly property var streams: Pipewire.nodes.values
        .filter(node => node.type === PwNodeType.AudioOutStream)
    readonly property var entries: root.streams.filter(node => node.ready && node.audio)

    // Por aplicación: { muted, volume }; solo lo que haya que devolver.
    property var defaults: ({})
    // Lo elegido para cada título: al reanudar un vídeo, el navegador puede
    // crear otro sonido, y debe seguir como estaba.
    property var _chosen: ({})
    property var _known: []
    property bool _settled: false

    function appOf(node): string {
        return node.properties["application.name"] || node.description || node.name || "Sonido"
    }

    function titleOf(node): string {
        const title = String(node.properties["media.name"] || "").trim()
        // Nombres de relleno que ponen algunas bibliotecas de sonido.
        return /^(|playback|audio ?stream|audio-src|playstream|output)$/i.test(title)
            ? root.appOf(node) : title
    }

    function setVolume(node, ratio): void {
        const app = root.appOf(node)
        // Con un solo sonido se entiende que es el volumen de la aplicación.
        if (root.entries.some(other => other !== node && root.appOf(other) === app))
            root._remember(app, "volume", node.audio.volume)
        else
            root._forget(app, "volume")
        root._forgetMuted(node)
        node.audio.muted = false
        node.audio.volume = Math.max(0, Math.min(1, ratio))
        root._choose(node)
    }

    function toggleMute(node): void {
        const muted = !node.audio.muted
        if (muted) root._remember(root.appOf(node), "muted", false)
        else root._forgetMuted(node)
        node.audio.muted = muted
        root._choose(node)
    }

    // Mientras quede otro en silencio, los nuevos aún podrían heredarlo.
    function _forgetMuted(node): void {
        const app = root.appOf(node)
        if (!root.entries.some(other => other !== node && other.audio.muted
                && root.appOf(other) === app))
            root._forget(app, "muted")
    }

    function _keyOf(node): string {
        return root.appOf(node) + "\n" + root.titleOf(node)
    }

    function _choose(node): void {
        root._chosen[root._keyOf(node)] = { muted: node.audio.muted, volume: node.audio.volume }
    }

    function _remember(app, key, value): void {
        const current = root.defaults[app] ?? {}
        if (current[key] !== undefined)
            return
        root._save(app, Object.assign({}, current, { [key]: value }))
    }

    function _forget(app, key): void {
        const current = Object.assign({}, root.defaults[app] ?? {})
        if (current[key] === undefined)
            return
        delete current[key]
        root._save(app, current)
    }

    function _save(app, value): void {
        const next = Object.assign({}, root.defaults)
        if (Object.keys(value).length > 0) next[app] = value
        else delete next[app]
        root.defaults = next
        store.setText(JSON.stringify(next))
    }

    // El volumen recordado llega justo después de crearse el sonido.
    onEntriesChanged: freshTimer.restart()

    function _restoreNew(): void {
        const known = root._known
        root._known = root.entries.map(node => node.id)
        if (!root._settled) {
            root._settled = true
            return
        }
        for (const node of root.entries) {
            if (known.includes(node.id))
                continue
            const app = root.appOf(node)
            const chosen = root._chosen[root._keyOf(node)]
            const value = chosen ?? root.defaults[app]
            if (!value)
                continue
            if (chosen?.muted)
                root._remember(app, "muted", false)
            if (chosen && chosen.volume !== node.audio.volume)
                root._remember(app, "volume", node.audio.volume)
            if (value.muted !== undefined && node.audio.muted !== value.muted)
                node.audio.muted = value.muted
            if (value.volume !== undefined && node.audio.volume !== value.volume)
                node.audio.volume = value.volume
        }
    }

    Timer {
        id: freshTimer
        interval: 250
        running: true
        onTriggered: root._restoreNew()
    }

    PwObjectTracker { objects: root.streams }

    FileView {
        id: store
        path: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state"))
            + "/dopamine/sounds.json"
        printErrors: false
        blockLoading: true
        Component.onCompleted: {
            try {
                const saved = JSON.parse(store.text())
                if (saved && typeof saved === "object" && !Array.isArray(saved))
                    root.defaults = saved
            } catch (error) {
                root.defaults = ({})
            }
        }
    }
}
