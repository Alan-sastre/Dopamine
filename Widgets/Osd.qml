import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import "../Config"
import "../Services" as Svc
import "controls"

// Aviso breve de volumen o brillo. Vive en una capa sin foco para no
// interrumpir la ventana activa y solo captura la zona de la tarjeta.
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

    readonly property color tone: Svc.Osd.muted ? Colors.textMuted : Colors.accent

    screen: root.focusedScreen
    visible: Svc.Osd.visible
    implicitHeight: 96
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.namespace: "dopamine-osd"

    anchors {
        top: true
        left: true
        right: true
    }
    margins {
        top: root.barTotal + 12
    }

    mask: Region {
        Region {
            x: Math.round((root.width - panel.width) / 2)
            y: 6
            width: panel.width
            height: panel.height
        }
    }

    onVisibleChanged: {
        if (root.visible) {
            if (Colors.animations) {
                panel.opacity = 0
                panel.y = -8
                openAnim.restart()
            } else {
                panel.opacity = 1
                panel.y = 6
            }
        }
    }

    RectangularShadow {
        anchors.fill: panel
        radius: panel.radius
        blur: 28
        color: Colors.shadow
        offset.x: 0
        offset.y: 8
        z: -1
    }

    Rectangle {
        id: panel
        width: Math.min(320, root.width - 24)
        height: 62
        anchors.horizontalCenter: parent.horizontalCenter
        y: 6
        radius: Colors.shapeCard + 3
        color: Colors.sheet
        opacity: 0

        ParallelAnimation {
            id: openAnim
            NumberAnimation {
                target: panel
                property: "opacity"
                from: 0
                to: 1
                duration: Colors.animations ? 130 : 0
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                target: panel
                property: "y"
                from: -8
                to: 6
                duration: Colors.animShape
                easing.type: Easing.OutBack
                easing.overshoot: Colors.overshoot
            }
        }

        ThickSlider {
            anchors.fill: parent
            anchors.margins: 9
            interactive: false
            icon: Svc.Osd.icon
            fill: root.tone
            value: Svc.Osd.value
            valueText: Svc.Osd.muted ? "Silenciado"
                : Math.round(Svc.Osd.value * 100) + "%"
            accessibleName: Svc.Osd.label
        }
    }
}
