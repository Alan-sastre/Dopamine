import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import "../../Config"
import "../../Services" as Svc

// Barra principal — una instancia por monitor.
// Soporta estilo integrado/flotante/cápsula, autoocultado y sombra.
PanelWindow {
    id: bar

    readonly property bool floating: Settings.barStyle !== "integrated"
    readonly property bool capsule:  Settings.barStyle === "capsule"
    readonly property bool atTop:    Settings.barPosition !== "bottom"
    readonly property int marginX:   floating ? Colors.barMarginX : 0
    readonly property int marginY:   floating ? Colors.barMarginY : 0
    readonly property int contentMarginX: marginX + Colors.barPadding
    readonly property int fullHeight: Colors.barHeight + (floating ? marginY * 2 : 0)
    readonly property bool bare: Settings.barSides === "bare"

    // Autoocultado: la ventana se queda como una franja de 3 px para poder
    // detectar el puntero; al entrar se revela y se vuelve a ocultar al salir.
    property bool revealed: !Settings.barAutohide

    implicitHeight: revealed ? fullHeight : (Settings.barAutohide ? 3 : fullHeight)

    anchors {
        top:    bar.atTop
        bottom: !bar.atTop
        left:   true
        right:  true
    }

    // Reservar el espacio de la barra para que las ventanas no la tapen.
    // Incluso con autoocultado: si el usuario pidió reservar espacio, las
    // ventanas no deben invadir la zona de la barra al ocultarse.
    // Espera a los ajustes para no nacer reservando el sitio de fábrica.
    visible: Settings.ready
    exclusiveZone: Settings.barReserveSpace ? fullHeight : 0

    IdleInhibitor {
        window: bar
        enabled: Svc.Idle.awake
    }

    HoverHandler {
        id: barHover
        onHoveredChanged: {
            if (hovered) {
                bar.revealed = true
                hideTimer.stop()
            } else if (Settings.barAutohide) {
                hideTimer.restart()
            }
        }
    }

    Timer {
        id: hideTimer
        interval: 450
        onTriggered: {
            if (!barHover.hovered && !Svc.UI.islandOpen
                    && !Svc.UI.launcherOpen && !Svc.UI.settingsOpen)
                bar.revealed = false
        }
    }

    Connections {
        target: Svc.UI
        function onIslandOpenChanged() { if (Svc.UI.islandOpen) bar.revealed = true }
        function onLauncherOpenChanged() { if (Svc.UI.launcherOpen) bar.revealed = true }
        function onSettingsOpenChanged() { if (Svc.UI.settingsOpen) bar.revealed = true }
    }

    Connections {
        target: Settings
        function onBarAutohideChanged() {
            bar.revealed = !Settings.barAutohide
            if (Settings.barAutohide) hideTimer.restart()
        }
    }

    color: "transparent"

    WlrLayershell.namespace:    "dopamine-bar"
    WlrLayershell.layer:        WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    // ── Sombra ───────────────────────────────────────────────────
    RectangularShadow {
        anchors.fill: background
        visible: Settings.barShadow && bar.floating && !bar.bare && bar.revealed
        radius: background.radius
        blur: 26
        // La sombra también se ve a través del fondo: se atenúa con él.
        color: Qt.rgba(0, 0, 0, 0.45 * Colors.bgTransparent.a)
        offset.x: 0
        offset.y: 6
        z: -1
    }

    // ── Fondo ────────────────────────────────────────────────────
    Rectangle {
        id: background
        anchors.fill: parent
        anchors.leftMargin:   bar.marginX
        anchors.rightMargin:  bar.marginX
        anchors.topMargin:    bar.marginY
        anchors.bottomMargin: bar.marginY

        visible: bar.revealed && !bar.bare
        opacity: bar.revealed ? 1 : 0
        color:  Colors.bgTransparent
        radius: bar.floating
            ? (bar.capsule ? height / 2 : Colors.barRadius)
            : 0
        border.width: bar.floating ? Colors.barBorderWidth : 0
        border.color: Colors.border

        Behavior on opacity { NumberAnimation { duration: Colors.animFast } }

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
    Item {
        id: content
        anchors.fill: parent
        opacity: bar.revealed ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Colors.animFast } }

        LeftSection {
            screen: bar.screen
            barWindow: bar
            anchors {
                left:           parent.left
                leftMargin:     bar.contentMarginX
                verticalCenter: parent.verticalCenter
            }
            z: 1
        }

        RightSection {
            screen: bar.screen
            barWindow: bar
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
            barWindow: bar
            anchors.centerIn: parent
            z: 2
        }
    }
}
