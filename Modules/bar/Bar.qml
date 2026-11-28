import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../Config"

// Barra principal — una instancia por monitor.
// Soporta estilo integrado/flotante y posición superior/inferior.
PanelWindow {
    id: bar

    readonly property bool floating: Settings.barStyle === "floating"
    readonly property bool atTop:    Settings.barPosition !== "bottom"
    readonly property int contentMargin: floating
        ? Colors.barMargin + Colors.spacingMd
        : Colors.spacingMd

    implicitHeight: Colors.barHeight + (floating ? Colors.barMargin * 2 : 0)

    anchors {
        top:    bar.atTop
        bottom: !bar.atTop
        left:   true
        right:  true
    }

    // Reservar el espacio de la barra para que las ventanas no la tapen.
    exclusiveZone: bar.implicitHeight

    color: "transparent"

    WlrLayershell.namespace:    "dopamine-bar"
    WlrLayershell.layer:        WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    // ── Fondo ────────────────────────────────────────────────────
    Rectangle {
        id: background
        anchors.fill:    parent
        anchors.margins: bar.floating ? Colors.barMargin : 0

        color:  Colors.bgTransparent
        radius: bar.floating ? Colors.radiusLg : 0
        border.width:  bar.floating ? 1 : 0
        border.color:  Colors.border

        // Borde interior de la barra integrada (solo el lado que da
        // hacia las ventanas).
        Rectangle {
            visible: !bar.floating && bar.atTop
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: 1
            color:  Colors.border
            opacity: 0.55
        }

        Rectangle {
            visible: !bar.floating && !bar.atTop
            anchors { left: parent.left; right: parent.right; top: parent.top }
            height: 1
            color:  Colors.border
            opacity: 0.55
        }
    }

    // ── Contenido ────────────────────────────────────────────────
    LeftSection {
        screen: bar.screen
        anchors {
            left:           parent.left
            leftMargin:     bar.contentMargin
            verticalCenter: parent.verticalCenter
        }
        z: 1
    }

    RightSection {
        anchors {
            right:          parent.right
            rightMargin:    bar.contentMargin
            verticalCenter: parent.verticalCenter
        }
        z: 1
    }

    // El reloj se superpone al centro real de la pantalla, no al hueco
    // que queda entre las secciones laterales.
    CenterSection {
        anchors.centerIn: parent
        visible: Settings.showClock
        z: 2
    }
}
