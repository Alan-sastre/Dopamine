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

    readonly property int shownHeight: revealed ? fullHeight : (Settings.barAutohide ? 3 : fullHeight)
    // Mientras se pulsa algo que se puede arrastrar, la ventana ocupa toda la
    // pantalla: Hyprland corta el arrastre en cuanto el puntero sale de ella.
    property bool grabbing: false

    implicitHeight: grabbing ? screen.height : shownHeight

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

    // ── Arrastrar un módulo por la barra ─────────────────────────
    property string dragIcon: ""
    property real dragX: 0
    property var dragSpot: null

    function dragModule(id, x, icon) {
        bar.dragIcon = icon
        bar.dragX = x
        bar.dragSpot = bar.spotAt(id, x)
    }

    function dropModule(id) {
        const spot = bar.dragSpot
        bar.cancelDrag()
        if (spot) Settings.moveModule(id, spot.side, spot.index)
    }

    function cancelDrag() {
        bar.dragSpot = null
        bar.grabbing = false
    }

    // Hueco entre módulos más cercano a `x`. El índice no cuenta al propio
    // módulo, que se quita antes de colocarlo.
    function spotAt(id, x) {
        const empty = { left: bar.contentMarginX, center: bar.width / 2,
            right: bar.width - bar.contentMarginX }
        const sections = { left: leftSection, center: centerSection, right: rightSection }
        let best = null
        for (const side in sections) {
            const spots = []
            let index = 0
            for (let i = 0; i < sections[side].modules.count; i++) {
                const module = sections[side].modules.itemAt(i)
                if (!module || module.moduleId === id) continue
                if (module.visible) {
                    const start = module.mapToItem(content, 0, 0).x
                    spots.push({ side: side, index: index, x: start - 3 },
                        { side: side, index: index + 1, x: start + module.width + 3 })
                }
                index++
            }
            if (spots.length === 0) spots.push({ side: side, index: 0, x: empty[side] })
            for (const spot of spots)
                if (!best || Math.abs(spot.x - x) < Math.abs(best.x - x)) best = spot
        }
        return best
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
        x: bar.marginX
        y: content.y + bar.marginY
        width: parent.width - bar.marginX * 2
        height: content.height - bar.marginY * 2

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
        width: parent.width
        height: bar.shownHeight
        y: bar.atTop ? 0 : parent.height - height
        opacity: bar.revealed ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Colors.animFast } }

        LeftSection {
            id: leftSection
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
            id: rightSection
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
            id: centerSection
            screen: bar.screen
            barWindow: bar
            anchors.centerIn: parent
            z: 2
        }

        // Dónde caerá lo que se arrastra.
        Rectangle {
            visible: bar.dragSpot !== null
            x: Math.round((bar.dragSpot?.x ?? 0) - width / 2)
            anchors.verticalCenter: parent.verticalCenter
            width: 3
            height: Colors.barHeight - 8
            radius: 1.5
            color: Colors.barAccent
            z: 3
        }

        Rectangle {
            visible: bar.dragSpot !== null
            x: Math.max(0, Math.min(parent.width - width, bar.dragX - width / 2))
            anchors.verticalCenter: parent.verticalCenter
            width: height
            height: Math.max(20, Colors.barHeight - 6)
            radius: Colors.pill(height)
            color: Colors.barControl
            z: 4

            Image {
                anchors.centerIn: parent
                width: 16
                height: 16
                source: bar.dragIcon
                sourceSize: Qt.size(16, 16)
                fillMode: Image.PreserveAspectFit
            }
        }
    }
}
