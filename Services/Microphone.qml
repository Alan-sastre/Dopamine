pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

// Micrófono predeterminado y programas que lo están usando.
Scope {
    id: root

    readonly property var source: Pipewire.defaultAudioSource
    readonly property bool ready: (root.source?.ready ?? false) && root.source.audio !== null
    readonly property bool muted: root.ready ? root.source.audio.muted : false
    readonly property int volume: root.ready
        ? Math.round(Math.max(0, Math.min(1, root.source.audio.volume)) * 100) : 0
    readonly property string name: root.source
        ? (root.source.description || root.source.nickname || root.source.name || "") : ""
    readonly property string icon: root.ready && !root.muted && root.volume > 0 ? "󰍬" : "󰍭"

    readonly property var _streams: Pipewire.nodes.values
        .filter(node => node.type === PwNodeType.AudioInStream)
    // Los que graban la salida de sonido no usan el micrófono.
    readonly property var apps: root._streams
        .filter(node => node.ready && String(node.properties["stream.capture.sink"]) !== "true")
        .map(node => node.properties["application.name"] || node.description || node.name)
        .filter((app, index, list) => app && list.indexOf(app) === index)
    readonly property bool inUse: root.apps.length > 0

    function setVolume(value): void {
        if (!root.ready) return
        root.source.audio.muted = false
        root.source.audio.volume = Math.max(0, Math.min(1, value / 100))
    }

    function toggleMute(): void {
        if (root.ready)
            root.source.audio.muted = !root.source.audio.muted
    }

    PwObjectTracker { objects: root._streams.concat(root.source ? [root.source] : []) }

    // Para un atajo de teclado:
    //   qs -p . ipc call microphone toggleMute
    IpcHandler {
        target: "microphone"
        function toggleMute(): void { root.toggleMute() }
    }
}
