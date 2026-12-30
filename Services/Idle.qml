pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import "../Config"

// Apagado de la pantalla por inactividad y «mantener despierto».
// El inhibidor necesita una ventana, así que lo pone la barra según `awake`.
Singleton {
    id: root

    readonly property alias awake: state.awake
    readonly property bool enabled: Settings.screenOffMinutes > 0

    function setAwake(value): void {
        if (state.awake === value)
            return
        state.awake = value
        Toast.info(value ? "La pantalla se mantendrá encendida"
            : "Mantener despierto desactivado", "󰅶")
    }

    function toggleAwake(): void {
        root.setAwake(!state.awake)
    }

    function setScreen(on): void {
        const action = on ? "on" : "off"
        state.screenOff = !on
        Hyprland.dispatch(Hyprland.usingLua
            ? `hl.dsp.dpms({ action = "${action}" })` : "dpms " + action)
    }

    function sync(): void {
        const off = monitors.instances.some(monitor => monitor.isIdle)
        if (off !== state.screenOff)
            root.setScreen(!off)
    }

    // Sobrevive a las recargas, no al cierre de la sesión: así no queda
    // olvidado, y una recarga con la pantalla apagada puede encenderla.
    PersistentProperties {
        id: state
        reloadableId: "idle"

        property bool awake: false
        property bool screenOff: false

        onLoaded: root.sync()
    }

    // Cambiar `timeout` con el detector en marcha lo deja mudo: se crea uno
    // nuevo por cada valor, con su tiempo fijo.
    Variants {
        id: monitors
        model: root.enabled ? [Settings.screenOffMinutes] : []
        onInstancesChanged: root.sync()

        IdleMonitor {
            required property int modelData
            timeout: modelData * 60
            respectInhibitors: true
            onIsIdleChanged: root.sync()
        }
    }

    IpcHandler {
        target: "awake"

        function toggle(): void { root.toggleAwake() }
        function on(): void { root.setAwake(true) }
        function off(): void { root.setAwake(false) }
        function status(): string { return root.awake ? "on" : "off" }
    }
}
