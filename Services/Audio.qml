pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

// Servicio de audio — usa PipeWire nativo de Quickshell.
// A diferencia de pactl por polling, los cambios de volumen son inmediatos
// y el estado se mantiene sincronizado con el sink por defecto.
Scope {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property bool ready: root.sink ? root.sink.ready : false

    readonly property bool muted: root.ready ? root.sink.audio.muted : false
    readonly property real volumeRatio: root.ready ? root.sink.audio.volume : 0
    readonly property int volume: Math.round(root.volumeRatio * 100)

    readonly property string sinkName: root.sink
        ? (root.sink.description || root.sink.nickname || root.sink.name || "")
        : ""

    // Icono según volumen y estado mute
    readonly property string icon: {
        if (!root.ready || root.muted || root.volume === 0) return "󰝟"
        if (root.volume < 34) return "󰕿"
        if (root.volume < 67) return "󰖀"
        return "󰕾"
    }

    // Necesario para que el nodo exponga sus propiedades de audio.
    PwObjectTracker {
        objects: Pipewire.defaultAudioSink ? [Pipewire.defaultAudioSink] : []
    }

    // ── API pública ──────────────────────────────────────────────
    function setVolume(value): void {
        if (!root.ready) return
        const ratio = Math.max(0, Math.min(1, value / 100))
        root.sink.audio.muted = false
        root.sink.audio.volume = ratio
    }

    function increaseVolume(step): void {
        root.setVolume(root.volume + (step ?? 5))
    }

    function decreaseVolume(step): void {
        root.setVolume(root.volume - (step ?? 5))
    }

    function toggleMute(): void {
        if (!root.ready) return
        root.sink.audio.muted = !root.sink.audio.muted
    }
}
