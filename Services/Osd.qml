pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Estado del aviso en pantalla (OSD) para volumen y brillo. Escucha los
// cambios de Audio y Brightness, así también reacciona a teclas multimedia
// o a cambios hechos desde PipeWire.
Scope {
    id: root

    property bool visible: false
    property string kind: "volume"
    property string label: "Volumen"
    property string icon: "󰕾"
    property real value: 0
    property bool muted: false

    property bool _volumePrimed: false
    property bool _brightnessPrimed: false

    Timer {
        id: hideTimer
        interval: 1700
        onTriggered: root.visible = false
    }

    function showVolume(): void {
        if (!Audio.ready)
            return
        root.kind = "volume"
        root.label = Audio.muted ? "Silenciado" : "Volumen"
        root.icon = Audio.icon
        root.value = Audio.volumeRatio
        root.muted = Audio.muted
        root.visible = true
        hideTimer.restart()
    }

    function showBrightness(overrideValue): void {
        const ratio = overrideValue !== undefined
            ? Math.max(0, Math.min(1, Number(overrideValue)))
            : Math.max(0, Math.min(1, Brightness.percent / 100))
        root.kind = "brightness"
        root.label = "Brillo"
        root.value = ratio
        root.muted = false
        root.icon = ratio < 0.34 ? "󰃞" : ratio < 0.67 ? "󰃟" : "󰃠"
        root.visible = true
        hideTimer.restart()
    }

    function hide(): void {
        hideTimer.stop()
        root.visible = false
    }

    function _syncVolume(): void {
        if (!Audio.ready)
            return
        if (!root._volumePrimed) {
            root._volumePrimed = true
            return
        }
        root.showVolume()
    }

    Connections {
        target: Audio
        function onVolumeChanged() { root._syncVolume() }
        function onMutedChanged() { root._syncVolume() }
        function onReadyChanged() {
            if (Audio.ready)
                root._volumePrimed = true
        }
    }

    Connections {
        target: Brightness
        function onPercentChanged() {
            if (!Brightness.ready)
                return
            if (!root._brightnessPrimed) {
                root._brightnessPrimed = true
                return
            }
            root.showBrightness()
        }
        function onReadyChanged() {
            if (Brightness.ready)
                root._brightnessPrimed = true
        }
    }

    Component.onCompleted: {
        if (Audio.ready)
            root._volumePrimed = true
        if (Brightness.ready)
            root._brightnessPrimed = true
    }

    IpcHandler {
        target: "osd"

        function volume(): void { root.showVolume() }
        function brightness(): void {
            if (Brightness.supported)
                root.showBrightness()
            else
                root.showBrightness(Brightness.percent / 100)
        }
        function previewBrightness(value: int): void {
            root.showBrightness(value / 100)
        }
        function hide(): void { root.hide() }
    }
}
