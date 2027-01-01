pragma Singleton
import QtQuick
import Quickshell

// Estado del panel flotante que se abre junto a un módulo de la barra.
// La ventana vive en Widgets/BarPopover.qml; este servicio solo guarda
// qué panel está abierto, sobre qué pantalla y dónde debe colocarse.
Scope {
    id: root

    property bool open: false
    property string kind: ""
    property var screen: null
    property real anchorX: 0
    property real leftX: 0
    property real barExtent: 0
    property bool atTop: true

    readonly property int popupWidth: widthFor(root.kind)
    readonly property int gap: 8

    function widthFor(name) {
        switch (name) {
        case "media":         return 360
        case "volume":        return 320
        case "notifications": return 372
        case "clipboard":     return 400
        case "battery":       return 280
        case "mouse":         return 280
        case "vpn":           return 300
        case "tray":          return 300
        default:              return 320
        }
    }

    function show(name, targetScreen, centerX, extent, top) {
        if (root.open && root.kind === name) {
            root.close()
            return
        }
        const screenWidth = targetScreen ? targetScreen.width : 1920
        root.kind = name
        root.screen = targetScreen
        root.anchorX = centerX
        root.barExtent = extent
        root.atTop = top
        root.leftX = Math.max(12, Math.min(screenWidth - root.popupWidth - 12,
            centerX - root.popupWidth / 2))
        root.open = true
    }

    function toggle(name, targetScreen, centerX, extent, top) {
        root.show(name, targetScreen, centerX, extent, top)
    }

    function close() {
        root.open = false
    }

    function closeAll() {
        root.open = false
        root.kind = ""
    }
}
