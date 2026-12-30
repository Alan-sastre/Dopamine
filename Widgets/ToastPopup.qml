import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import "../Config"
import "../Services" as Svc

// Avisos de acciones apilados en la esquina inferior derecha.
PanelWindow {
    id: root

    readonly property var focusedScreen: {
        const fm = Hyprland.focusedMonitor
        if (fm)
            for (const s of Quickshell.screens)
                if (Hyprland.monitorFor(s) === fm) return s
        return Quickshell.screens.length > 0 ? Quickshell.screens[0] : null
    }

    readonly property int barTotal: Colors.barHeight
        + (Settings.barStyle !== "integrated" ? Settings.effectiveBarMarginY * 2 : 0)

    screen: root.focusedScreen
    visible: Svc.Toast.items.length > 0
    implicitWidth: stack.width + 40
    implicitHeight: stack.implicitHeight + 40
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.namespace: "dopamine-toast"

    anchors {
        bottom: true
        right: true
    }
    margins {
        bottom: (Settings.barPosition === "bottom" ? root.barTotal : 0) + Svc.Capture.cardSpace
        right: 0
    }

    // El margen de la sombra no captura clics.
    mask: Region { item: stack }

    ToastStack {
        id: stack
        x: 20
        y: 16
    }
}
