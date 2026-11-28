import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../Config"

// Barra principal — una instancia por monitor.
// Soporta estilo integrado/flotante y posición superior/inferior.
PanelWindow {
    id: bar

    readonly property bool floating: Settings.barStyle !== "integrated"
    readonly property bool capsule:  Settings.barStyle === "capsule"
    readonly property bool atTop:    Settings.barPosition !== "bottom"
    readonly property int marginX:   floating ? Colors.barMarginX : 0
    readonly property int marginY:   floating ? Colors.barMarginY : 0
    readonly property int contentMarginX: marginX + Colors.barPadding

    implicitHeight: Colors.barHeight + (floating ? marginY * 2 : 0)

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
        anchors.fill: parent
        anchors.leftMargin:   bar.marginX
        anchors.rightMargin:  bar.marginX
        anchors.topMargin:    bar.marginY
        anchors.bottomMargin: bar.marginY

        color:  Colors.bgTransparent
        radius: bar.floating
            ? (bar.capsule ? height / 2 : Colors.barRadius)
            : 0
        border.width: bar.floating ? Colors.barBorderWidth : 0
        border.color: Colors.border

        // Borde interior de la barra integrada (solo el lado que da
        // hacia las ventanas).
        Rectangle {
            visible: !bar.floating && bar.atTop && Colors.barBorderWidth > 0
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: Colors.barBorderWidth
            color:  Colors.border
            opacity: 0.65
        }

        Rectangle {
            visible: !bar.floating && !bar.atTop && Colors.barBorderWidth > 0
            anchors { left: parent.left; right: parent.right; top: parent.top }
            height: Colors.barBorderWidth
            color:  Colors.border
            opacity: 0.65
        }
    }

    // ── Contenido ────────────────────────────────────────────────
    LeftSection {
        screen: bar.screen
        anchors {
            left:           parent.left
            leftMargin:     bar.contentMarginX
            verticalCenter: parent.verticalCenter
        }
        z: 1
    }

    RightSection {
        screen: bar.screen
        anchors {
            right:          parent.right
            rightMargin:    bar.contentMarginX
            verticalCenter: parent.verticalCenter
        }
        z: 1
    }

    // El reloj se superpone al centro real de la pantalla, no al hueco
    // que queda entre las secciones laterales.
    CenterSection {
        screen: bar.screen
        anchors.centerIn: parent
        z: 2
    }
}
