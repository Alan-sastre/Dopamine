import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import "../Config"
import "../Services" as Svc
import "controls"
import "panels"

// Isla dinámica: un solo panel que cambia de contenido según el módulo que
// se toca en la barra. Mantiene el espíritu de Impasto sin copiar su código.
PanelWindow {
    id: root

    readonly property var focusedScreen: {
        const fm = Hyprland.focusedMonitor
        if (fm)
            for (const s of Quickshell.screens)
                if (Hyprland.monitorFor(s) === fm) return s
        return Quickshell.screens.length > 0 ? Quickshell.screens[0] : null
    }

    readonly property bool atTop: Settings.barPosition !== "bottom"
    readonly property int barTotal: Colors.barHeight
        + (Settings.barStyle !== "integrated" ? Settings.effectiveBarMarginY * 2 : 0)
    readonly property string panelId: Svc.UI.islandPanel
    readonly property var titles: ({
        clock: "Calendario", system: "Sistema", processes: "Procesos",
        battery: "Batería", volume: "Audio", media: "Reproduciendo",
        github: "GitHub", clipboard: "Portapapeles", wallpaper: "Fondo de pantalla",
        notes: "Notas y tareas", pomodoro: "Pomodoro", weather: "Clima", vpn: "VPN",
        mouse: "Ratón", microphone: "Micrófono", updates: "Actualizaciones"
    })

    // El panel mide lo que mide su contenido: nada de alturas fijas que
    // recorten botones cuando cambia la escala de fuente o el contenido.
    readonly property int panelWidth: panelId === "home" ? 760
        : panelId === "notifications" ? 400
        : panelId === "media" ? 400
        : panelId === "github" ? 420
        : panelId === "clipboard" ? 400
        : panelId === "wallpaper" ? 560
        : panelId === "notes" ? 420
        : panelId === "pomodoro" ? 380
        : panelId === "weather" ? 420
        : panelId === "clock" ? 380
        : panelId === "processes" ? 760
        : 380
    readonly property int chromeHeight: 16 + header.height + 12 + 16
    readonly property int contentHeight: contentLoader.item
        ? contentLoader.item.implicitHeight : 0
    readonly property int maxHeight: Math.max(220,
        (root.focusedScreen ? root.focusedScreen.height : 1080)
            - root.barTotal - 32)
    readonly property int panelHeight: Math.min(root.maxHeight,
        Math.max(96, root.chromeHeight + root.contentHeight))
    // Si el panel viene de un módulo concreto, se coloca bajo ese módulo;
    // inicio y reloj siguen centrados.
    readonly property real panelX: Svc.UI.islandAnchorX >= 0
        ? Math.max(12, Math.min(root.width - root.panelWidth - 12,
            Svc.UI.islandAnchorX - root.panelWidth / 2))
        : (root.width - root.panelWidth) / 2

    screen: root.focusedScreen
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    visible: Svc.UI.islandOpen
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer:         WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace:     "dopamine-island"

    onVisibleChanged: {
        if (root.visible) {
            Svc.UI.calendarOffset = 0
            if (Colors.animations) {
                panel.opacity = 0
                panel.scale = 0.94
                openAnimation.restart()
            } else {
                panel.opacity = 1
                panel.scale = 1
            }
            focusScope.forceActiveFocus()
        }
        root.syncProcessesActive()
    }

    onPanelIdChanged: root.syncProcessesActive()
    Component.onCompleted: root.syncProcessesActive()

    function syncProcessesActive() {
        Svc.Processes.active = root.visible
            && (root.panelId === "system" || root.panelId === "processes")
    }

    Item {
        id: focusScope
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Svc.UI.islandBack()
    }

    MouseArea {
        anchors.fill: parent
        onClicked: Svc.UI.closeIsland()
    }

    RectangularShadow {
        anchors.fill: panel
        radius: panel.radius
        blur: 40
        color: Colors.shadow
        offset.x: 0
        offset.y: 10
        z: -1
    }

    Rectangle {
        id: panel
        width: root.panelWidth
        height: root.panelHeight
        radius: Colors.shapeSheet
        color: Colors.sheet
        clip: true
        opacity: 0
        scale: 0.94
        transformOrigin: root.atTop ? Item.Top : Item.Bottom

        Keys.onEscapePressed: Svc.UI.islandBack()

        x: root.panelX
        anchors.top: root.atTop ? parent.top : undefined
        anchors.bottom: root.atTop ? undefined : parent.bottom
        anchors.topMargin: root.atTop ? root.barTotal + 10 : 0
        anchors.bottomMargin: root.atTop ? 0 : root.barTotal + 10

        Behavior on x { NumberAnimation { duration: Colors.animations ? 180 : 0; easing.type: Easing.OutCubic } }
        Behavior on width { NumberAnimation { duration: Colors.animations ? 220 : 0; easing.type: Easing.OutCubic } }
        Behavior on height { NumberAnimation { duration: Colors.animations ? 240 : 0; easing.type: Easing.OutCubic } }

        ParallelAnimation {
            id: openAnimation
            NumberAnimation {
                target: panel; property: "opacity"
                from: 0; to: 1; duration: Colors.animations ? 140 : 0
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                target: panel; property: "scale"
                from: 0.94; to: 1; duration: Colors.animShape
                easing.type: Easing.OutBack; easing.overshoot: Colors.overshoot
            }
        }

        MouseArea { anchors.fill: parent }

        Item {
            id: header
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                margins: 16
            }
            height: 32

            ExpressiveButton {
                id: back
                visible: root.panelId !== "home"
                implicitHeight: 32
                icon: "󰁍"
                accessibleName: "Volver al inicio"
                onClicked: Svc.UI.openIsland("home")
            }

            Text {
                anchors.left: back.visible ? back.right : parent.left
                anchors.leftMargin: back.visible ? 12 : 4
                anchors.right: closeButton.left
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                text: root.panelId === "home" ? Svc.Clock.dateFull : root.titles[root.panelId]
                    ?? "Notificaciones"
                color: Colors.textStrong
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeLg
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }

            ExpressiveButton {
                id: closeButton
                anchors.right: parent.right
                implicitHeight: 32
                icon: "󰅖"
                iconPixelSize: 12
                accessibleName: "Cerrar"
                onClicked: Svc.UI.closeIsland()
            }
        }

        Loader {
            id: contentLoader
            anchors {
                top: header.bottom
                left: parent.left
                right: parent.right
                bottom: parent.bottom
                topMargin: 12
                leftMargin: 16
                rightMargin: 16
                bottomMargin: 16
            }
            sourceComponent: root.panelId === "home" ? homePanel
                : root.panelId === "clock" ? clockPanel
                : root.panelId === "system" ? systemPanel
                : root.panelId === "processes" ? processesPanel
                : root.panelId === "battery" ? batteryPanel
                : root.panelId === "volume" ? volumePanel
                : root.panelId === "media" ? mediaPanel
                : root.panelId === "github" ? githubPanel
                : root.panelId === "clipboard" ? clipboardPanel
                : root.panelId === "wallpaper" ? wallpaperPanel
                : root.panelId === "notes" ? notesPanel
                : root.panelId === "pomodoro" ? pomodoroPanel
                : root.panelId === "weather" ? weatherPanel
                : root.panelId === "vpn" ? vpnPanel
                : root.panelId === "mouse" ? mousePanel
                : root.panelId === "microphone" ? microphonePanel
                : root.panelId === "updates" ? updatesPanel
                : notificationsPanel
        }
    }

    // ── Paneles ─────────────────────────────────────────────────
    Component {
        id: homePanel
        HomePanel { maxHeight: root.maxHeight - root.chromeHeight }
    }
    Component { id: clockPanel; ClockPanel {} }
    Component { id: systemPanel; SystemPanel {} }
    Component { id: processesPanel; ProcessesPanel {} }
    Component { id: batteryPanel; BatteryPanel {} }
    Component { id: volumePanel; VolumePanel {} }
    Component { id: mediaPanel; MediaPanel {} }
    Component { id: githubPanel; GithubPanel {} }
    Component { id: clipboardPanel; ClipboardPanel {} }
    Component { id: wallpaperPanel; WallpaperPanel {} }
    Component { id: notesPanel; NotesPanel {} }
    Component { id: pomodoroPanel; PomodoroPanel {} }
    Component { id: weatherPanel; WeatherPanel {} }
    Component { id: vpnPanel; VpnPanel {} }
    Component { id: mousePanel; MousePanel {} }
    Component { id: microphonePanel; MicrophonePanel {} }
    Component { id: updatesPanel; UpdatesPanel {} }
    Component { id: notificationsPanel; NotificationsPanel { full: true } }
}
