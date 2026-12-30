import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import "../Config"
import "../Services" as Svc

// Avisos temporales de notificaciones en la esquina superior derecha.
// La lista completa vive en la isla y en el popover de la barra.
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
    visible: Svc.Notifications.popupEntries.length > 0
    implicitWidth: stack.width + 40
    implicitHeight: stack.implicitHeight + 40
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.namespace: "dopamine-notification-popup"

    anchors {
        top: true
        right: true
    }
    margins {
        top: Settings.barPosition === "bottom" ? 0 : Math.max(0, root.barTotal - 4)
        right: 0
    }

    // El margen de la sombra no captura clics.
    mask: Region { item: stack }

    NotificationStack {
        id: stack
        x: 24
        y: 14
    }
}
