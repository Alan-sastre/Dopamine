import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import QtQuick.Shapes
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import "../Config"
import "../Services" as Svc
import "./controls"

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

    // El panel mide lo que mide su contenido: nada de alturas fijas que
    // recorten botones cuando cambia la escala de fuente o el contenido.
    readonly property int panelWidth: panelId === "home" ? 660
        : panelId === "notifications" ? 400
        : panelId === "media" ? 400
        : panelId === "github" ? 420
        : panelId === "clipboard" ? 400
        : panelId === "wallpaper" ? 560
        : panelId === "notes" ? 420
        : panelId === "pomodoro" ? 380
        : panelId === "clock" ? 380
        : panelId === "processes" ? 760
        : 380
    readonly property int chromeHeight: 16 + header.height + 8 + 16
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

    property int calendarOffset: 0
    readonly property var calendarMonth: {
        const now = new Date()
        return new Date(now.getFullYear(), now.getMonth() + root.calendarOffset, 1)
    }
    readonly property string calendarMonthTitle: Svc.Clock.capitalize(
        Qt.locale(Settings.locale).toString(root.calendarMonth, "MMMM yyyy"))
    readonly property var calendarCells: root.calendarDays()
    readonly property var weekdayLabels: Settings.locale.startsWith("es")
        ? ["L", "M", "X", "J", "V", "S", "D"]
        : ["M", "T", "W", "T", "F", "S", "S"]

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
            root.calendarOffset = 0
            if (Colors.animations) {
                panel.opacity = 0
                panel.scale = 0.96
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

    function closeOrBack() {
        if (root.panelId !== "home") Svc.UI.openIsland("home")
        else Svc.UI.closeIsland()
    }

    function calendarDays() {
        const base = new Date()
        const first = new Date(base.getFullYear(), base.getMonth() + root.calendarOffset, 1)
        const offset = (first.getDay() + 6) % 7
        const total = new Date(first.getFullYear(), first.getMonth() + 1, 0).getDate()
        const cells = []
        for (let i = 0; i < offset; i++) cells.push(0)
        for (let d = 1; d <= total; d++) cells.push(d)
        while (cells.length % 7 !== 0) cells.push(0)
        return cells
    }

    function todayNumber() {
        return root.calendarOffset === 0 ? new Date().getDate() : -1
    }

    function monthStep(delta) {
        root.calendarOffset += delta
    }

    function githubColor(level) {
        if (level === null || level === undefined) return "transparent"
        if (level <= 0)
            return Qt.rgba(Colors.surface.r, Colors.surface.g, Colors.surface.b, 0.7)
        const alpha = 0.28 + level * 0.18
        return Qt.rgba(Colors.accent.r, Colors.accent.g, Colors.accent.b,
            Math.min(1, alpha))
    }

    IpcHandler {
        target: "calendar"

        function next(): void { root.monthStep(1) }
        function previous(): void { root.monthStep(-1) }
        function today(): void { root.calendarOffset = 0 }
    }

    Item {
        id: focusScope
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: root.closeOrBack()
    }

    MouseArea {
        anchors.fill: parent
        onClicked: Svc.UI.closeIsland()
    }

    RectangularShadow {
        anchors.fill: panel
        radius: panel.radius
        blur: 46
        color: Qt.rgba(0, 0, 0, 0.55)
        offset.x: 0
        offset.y: 16
        z: -1
    }

    Rectangle {
        id: panel
        width: root.panelWidth
        height: root.panelHeight
        radius: Math.max(18, Colors.radiusLg)
        color: Colors.menuSurface
        border.width: 1
        border.color: Qt.rgba(Colors.border.r, Colors.border.g, Colors.border.b, 0.5)
        clip: true
        opacity: 0
        scale: 0.96
        transformOrigin: Item.Top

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
                from: 0.96; to: 1; duration: Colors.animations ? 210 : 0
                easing.type: Easing.OutCubic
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
            height: 22

            Row {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                Text {
                    visible: root.panelId !== "home"
                    text: "󰁍"
                    color: backPointer.containsMouse ? Colors.accent : Colors.textMuted
                    font.family: Colors.iconFont
                    font.pixelSize: 14
                    anchors.verticalCenter: parent.verticalCenter

                    MouseArea {
                        id: backPointer
                        anchors.fill: parent
                        anchors.margins: -6
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Svc.UI.openIsland("home")
                    }
                }

                Text {
                    text: root.panelId === "home" ? "AHORA"
                        : root.panelId === "clock" ? "CALENDARIO"
                        : root.panelId === "system" ? "SISTEMA"
                        : root.panelId === "processes" ? "ADMINISTRADOR DE PROCESOS"
                        : root.panelId === "battery" ? "BATERÍA"
                        : root.panelId === "volume" ? "AUDIO"
                        : root.panelId === "media" ? "REPRODUCTOR"
                        : root.panelId === "github" ? "GITHUB"
                        : root.panelId === "clipboard" ? "PORTAPAPELES"
                        : root.panelId === "wallpaper" ? "FONDO"
                        : root.panelId === "notes" ? "NOTAS Y TAREAS"
                        : root.panelId === "pomodoro" ? "POMODORO"
                        : "NOTIFICACIONES"
                    color: Colors.accent
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    font.weight: Font.Bold
                    font.letterSpacing: 1.2
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 10

                Text {
                    text: Svc.Clock.dateShort
                    color: Colors.textMuted
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    id: closeButton
                    text: "󰅖"
                    color: closePointer.containsMouse ? Colors.red : Colors.textMuted
                    font.family: Colors.iconFont
                    font.pixelSize: 14
                    anchors.verticalCenter: parent.verticalCenter

                    MouseArea {
                        id: closePointer
                        anchors.fill: parent
                        anchors.margins: -6
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Svc.UI.closeIsland()
                    }
                }
            }
        }

        Loader {
            id: contentLoader
            anchors {
                top: header.bottom
                left: parent.left
                right: parent.right
                bottom: parent.bottom
                topMargin: 8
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
                : notificationsPanel
        }
    }

    // ── Inicio ──────────────────────────────────────────────────
    Component {
        id: homePanel
        Row {
            width: parent.width
            spacing: 16

            // Calendario del mes
            Column {
                width: 264
                spacing: 8

                Row {
                    width: parent.width
                    height: 24
                    spacing: 4

                    Text {
                        width: parent.width - 58
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.calendarMonthTitle
                        color: Colors.text
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeMd
                        font.weight: Font.Medium
                        elide: Text.ElideRight
                    }

                    Text {
                        text: "󰅁"
                        color: homePrev.containsMouse ? Colors.accent : Colors.textMuted
                        font.family: Colors.iconFont
                        font.pixelSize: 12
                        anchors.verticalCenter: parent.verticalCenter

                        MouseArea {
                            id: homePrev
                            anchors.fill: parent
                            anchors.margins: -4
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.monthStep(-1)
                        }
                    }

                    Text {
                        text: "󰅂"
                        color: homeNext.containsMouse ? Colors.accent : Colors.textMuted
                        font.family: Colors.iconFont
                        font.pixelSize: 12
                        anchors.verticalCenter: parent.verticalCenter

                        MouseArea {
                            id: homeNext
                            anchors.fill: parent
                            anchors.margins: -4
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.monthStep(1)
                        }
                    }
                }

                Row {
                    width: parent.width
                    spacing: 2

                    Repeater {
                        model: root.weekdayLabels

                        delegate: Text {
                            required property var modelData
                            width: 34
                            height: 18
                            text: modelData
                            color: Colors.textSubtle
                            font.family: Colors.fontUi
                            font.pixelSize: 9
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }

                Grid {
                    width: parent.width
                    columns: 7
                    columnSpacing: 2
                    rowSpacing: 2

                    Repeater {
                        model: root.calendarCells

                        delegate: Rectangle {
                            required property var modelData

                            readonly property bool today: modelData === root.todayNumber()

                            width: 34
                            height: 30
                            radius: 8
                            color: today ? Colors.accent : "transparent"

                            Text {
                                anchors.centerIn: parent
                                text: modelData === 0 ? "" : modelData
                                color: today ? Colors.bg : Colors.text
                                font.family: Colors.fontFamily
                                font.pixelSize: Colors.fontSizeSm
                                font.weight: today ? Font.Bold : Font.Normal
                            }
                        }
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 1
                    color: Colors.border
                    opacity: 0.4
                }

                Text {
                    width: parent.width
                    text: Svc.Clock.dateFull
                    color: Colors.textMuted
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    wrapMode: Text.WordWrap
                }
            }

            // Widgets del día
            Column {
                width: parent.width - 280
                spacing: 9

                Item {
                    width: parent.width
                    height: 38

                    Row {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 10

                        Text {
                            text: Svc.Clock.timeShort
                            color: Colors.text
                            font.family: Colors.fontFamily
                            font.pixelSize: 28
                            font.bold: true
                        }

                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 1

                            Text {
                                text: Svc.Clock.dateShort
                                color: Colors.text
                                font.family: Colors.fontUi
                                font.pixelSize: Colors.fontSizeSm
                            }

                            Text {
                                text: Settings.wallpaperSync && Wallpaper.ready
                                    ? "Paleta del fondo activa"
                                    : "Tema " + Themes.name(Settings.theme)
                                color: Colors.textMuted
                                font.family: Colors.fontUi
                                font.pixelSize: Colors.fontSizeXs
                            }
                        }
                    }

                    Row {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 10

                        Text {
                            text: "󰸉"
                            color: wallpaperPointer.containsMouse ? Colors.accent : Colors.textSubtle
                            font.family: Colors.iconFont
                            font.pixelSize: 14

                            MouseArea {
                                id: wallpaperPointer
                                anchors.fill: parent
                                anchors.margins: -5
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    Wallpaper.scan()
                                    Svc.UI.openIsland("wallpaper")
                                }
                            }
                        }

                        Text {
                            text: "󰃭"
                            color: calendarPointer.containsMouse ? Colors.accent : Colors.textSubtle
                            font.family: Colors.iconFont
                            font.pixelSize: 14

                            MouseArea {
                                id: calendarPointer
                                anchors.fill: parent
                                anchors.margins: -5
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Svc.UI.openIsland("clock")
                            }
                        }
                    }
                }

                Rectangle {
                    visible: Settings.islandShowMedia
                    width: parent.width
                    height: 46
                    radius: Colors.radiusSm
                    color: mediaPointer.containsMouse ? Colors.surface : Colors.overlay

                    Row {
                        anchors {
                            fill: parent
                            leftMargin: 8
                            rightMargin: 8
                        }
                        spacing: 8

                        MediaArt {
                            width: 30
                            height: 30
                            radius: 9
                            iconSize: 15
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        SoundWave {
                            width: Settings.mediaVisual === "wave" ? 14 : 0
                            height: 16
                            visible: width > 0
                            bars: 3
                            level: Svc.Audio.volume / 100
                            seed: Svc.Media.songSeed
                            active: Svc.Media.playing
                            barColor: Svc.Media.available ? Colors.accent : Colors.textSubtle
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Column {
                            width: parent.width - 30 - 8 - (Settings.mediaVisual === "wave" ? 22 : 0)
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 1

                            Text {
                                width: parent.width
                                text: Svc.Media.available
                                    ? (Svc.Media.title || "Reproduciendo")
                                    : "Sin reproducción"
                                color: Svc.Media.available ? Colors.text : Colors.textMuted
                                elide: Text.ElideRight
                                font.family: Colors.fontUi
                                font.pixelSize: Colors.fontSizeSm
                            }

                            Text {
                                width: parent.width
                                text: Svc.Media.available
                                    ? (Svc.Media.artist || Svc.Media.identity)
                                    : "Abre un reproductor MPRIS"
                                color: Colors.textMuted
                                elide: Text.ElideRight
                                font.family: Colors.fontUi
                                font.pixelSize: Colors.fontSizeXs
                            }
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: Svc.Media.playing ? "󰏤" : "󰐊"
                            color: Colors.textMuted
                            font.family: Colors.iconFont
                            font.pixelSize: 14
                        }
                    }

                    MouseArea {
                        id: mediaPointer
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Svc.UI.openIsland("media")
                    }
                }

                Row {
                    width: parent.width
                    spacing: 8

                    Stat {
                        width: Svc.SystemInfo.hasBattery ? (parent.width - 16) / 3
                            : (parent.width - 8) / 2
                        icon: "󰻠"
                        label: "CPU"
                        value: Math.round(Svc.SystemInfo.cpuUsage) + "%"
                        onClicked: Svc.UI.openIsland("system")
                    }

                    Stat {
                        width: Svc.SystemInfo.hasBattery ? (parent.width - 16) / 3
                            : (parent.width - 8) / 2
                        icon: "󰍛"
                        label: "RAM"
                        value: Math.round(Svc.SystemInfo.memUsage) + "%"
                        onClicked: Svc.UI.openIsland("system")
                    }

                    Stat {
                        visible: Svc.SystemInfo.hasBattery
                        width: visible ? (parent.width - 16) / 3 : 0
                        icon: Svc.SystemInfo.batteryIcon
                        label: "Batería"
                        value: Math.round(Svc.SystemInfo.batteryPercent) + "%"
                        onClicked: Svc.UI.openIsland("battery")
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 30
                    radius: Colors.radiusSm
                    color: volumePointer.containsMouse ? Colors.surface : "transparent"

                    Row {
                        anchors {
                            fill: parent
                            leftMargin: 8
                            rightMargin: 8
                        }
                        spacing: 8

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: Svc.Audio.icon
                            color: Svc.Audio.muted ? Colors.textMuted : Colors.text
                            font.family: Colors.iconFont
                            font.pixelSize: 14

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Svc.Audio.toggleMute()
                            }
                        }

                        Rectangle {
                            width: parent.width - 95
                            height: 4
                            radius: 2
                            color: Colors.surface
                            anchors.verticalCenter: parent.verticalCenter

                            Rectangle {
                                width: parent.width * (Svc.Audio.volume / 100)
                                height: 4
                                radius: 2
                                color: Colors.accent
                            }
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: Svc.Audio.volume + "%"
                            color: Colors.text
                            font.family: Colors.fontFamily
                            font.pixelSize: Colors.fontSizeXs
                        }
                    }

                    MouseArea {
                        id: volumePointer
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Svc.UI.openIsland("volume")
                    }
                }

                Rectangle {
                    visible: Settings.islandShowNotifications
                    width: parent.width
                    height: 32
                    radius: Colors.radiusSm
                    color: notifPointer.containsMouse ? Colors.surface : "transparent"
                    border.width: 1
                    border.color: Colors.border

                    Row {
                        anchors {
                            fill: parent
                            leftMargin: 8
                            rightMargin: 8
                        }
                        spacing: 7

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: Svc.Notifications.dnd ? "󰂛" : "󰂚"
                            color: Svc.Notifications.dnd ? Colors.yellow : Colors.textMuted
                            font.family: Colors.iconFont
                            font.pixelSize: 14
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - 80
                            text: Svc.Notifications.count === 0
                                ? "Sin notificaciones"
                                : Svc.Notifications.count === 1
                                    ? "1 notificación"
                                    : Svc.Notifications.count + " notificaciones"
                            color: Colors.text
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeXs
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: Svc.Notifications.dnd ? "No molestar" : "Abrir"
                            color: Colors.textMuted
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeXs
                        }
                    }

                    MouseArea {
                        id: notifPointer
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Svc.UI.openIsland("notifications")
                    }
                }

                Rectangle {
                    visible: Settings.islandShowClipboard
                    width: parent.width
                    height: 32
                    radius: Colors.radiusSm
                    color: clipboardPointer.containsMouse ? Colors.surface : "transparent"
                    border.width: 1
                    border.color: Colors.border

                    Row {
                        anchors {
                            fill: parent
                            leftMargin: 8
                            rightMargin: 8
                        }
                        spacing: 7

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "󰅍"
                            color: Colors.textMuted
                            font.family: Colors.iconFont
                            font.pixelSize: 14
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - 80
                            text: Svc.Clipboard.count > 0 && Svc.Clipboard.items[0]
                                ? Svc.Clipboard.items[0].preview
                                : "Portapapeles vacío"
                            color: Svc.Clipboard.count > 0 ? Colors.text : Colors.textMuted
                            elide: Text.ElideRight
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeXs
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Abrir"
                            color: Colors.textMuted
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeXs
                        }
                    }

                    MouseArea {
                        id: clipboardPointer
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Svc.UI.openIsland("clipboard")
                    }
                }

                Rectangle {
                    visible: Settings.islandShowGithub
                    width: parent.width
                    height: 32
                    radius: Colors.radiusSm
                    color: githubPointer.containsMouse ? Colors.surface : "transparent"
                    border.width: 1
                    border.color: Colors.border

                    Row {
                        anchors {
                            fill: parent
                            leftMargin: 8
                            rightMargin: 8
                        }
                        spacing: 7

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "󰊤"
                            color: Svc.Github.available ? Colors.accent : Colors.textMuted
                            font.family: Colors.iconFont
                            font.pixelSize: 14
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - 80
                            text: Svc.Github.available
                                ? Svc.Github.totalLabel + " contribuciones este año"
                                : "Actividad de GitHub"
                            color: Colors.text
                            elide: Text.ElideRight
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeXs
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Abrir"
                            color: Colors.textMuted
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeXs
                        }
                    }

                    MouseArea {
                        id: githubPointer
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Svc.UI.openIsland("github")
                    }
                }

                Row {
                    width: parent.width
                    spacing: 8

                    QuickAction {
                        width: (parent.width - 8) / 2
                        icon: "󰀻"
                        label: "Launcher"
                        onClicked: { Svc.UI.closeIsland(); Svc.UI.showLauncher() }
                    }

                    QuickAction {
                        width: (parent.width - 8) / 2
                        icon: "󰒓"
                        label: "Personalizar"
                        onClicked: { Svc.UI.closeIsland(); Svc.UI.showSettings() }
                    }
                }
            }
        }
    }

    // ── GitHub ──────────────────────────────────────────────────
    Component {
        id: githubPanel
        Column {
            width: parent.width
            spacing: 12

            Row {
                width: parent.width

                Column {
                    spacing: 2

                    Text {
                        text: Svc.Github.available ? Svc.Github.totalLabel : "—"
                        color: Colors.text
                        font.family: Colors.fontFamily
                        font.pixelSize: 26
                        font.bold: true
                    }

                    Text {
                        text: Svc.Github.loading && !Svc.Github.available
                            ? "Leyendo el perfil…" : "contribuciones este año"
                        color: Colors.textMuted
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                    }
                }

                Item { width: parent.width - 160; height: 1 }

                Text {
                    width: 150
                    anchors.verticalCenter: parent.verticalCenter
                    text: "@" + (Svc.Github.user || "—")
                    color: Colors.accent
                    elide: Text.ElideRight
                    horizontalAlignment: Text.AlignRight
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                }
            }

            Rectangle {
                width: parent.width
                height: 7 * 12 + 20
                radius: Colors.radiusSm
                color: Colors.overlay

                Column {
                    anchors.centerIn: parent
                    spacing: 9

                    Row {
                        spacing: 3

                        Repeater {
                            model: Svc.Github.weeks.slice(-30)

                            delegate: Column {
                                id: weekColumn
                                property var weekData: modelData
                                spacing: 3

                                Repeater {
                                    model: weekColumn.weekData

                                    delegate: Rectangle {
                                        width: 9
                                        height: 9
                                        radius: 2
                                        color: root.githubColor(modelData)
                                    }
                                }
                            }
                        }
                    }

                    Row {
                        spacing: 5

                        Text {
                            text: "Menos"
                            color: Colors.textSubtle
                            font.family: Colors.fontUi
                            font.pixelSize: 9
                        }

                        Repeater {
                            model: 5

                            delegate: Rectangle {
                                width: 9
                                height: 9
                                radius: 2
                                color: root.githubColor(index)
                            }
                        }

                        Text {
                            text: "Más"
                            color: Colors.textSubtle
                            font.family: Colors.fontUi
                            font.pixelSize: 9
                        }
                    }
                }

                Text {
                    visible: Svc.Github.weeks.length === 0
                    anchors.centerIn: parent
                    text: Svc.Github.loading ? "Cargando…"
                        : Svc.Github.userUnknown ? "Perfil no encontrado"
                        : "Sin datos"
                    color: Colors.textMuted
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                }
            }

            Row {
                width: parent.width
                spacing: 8

                GithubStat {
                    width: (parent.width - 16) / 3
                    label: "Racha"
                    value: Svc.Github.streak
                        + (Svc.Github.streak === 1 ? " día" : " días")
                }

                GithubStat {
                    width: (parent.width - 16) / 3
                    label: "Hoy"
                    value: String(Svc.Github.today)
                }

                GithubStat {
                    width: (parent.width - 16) / 3
                    label: "Récord"
                    value: String(Svc.Github.busiest)
                }
            }

            Text {
                visible: Svc.Github.reason === "network" && !Svc.Github.loading
                width: parent.width
                text: "No se pudo conectar con GitHub. Se reintentará solo."
                color: Colors.textMuted
                wrapMode: Text.WordWrap
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
            }
        }
    }

    // ── Portapapeles ────────────────────────────────────────────
    Component {
        id: clipboardPanel
        Column {
            id: clipboardContent
            width: parent.width
            spacing: 8
            property string copiedId: ""

            function copy(id) {
                Svc.Clipboard.copy(id)
                Svc.Toast.success("Elemento copiado al portapapeles")
                clipboardContent.copiedId = id
                copiedTimer.restart()
            }

            Rectangle {
                visible: Svc.Clipboard.count === 0
                width: parent.width
                height: 96
                radius: Colors.radiusSm
                color: Colors.overlay

                Column {
                    anchors.centerIn: parent
                    spacing: 6

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "󰅍"
                        color: Colors.textSubtle
                        font.family: Colors.iconFont
                        font.pixelSize: 22
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "Nada copiado todavía"
                        color: Colors.text
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeSm
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "Lo que copies aparecerá aquí."
                        color: Colors.textMuted
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                    }
                }
            }

            Repeater {
                model: Svc.Clipboard.items.slice(0, 6)

                delegate: Rectangle {
                    id: clipRow
                    required property var modelData
                    width: clipboardContent.width
                    height: 50
                    radius: Colors.radiusSm
                    color: rowPointer.containsMouse ? Colors.surface : Colors.overlay

                    Behavior on color { ColorAnimation { duration: Colors.animFast } }

                    MouseArea {
                        id: rowPointer
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: clipboardContent.copy(clipRow.modelData.id)
                    }

                    Row {
                        anchors {
                            fill: parent
                            leftMargin: 10
                            rightMargin: 6
                        }
                        spacing: 10

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: clipboardContent.copiedId === clipRow.modelData.id
                                ? "󰄬" : "󰅍"
                            color: clipboardContent.copiedId === clipRow.modelData.id
                                ? Colors.accent : Colors.textMuted
                            font.family: Colors.iconFont
                            font.pixelSize: 15
                        }

                        Column {
                            width: parent.width - 68
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 2

                            Text {
                                width: parent.width
                                text: clipRow.modelData.preview
                                color: Colors.text
                                elide: Text.ElideRight
                                font.family: Colors.fontUi
                                font.pixelSize: Colors.fontSizeSm
                            }

                            Text {
                                text: clipboardContent.copiedId === clipRow.modelData.id
                                    ? "Copiado" : Svc.Clipboard.ago(clipRow.modelData.time)
                                color: clipboardContent.copiedId === clipRow.modelData.id
                                    ? Colors.accent : Colors.textMuted
                                font.family: Colors.fontUi
                                font.pixelSize: Colors.fontSizeXs
                            }
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "✕"
                            color: deletePointer.containsMouse ? Colors.red : Colors.textSubtle
                            font.family: Colors.fontUi
                            font.pixelSize: 11

                            MouseArea {
                                id: deletePointer
                                anchors.fill: parent
                                anchors.margins: -6
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    Svc.Clipboard.removeItem(clipRow.modelData.id)
                                    Svc.Toast.info("Elemento eliminado del portapapeles")
                                }
                            }
                        }
                    }
                }
            }

            Row {
                visible: Svc.Clipboard.count > 0
                width: parent.width
                height: 22

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Svc.Clipboard.count
                        + (Svc.Clipboard.count === 1 ? " elemento" : " elementos")
                    color: Colors.textMuted
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                }

                Item { width: Math.max(8, parent.width - 190); height: 1 }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Vaciar historial"
                    color: clearPointer.containsMouse ? Colors.red : Colors.textMuted
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs

                    MouseArea {
                        id: clearPointer
                        anchors.fill: parent
                        anchors.margins: -4
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            Svc.Clipboard.clear()
                            Svc.Toast.info("Historial del portapapeles vaciado")
                        }
                    }
                }
            }

            Timer {
                id: copiedTimer
                interval: 1400
                onTriggered: clipboardContent.copiedId = ""
            }
        }
    }

    // ── Calendario ──────────────────────────────────────────────
    Component {
        id: clockPanel
        Column {
            width: parent.width
            spacing: 12

            Row {
                width: parent.width
                spacing: 10

                Text {
                    text: Svc.Clock.timeShort
                    color: Colors.text
                    font.family: Colors.fontFamily
                    font.pixelSize: 34
                    font.bold: true
                }

                Text {
                    text: Svc.Clock.dateFull
                    color: Colors.textMuted
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    width: parent.width - 100
                    wrapMode: Text.WordWrap
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            Row {
                width: parent.width
                height: 24
                spacing: 4

                Text {
                    width: parent.width - 120
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.calendarMonthTitle
                    color: Colors.text
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeMd
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                }

                Text {
                    visible: root.calendarOffset !== 0
                    text: "Hoy"
                    color: todayMouse.containsMouse ? Colors.accent : Colors.textMuted
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    anchors.verticalCenter: parent.verticalCenter

                    MouseArea {
                        id: todayMouse
                        anchors.fill: parent
                        anchors.margins: -4
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.calendarOffset = 0
                    }
                }

                Text {
                    text: "󰅁"
                    color: prevMouse.containsMouse ? Colors.accent : Colors.textMuted
                    font.family: Colors.iconFont
                    font.pixelSize: 13
                    anchors.verticalCenter: parent.verticalCenter

                    MouseArea {
                        id: prevMouse
                        anchors.fill: parent
                        anchors.margins: -4
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.monthStep(-1)
                    }
                }

                Text {
                    text: "󰅂"
                    color: nextMouse.containsMouse ? Colors.accent : Colors.textMuted
                    font.family: Colors.iconFont
                    font.pixelSize: 13
                    anchors.verticalCenter: parent.verticalCenter

                    MouseArea {
                        id: nextMouse
                        anchors.fill: parent
                        anchors.margins: -4
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.monthStep(1)
                    }
                }
            }

            Grid {
                width: parent.width
                columns: 7
                rows: 7
                columnSpacing: 0
                rowSpacing: 0

                Repeater {
                    model: ["L", "M", "X", "J", "V", "S", "D"]

                    Text {
                        required property string modelData
                        width: parent.width / 7
                        height: 24
                        text: modelData
                        color: Colors.textMuted
                        font.family: Colors.fontUi
                        font.pixelSize: 9
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }

                Repeater {
                    model: root.calendarCells

                    Rectangle {
                        required property int modelData
                        width: parent.width / 7
                        height: 30
                        radius: Colors.radiusSm
                        color: modelData === root.todayNumber() ? Colors.accent
                            : "transparent"

                        Text {
                            anchors.centerIn: parent
                            visible: modelData > 0
                            text: modelData > 0 ? modelData : ""
                            color: modelData === root.todayNumber() ? Colors.bg : Colors.text
                            font.family: Colors.fontFamily
                            font.pixelSize: Colors.fontSizeXs
                        }
                    }
                }
            }

            Text {
                width: parent.width
                text: Svc.Clock.dayOfWeek + " · " + Svc.Clock.dateFull
                color: Colors.textMuted
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }

    // ── Sistema ─────────────────────────────────────────────────
    Component {
        id: systemPanel
        Column {
            width: parent.width
            spacing: 10

            Gauge {
                width: parent.width
                label: "CPU"
                value: Math.round(Svc.SystemInfo.cpuUsage)
                ratio: Svc.SystemInfo.cpuUsage / 100
            }

            Gauge {
                width: parent.width
                label: "RAM"
                value: Math.round(Svc.SystemInfo.memUsage)
                ratio: Svc.SystemInfo.memUsage / 100
            }

            Gauge {
                width: parent.width
                visible: Svc.Gpu.available
                label: "GPU"
                value: Math.round(Svc.Gpu.usage)
                ratio: Svc.Gpu.usage / 100
            }

            Row {
                width: parent.width
                spacing: 8

                Stat {
                    width: Svc.SystemInfo.hasBattery
                        ? (parent.width - 8) / 2 : parent.width
                    icon: "󰍛"
                    label: "Memoria usada"
                    value: Math.round(Svc.SystemInfo.memUsedKb / 1024) + " MB"
                }

                Stat {
                    visible: Svc.SystemInfo.hasBattery
                    width: (parent.width - 8) / 2
                    icon: Svc.SystemInfo.batteryIcon
                    label: "Batería"
                    value: Math.round(Svc.SystemInfo.batteryPercent) + "%"
                    onClicked: Svc.UI.openIsland("battery")
                }
            }

            Row {
                width: parent.width
                spacing: 6

                Text {
                    text: "PROCESOS"
                    color: Colors.textMuted
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    font.weight: Font.DemiBold
                    font.letterSpacing: 1
                    anchors.verticalCenter: parent.verticalCenter
                }

                Item { width: Math.max(8, parent.width - 250); height: 1 }

                Text {
                    text: Svc.Processes.active ? "Actualizando…" : ""
                    color: Colors.textSubtle
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    text: "󰑐"
                    color: refreshProcs.containsMouse ? Colors.accent : Colors.textMuted
                    font.family: Colors.iconFont
                    font.pixelSize: 13
                    anchors.verticalCenter: parent.verticalCenter

                    MouseArea {
                        id: refreshProcs
                        anchors.fill: parent
                        anchors.margins: -4
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Svc.Processes.refresh()
                    }
                }

                Text {
                    text: "Ver todos ›"
                    color: allProcs.containsMouse ? Colors.accent : Colors.textMuted
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    font.weight: Font.Medium
                    anchors.verticalCenter: parent.verticalCenter

                    MouseArea {
                        id: allProcs
                        anchors.fill: parent
                        anchors.margins: -4
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Svc.UI.openIsland("processes")
                    }
                }
            }

            Column {
                width: parent.width
                spacing: 3

                Repeater {
                    model: Svc.Processes.items.slice(0, 6)

                    delegate: Rectangle {
                        required property var modelData

                        width: parent.width
                        height: 34
                        radius: Colors.radiusSm
                        color: procMouse.containsMouse ? Colors.surface : Colors.overlay

                        Row {
                            anchors.fill: parent
                            anchors.leftMargin: 9
                            anchors.rightMargin: 4
                            spacing: 6

                            Text {
                                width: parent.width - 144
                                text: modelData.name
                                color: Colors.text
                                font.family: Colors.fontUi
                                font.pixelSize: Colors.fontSizeXs
                                elide: Text.ElideRight
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Text {
                                width: 30
                                text: modelData.cpu + "%"
                                color: Colors.textMuted
                                font.family: Colors.fontFamily
                                font.pixelSize: 9
                                horizontalAlignment: Text.AlignRight
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Text {
                                width: 28
                                text: modelData.mem + "%"
                                color: Colors.textSubtle
                                font.family: Colors.fontFamily
                                font.pixelSize: 9
                                horizontalAlignment: Text.AlignRight
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Text {
                                text: "󰅖"
                                color: closeProc.containsMouse ? Colors.yellow : Colors.textMuted
                                opacity: Svc.Processes.canKill(modelData.pid) ? 1 : 0.35
                                font.family: Colors.iconFont
                                font.pixelSize: 12
                                anchors.verticalCenter: parent.verticalCenter

                                MouseArea {
                                    id: closeProc
                                    anchors.fill: parent
                                    anchors.margins: -4
                                    enabled: Svc.Processes.canKill(modelData.pid)
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Svc.Processes.terminate(modelData.pid)
                                }
                            }

                            Text {
                                text: "󰚃"
                                color: forceProc.containsMouse ? Colors.red : Colors.textMuted
                                opacity: Svc.Processes.canKill(modelData.pid) ? 1 : 0.35
                                font.family: Colors.iconFont
                                font.pixelSize: 12
                                anchors.verticalCenter: parent.verticalCenter

                                MouseArea {
                                    id: forceProc
                                    anchors.fill: parent
                                    anchors.margins: -4
                                    enabled: Svc.Processes.canKill(modelData.pid)
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Svc.Processes.forceKill(modelData.pid)
                                }
                            }
                        }

                        HoverHandler { id: procMouse }
                    }
                }

                Text {
                    width: parent.width
                    visible: Svc.Processes.items.length === 0
                    text: "Sin procesos"
                    color: Colors.textSubtle
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    horizontalAlignment: Text.AlignHCenter
                }
            }

            Row {
                width: parent.width
                spacing: 8

                QuickAction {
                    width: (parent.width - 8) / 2
                    icon: "󰒓"
                    label: "Ajustes"
                    onClicked: { Svc.UI.closeIsland(); Svc.UI.showSettings() }
                }

                QuickAction {
                    width: (parent.width - 8) / 2
                    icon: "󰅖"
                    label: "Cerrar"
                    onClicked: Svc.UI.closeIsland()
                }
            }
        }
    }

    // ── Administrador de procesos ───────────────────────────────
    Component {
        id: processesPanel
        Column {
            id: procRoot
            width: parent.width
            spacing: 10

            property string query: ""
            property string sortKey: "cpu"
            property bool sortDesc: true
            property int selectedPid: -1

            readonly property var selected: {
                if (procRoot.selectedPid <= 0)
                    return null
                for (const item of Svc.Processes.items) {
                    if (item.pid === procRoot.selectedPid)
                        return item
                }
                return null
            }

            readonly property var rows: {
                const q = procRoot.query.trim().toLowerCase()
                let list = Svc.Processes.items.slice()
                if (q.length > 0) {
                    list = list.filter(item =>
                        item.name.toLowerCase().includes(q)
                        || String(item.pid).includes(q)
                        || item.user.toLowerCase().includes(q))
                }
                const key = procRoot.sortKey
                const direction = procRoot.sortDesc ? -1 : 1
                list.sort((a, b) => {
                    if (key === "name")
                        return a.name.localeCompare(b.name) * direction
                    if (key === "pid")
                        return (a.pid - b.pid) * direction
                    if (key === "user")
                        return a.user.localeCompare(b.user) * direction
                    if (key === "mem")
                        return (a.memMb - b.memMb) * direction
                    return (a.cpu - b.cpu) * direction
                })
                return list
            }

            onRowsChanged: {
                if (procRoot.selectedPid > 0 && procRoot.selected === null)
                    procRoot.selectedPid = -1
            }

            function sortBy(key) {
                if (procRoot.sortKey === key) {
                    procRoot.sortDesc = !procRoot.sortDesc
                } else {
                    procRoot.sortKey = key
                    procRoot.sortDesc = key !== "name" && key !== "user"
                }
                procList.positionViewAtBeginning()
            }

            function formatMemory(mb) {
                if (!isFinite(mb))
                    return "0 MB"
                return mb >= 1024 ? (mb / 1024).toFixed(1) + " GB"
                    : Math.max(1, Math.round(mb)) + " MB"
            }

            function selectRow(pid) {
                procRoot.selectedPid = procRoot.selectedPid === pid ? -1 : pid
                Svc.Processes.actionMessage = ""
            }

            Component.onCompleted: procSearch.forceActiveFocus()

            Row {
                width: parent.width
                spacing: 8

                Stat {
                    width: (parent.width - 16) / 3
                    icon: "󰒓"
                    label: "Procesos"
                    value: String(Svc.Processes.items.length)
                }

                Stat {
                    width: (parent.width - 16) / 3
                    icon: "󰻠"
                    label: "CPU"
                    value: Math.round(Svc.SystemInfo.cpuUsage) + "%"
                }

                Stat {
                    width: (parent.width - 16) / 3
                    icon: "󰍛"
                    label: "RAM"
                    value: Math.round(Svc.SystemInfo.memUsage) + "%"
                }
            }

            Row {
                width: parent.width
                spacing: 8

                Rectangle {
                    width: parent.width - 124
                    height: 34
                    radius: Colors.radiusSm
                    color: Colors.overlay
                    border.width: procSearch.activeFocus ? 1 : 0
                    border.color: Colors.accent

                    TextInput {
                        id: procSearch
                        anchors {
                            fill: parent
                            leftMargin: 11
                            rightMargin: 30
                        }
                        verticalAlignment: TextInput.AlignVCenter
                        color: Colors.text
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeSm
                        selectionColor: Colors.accent
                        selectedTextColor: Colors.bg
                        clip: true

                        onTextChanged: {
                            procRoot.query = text
                            procList.positionViewAtBeginning()
                        }

                        Keys.onEscapePressed: {
                            if (procSearch.text.length > 0)
                                procSearch.text = ""
                            else
                                Svc.UI.closeIsland()
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: parent.text.length === 0
                            text: "Buscar proceso, PID o usuario…"
                            color: Colors.textSubtle
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeSm
                        }
                    }

                    Text {
                        visible: procSearch.text.length > 0
                        anchors {
                            right: parent.right
                            rightMargin: 10
                            verticalCenter: parent.verticalCenter
                        }
                        text: "󰅖"
                        color: clearSearch.containsMouse ? Colors.accent : Colors.textMuted
                        font.family: Colors.iconFont
                        font.pixelSize: 12

                        MouseArea {
                            id: clearSearch
                            anchors.fill: parent
                            anchors.margins: -5
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                procSearch.text = ""
                                procSearch.forceActiveFocus()
                            }
                        }
                    }
                }

                QuickAction {
                    width: 116
                    height: 34
                    icon: "󰑐"
                    label: Svc.Processes.refreshing ? "…" : "Actualizar"
                    onClicked: Svc.Processes.refresh()
                }
            }

            Rectangle {
                width: parent.width
                height: 26
                radius: 6
                color: "transparent"
                border.width: 1
                border.color: Qt.rgba(Colors.border.r, Colors.border.g, Colors.border.b, 0.25)

                Row {
                    id: procHeaderRow
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    spacing: 8

                    Repeater {
                        model: [
                            { key: "name", title: "Nombre", width: procHeaderRow.width - 338, align: Text.AlignLeft },
                            { key: "pid", title: "PID", width: 62, align: Text.AlignLeft },
                            { key: "user", title: "Usuario", width: 80, align: Text.AlignLeft },
                            { key: "cpu", title: "CPU", width: 70, align: Text.AlignRight },
                            { key: "mem", title: "Memoria", width: 94, align: Text.AlignRight }
                        ]

                        delegate: Text {
                            required property var modelData
                            id: headerLabel

                            width: modelData.width
                            height: procHeaderRow.height
                            text: modelData.title + (procRoot.sortKey === modelData.key
                                ? (procRoot.sortDesc ? " ▼" : " ▲") : "")
                            color: headerHover.hovered || procRoot.sortKey === modelData.key
                                ? Colors.accent : Colors.textMuted
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeXs
                            font.weight: Font.DemiBold
                            font.letterSpacing: 0.6
                            horizontalAlignment: modelData.align
                            verticalAlignment: Text.AlignVCenter
                            elide: Text.ElideRight

                            HoverHandler { id: headerHover }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: procRoot.sortBy(modelData.key)
                            }
                        }
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 360
                radius: Colors.radiusSm
                color: "transparent"
                border.width: 1
                border.color: Qt.rgba(Colors.border.r, Colors.border.g, Colors.border.b, 0.25)
                clip: true

                ListView {
                    id: procList
                    anchors.fill: parent
                    anchors.margins: 4
                    clip: true
                    spacing: 3
                    boundsBehavior: Flickable.StopAtBounds
                    model: procRoot.rows

                    ScrollBar.vertical: ScrollBar {
                        id: procBar
                        policy: ScrollBar.AsNeeded
                        width: 9
                        rightPadding: 3

                        contentItem: Rectangle {
                            implicitWidth: 4
                            radius: 2
                            color: Colors.textSubtle
                            opacity: procBar.pressed ? 0.95 : 0.65

                            Behavior on opacity { NumberAnimation { duration: Colors.animFast } }
                        }

                        background: Rectangle { color: "transparent" }
                    }

                    delegate: Rectangle {
                        required property var modelData
                        readonly property bool selected: procRoot.selectedPid === modelData.pid

                        width: procList.width
                        height: 32
                        radius: 6
                        color: selected
                            ? Qt.rgba(Colors.accent.r, Colors.accent.g, Colors.accent.b, 0.18)
                            : rowHover.hovered ? Colors.surface : Colors.overlay
                        border.width: selected ? 1 : 0
                        border.color: Qt.rgba(Colors.accent.r, Colors.accent.g, Colors.accent.b, 0.55)

                        HoverHandler { id: rowHover }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: procRoot.selectRow(modelData.pid)
                        }

                        Row {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            spacing: 8

                            Text {
                                width: parent.width - 338
                                text: modelData.name
                                color: Svc.Processes.canKill(modelData.pid)
                                    ? Colors.text : Colors.textMuted
                                font.family: Colors.fontUi
                                font.pixelSize: Colors.fontSizeXs
                                elide: Text.ElideRight
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Text {
                                width: 62
                                text: modelData.pid
                                color: Colors.textMuted
                                font.family: Colors.fontFamily
                                font.pixelSize: 9
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Text {
                                width: 80
                                text: modelData.user
                                color: Colors.textSubtle
                                font.family: Colors.fontUi
                                font.pixelSize: Colors.fontSizeXs
                                elide: Text.ElideRight
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Text {
                                width: 70
                                text: modelData.cpu.toFixed(1) + "%"
                                color: modelData.cpu >= 50 ? Colors.red : Colors.textMuted
                                font.family: Colors.fontFamily
                                font.pixelSize: 9
                                horizontalAlignment: Text.AlignRight
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Text {
                                width: 94
                                text: procRoot.formatMemory(modelData.memMb)
                                color: Colors.textMuted
                                font.family: Colors.fontFamily
                                font.pixelSize: 9
                                horizontalAlignment: Text.AlignRight
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }
                    }
                }

                Text {
                    anchors.centerIn: parent
                    visible: procRoot.rows.length === 0
                    text: Svc.Processes.ready ? "Sin resultados" : "Cargando procesos…"
                    color: Colors.textSubtle
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeSm
                }
            }

            Rectangle {
                width: parent.width
                height: 58
                radius: Colors.radiusSm
                color: Colors.overlay
                border.width: 1
                border.color: Qt.rgba(Colors.border.r, Colors.border.g, Colors.border.b, 0.35)

                Row {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 10

                    Column {
                        width: parent.width - 256
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2

                        Text {
                            width: parent.width
                            text: procRoot.selected
                                ? procRoot.selected.name : "Selecciona un proceso"
                            color: Colors.text
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeSm
                            font.weight: Font.Medium
                            elide: Text.ElideRight
                        }

                        Text {
                            width: parent.width
                            text: procRoot.selected
                                ? "PID " + procRoot.selected.pid + " · " + procRoot.selected.user
                                    + (Svc.Processes.canKill(procRoot.selected.pid)
                                        ? " · Finalizar envía SIGTERM" : " · protegido")
                                : "Haz clic en una fila para gestionarla"
                            color: Colors.textMuted
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeXs
                            elide: Text.ElideRight
                        }
                    }

                    Repeater {
                        model: [
                            { action: "term", icon: "󰅖", title: "Finalizar", tint: Colors.yellow, width: 108 },
                            { action: "kill", icon: "󰚃", title: "Forzar cierre", tint: Colors.red, width: 128 }
                        ]

                        delegate: Rectangle {
                            required property var modelData
                            readonly property bool available: procRoot.selected !== null
                                && Svc.Processes.canKill(procRoot.selected.pid)

                            width: modelData.width
                            height: 34
                            radius: Colors.radiusSm
                            enabled: available
                            color: !available ? "transparent"
                                : procButtonMouse.containsMouse
                                    ? Qt.rgba(modelData.tint.r, modelData.tint.g, modelData.tint.b, 0.2)
                                    : Qt.rgba(modelData.tint.r, modelData.tint.g, modelData.tint.b, 0.08)
                            border.width: 1
                            border.color: available
                                ? Qt.rgba(modelData.tint.r, modelData.tint.g, modelData.tint.b, 0.45)
                                : Qt.rgba(Colors.border.r, Colors.border.g, Colors.border.b, 0.35)
                            opacity: available ? 1 : 0.4

                            Row {
                                anchors.centerIn: parent
                                spacing: 6

                                Text {
                                    text: modelData.icon
                                    color: modelData.tint
                                    font.family: Colors.iconFont
                                    font.pixelSize: 12
                                }

                                Text {
                                    text: modelData.title
                                    color: Colors.text
                                    font.family: Colors.fontUi
                                    font.pixelSize: Colors.fontSizeXs
                                    font.weight: Font.Medium
                                }
                            }

                            MouseArea {
                                id: procButtonMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (modelData.action === "term")
                                        Svc.Processes.terminate(procRoot.selected.pid)
                                    else
                                        Svc.Processes.forceKill(procRoot.selected.pid)
                                }
                            }
                        }
                    }
                }
            }

            Text {
                width: parent.width
                visible: Svc.Processes.actionMessage.length > 0
                text: Svc.Processes.actionMessage
                color: Svc.Processes.actionFailed ? Colors.red : Colors.textMuted
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                elide: Text.ElideRight
            }
        }
    }

    // ── Batería ─────────────────────────────────────────────────
    Component {
        id: batteryPanel
        Column {
            width: parent.width
            spacing: 12

            Row {
                width: parent.width
                spacing: 14

                Text {
                    text: Svc.SystemInfo.hasBattery ? Svc.SystemInfo.batteryIcon : "󰚥"
                    color: Colors.accent
                    font.family: Colors.iconFont
                    font.pixelSize: 42
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2

                    Text {
                        text: Svc.SystemInfo.hasBattery
                            ? Math.round(Svc.SystemInfo.batteryPercent) + "%"
                            : "—"
                        color: Colors.text
                        font.family: Colors.fontFamily
                        font.pixelSize: 28
                        font.bold: true
                    }

                    Text {
                        text: Svc.SystemInfo.hasBattery
                            ? (Svc.SystemInfo.batteryCharging ? "Cargando"
                                : Svc.SystemInfo.batteryFull ? "Carga completa" : "Descargando")
                            : "Sin batería detectada"
                        color: Colors.textMuted
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeSm
                    }
                }
            }

            Gauge {
                width: parent.width
                label: "Nivel"
                value: Math.round(Svc.SystemInfo.batteryPercent)
                ratio: Svc.SystemInfo.batteryPercent / 100
            }

            Text {
                width: parent.width
                text: "UPower · " + (Svc.SystemInfo.hasBattery
                    ? "batería del sistema" : "sin batería detectada")
                color: Colors.textMuted
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
            }
        }
    }

    // ── Volumen ─────────────────────────────────────────────────
    Component {
        id: volumePanel
        Column {
            width: parent.width
            spacing: 12

            Row {
                width: parent.width
                spacing: 12

                Text {
                    text: Svc.Audio.icon
                    color: Svc.Audio.muted ? Colors.textMuted : Colors.accent
                    font.family: Colors.iconFont
                    font.pixelSize: 34
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2

                    Text {
                        text: Svc.Audio.ready ? Svc.Audio.volume + "%" : "—"
                        color: Colors.text
                        font.family: Colors.fontFamily
                        font.pixelSize: 28
                        font.bold: true
                    }

                    Text {
                        text: Svc.Audio.sinkName || "Salida de audio"
                        color: Colors.textMuted
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                        elide: Text.ElideRight
                        width: parent.width
                    }
                }
            }

            VolumeSlider {
                width: parent.width
                height: 34
            }

            Row {
                width: parent.width
                spacing: 8

                QuickAction {
                    width: (parent.width - 8) / 2
                    icon: Svc.Audio.muted ? "󰖁" : "󰕾"
                    label: Svc.Audio.muted ? "Activar" : "Silenciar"
                    onClicked: Svc.Audio.toggleMute()
                }

                QuickAction {
                    width: (parent.width - 8) / 2
                    icon: "󰒓"
                    label: "Ajustes"
                    onClicked: { Svc.UI.closeIsland(); Svc.UI.showSettings() }
                }
            }
        }
    }

    // ── Reproductor ─────────────────────────────────────────────
    Component {
        id: mediaPanel
        Column {
            width: parent.width
            spacing: 10

            Row {
                width: parent.width
                spacing: 12

                MediaArt {
                    width: 64
                    height: 64
                    radius: Colors.radiusSm
                    iconSize: 26
                    anchors.verticalCenter: parent.verticalCenter
                }

                Column {
                    width: parent.width - 78
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2

                    Text {
                        width: parent.width
                        text: Svc.Media.available ? (Svc.Media.title || "Sin título") : "Sin reproducción"
                        color: Colors.text
                        elide: Text.ElideRight
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeMd
                        font.weight: Font.Medium
                    }

                    Text {
                        width: parent.width
                        text: Svc.Media.available ? (Svc.Media.artist || "Artista desconocido") : "Abre un reproductor MPRIS"
                        color: Colors.textMuted
                        elide: Text.ElideRight
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                    }

                    Text {
                        width: parent.width
                        text: Svc.Media.available
                            ? (Svc.Media.album || "Álbum desconocido")
                            : ""
                        color: Colors.textSubtle
                        elide: Text.ElideRight
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                    }

                    SoundWave {
                        visible: Settings.mediaVisual === "wave"
                        width: 54
                        height: 12
                        bars: 4
                        level: Svc.Audio.volume / 100
                        seed: Svc.Media.songSeed
                        active: Svc.Media.playing
                    }
                }
            }

            Item {
                width: parent.width
                height: 16

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    height: 4
                    radius: 2
                    color: Colors.surface
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width * Svc.Media.progress
                    height: 4
                    radius: 2
                    color: Colors.accent
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: mouse => Svc.Media.seek(mouse.x / width)
                }
            }

            Row {
                width: parent.width
                spacing: 10

                ActionIcon {
                    icon: "󰒮"
                    available: Svc.Media.player !== null && Svc.Media.player.canGoPrevious
                    onClicked: Svc.Media.previous()
                }

                ActionIcon {
                    icon: Svc.Media.playing ? "󰏤" : "󰐊"
                    available: Svc.Media.player !== null && Svc.Media.player.canTogglePlaying
                    onClicked: Svc.Media.toggle()
                }

                ActionIcon {
                    icon: "󰒭"
                    available: Svc.Media.player !== null && Svc.Media.player.canGoNext
                    onClicked: Svc.Media.next()
                }

                Item { width: parent.width - 150; height: 1 }

                Text {
                    text: Svc.Media.identity
                    color: Colors.textMuted
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                    width: 110
                    horizontalAlignment: Text.AlignRight
                }
            }
        }
    }

    // ── Fondo de pantalla ──────────────────────────────────────
    Component {
        id: wallpaperPanel
        Column {
            width: parent.width
            spacing: 12

            Text {
                width: parent.width
                text: "Elige un fondo. Se aplicará con una transición animada."
                color: Colors.textMuted
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeSm
                wrapMode: Text.WordWrap
            }

            Row {
                width: parent.width
                height: 28

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Wallpaper.images.length + (Wallpaper.images.length === 1
                        ? " fondo encontrado" : " fondos encontrados")
                    color: Colors.textSubtle
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                }

                Item { width: parent.width - 190; height: 1 }

                Rectangle {
                    width: 90
                    height: 26
                    radius: Colors.radiusSm
                    color: refreshWallpaper.containsMouse ? Colors.overlay : Colors.surface

                    Behavior on color { ColorAnimation { duration: Colors.animFast } }

                    Text {
                        anchors.centerIn: parent
                        text: Wallpaper.scanning ? "Buscando…" : "Recargar"
                        color: Colors.textMuted
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                    }

                    MouseArea {
                        id: refreshWallpaper
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Wallpaper.scan()
                    }
                }
            }

            Flickable {
                width: parent.width
                height: Math.min(352, wallpaperGrid.implicitHeight)
                contentWidth: width
                contentHeight: wallpaperGrid.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Grid {
                    id: wallpaperGrid
                    width: parent.width
                    columns: 3
                    spacing: 8

                    Repeater {
                        model: Wallpaper.images

                        delegate: Rectangle {
                            required property string modelData

                            readonly property bool current: Wallpaper.path === modelData
                            readonly property bool applying: Wallpaper.pendingPath === modelData
                                && Wallpaper.applying

                            width: (wallpaperGrid.width - wallpaperGrid.spacing * 2) / 3
                            height: 88
                            radius: Colors.radiusSm
                            color: Colors.overlay
                            clip: true
                            border.width: current ? 2 : 1
                            border.color: current ? Colors.accent : Colors.border

                            Image {
                                anchors.fill: parent
                                source: modelData
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                cache: false
                                sourceSize.width: 340
                                sourceSize.height: 200
                            }

                            Rectangle {
                                anchors.fill: parent
                                color: Qt.rgba(0, 0, 0, 0.35)
                                visible: tilePointer.containsMouse || parent.current
                            }

                            Text {
                                anchors.centerIn: parent
                                text: parent.applying ? "Aplicando…" : ""
                                color: Colors.text
                                font.family: Colors.fontUi
                                font.pixelSize: Colors.fontSizeXs
                                font.weight: Font.Medium
                            }

                            Text {
                                anchors {
                                    left: parent.left
                                    bottom: parent.bottom
                                    margins: 6
                                }
                                width: parent.width - 12
                                text: modelData.split("/").pop()
                                color: Colors.text
                                elide: Text.ElideMiddle
                                font.family: Colors.fontUi
                                font.pixelSize: 9
                                opacity: tilePointer.containsMouse ? 1 : 0

                                Behavior on opacity { NumberAnimation { duration: Colors.animFast } }
                            }

                            MouseArea {
                                id: tilePointer
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Wallpaper.apply(modelData)
                            }
                        }
                    }
                }
            }

            Text {
                width: parent.width
                text: Wallpaper.images.length === 0
                    ? "No se encontraron imágenes en ~/Descargas/Wallpapers ni en las otras carpetas conocidas."
                    : (Wallpaper.applying ? "Aplicando el nuevo fondo…"
                        : Wallpaper.images.length > 9
                            ? "Desliza para ver más · se aplica con una transición animada"
                            : "Se aplica con una transición animada")
                color: Wallpaper.images.length === 0 ? Colors.yellow : Colors.textSubtle
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                wrapMode: Text.WordWrap
            }
        }
    }

    // ── Notificaciones ──────────────────────────────────────────
    Component {
        id: notificationsPanel
        Column {
            width: parent.width
            spacing: 11

            Row {
                width: parent.width
                spacing: 11

                Rectangle {
                    width: 40
                    height: 40
                    radius: 13
                    color: Qt.rgba((Svc.Notifications.dnd ? Colors.yellow : Colors.accent).r,
                        (Svc.Notifications.dnd ? Colors.yellow : Colors.accent).g,
                        (Svc.Notifications.dnd ? Colors.yellow : Colors.accent).b, 0.16)

                    Text {
                        anchors.centerIn: parent
                        text: Svc.Notifications.dnd ? "󰂛" : "󰂚"
                        color: Svc.Notifications.dnd ? Colors.yellow : Colors.accent
                        font.family: Colors.iconFont
                        font.pixelSize: 19
                    }
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2

                    Text {
                        text: Svc.Notifications.count === 1
                            ? "1 notificación"
                            : Svc.Notifications.count + " notificaciones"
                        color: Colors.text
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeMd
                        font.weight: Font.Medium
                    }

                    Text {
                        text: Svc.Notifications.dnd ? "No molestar activo"
                            : "Centro nativo de Dopamine"
                        color: Svc.Notifications.dnd ? Colors.yellow : Colors.textMuted
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                    }
                }

                Item { width: parent.width - 250; height: 1 }

                Rectangle {
                    width: 74
                    height: 26
                    radius: 13
                    color: dndMouse.containsMouse ? Colors.surface : Colors.overlay
                    border.width: 1
                    border.color: Svc.Notifications.dnd ? Colors.yellow : Colors.border

                    Text {
                        anchors.centerIn: parent
                        text: Svc.Notifications.dnd ? "DND ON" : "DND"
                        color: Svc.Notifications.dnd ? Colors.yellow : Colors.textMuted
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                    }

                    MouseArea {
                        id: dndMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Svc.Notifications.toggleDnd()
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 64
                radius: Colors.radius
                color: Colors.overlay
                visible: Svc.Notifications.items.length === 0

                Row {
                    anchors.centerIn: parent
                    spacing: 8

                    Text {
                        text: "󰂜"
                        color: Colors.textSubtle
                        font.family: Colors.iconFont
                        font.pixelSize: 17
                    }

                    Text {
                        text: "Sin notificaciones por ahora"
                        color: Colors.textMuted
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeSm
                    }
                }
            }

            Column {
                width: parent.width
                spacing: 8
                visible: Svc.Notifications.items.length > 0

                Repeater {
                    model: Svc.Notifications.items.slice(0, 5)

                    delegate: NotificationCard {
                        required property var modelData

                        notification: modelData
                        compact: false
                        onDismissRequested: Svc.Notifications.dismiss(modelData.id)
                    }
                }
            }

            Text {
                width: parent.width
                visible: Svc.Notifications.items.length > 5
                text: "+" + (Svc.Notifications.items.length - 5) + " notificaciones más"
                color: Colors.textSubtle
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                horizontalAlignment: Text.AlignHCenter
            }

            Row {
                width: parent.width
                spacing: 8

                QuickAction {
                    width: (parent.width - 8) / 2
                    icon: Svc.Notifications.dnd ? "󰂛" : "󰂚"
                    label: Svc.Notifications.dnd ? "Desactivar DND" : "No molestar"
                    onClicked: Svc.Notifications.toggleDnd()
                }

                QuickAction {
                    width: (parent.width - 8) / 2
                    icon: "󰆴"
                    label: "Limpiar"
                    onClicked: Svc.Notifications.clearAll()
                }
            }
        }
    }

    // ── Notas y tareas ──────────────────────────────────────────
    Component {
        id: notesPanel
        Column {
            id: notesRoot

            property bool trashMode: false

            width: parent.width
            spacing: 10

            Component.onCompleted: if (!notesRoot.trashMode) noteInput.forceActiveFocus()

            Row {
                width: parent.width
                spacing: 6

                Repeater {
                    model: [
                        { trash: false, label: "Tareas", count: Svc.Notes.count },
                        { trash: true, label: "Papelera", count: Svc.Notes.trashCount }
                    ]

                    delegate: Rectangle {
                        required property var modelData

                        width: (parent.width - 6) / 2
                        height: 32
                        radius: Colors.radiusSm
                        color: notesRoot.trashMode === modelData.trash
                            ? Qt.rgba(Colors.accent.r, Colors.accent.g, Colors.accent.b, 0.14)
                            : notesTabMouse.containsMouse ? Colors.overlay : "transparent"
                        border.width: 1
                        border.color: notesRoot.trashMode === modelData.trash
                            ? Colors.accent : Colors.border

                        Row {
                            anchors.centerIn: parent
                            spacing: 6

                            Text {
                                text: modelData.label
                                color: notesRoot.trashMode === modelData.trash ? Colors.text : Colors.textMuted
                                font.family: Colors.fontUi
                                font.pixelSize: Colors.fontSizeXs
                                font.weight: Font.Medium
                            }

                            Text {
                                text: modelData.count
                                color: Colors.textSubtle
                                font.family: Colors.fontFamily
                                font.pixelSize: Colors.fontSizeXs
                            }
                        }

                        MouseArea {
                            id: notesTabMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                notesRoot.trashMode = modelData.trash
                                if (!modelData.trash) noteInput.forceActiveFocus()
                            }
                        }
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 40
                radius: Colors.radiusSm
                color: Colors.overlay
                border.width: noteInput.activeFocus ? 1 : 0
                border.color: Colors.accent
                visible: !notesRoot.trashMode

                TextInput {
                    id: noteInput
                    anchors {
                        fill: parent
                        leftMargin: 12
                        rightMargin: 12
                    }
                    verticalAlignment: TextInput.AlignVCenter
                    color: Colors.text
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeSm
                    selectionColor: Colors.accent
                    selectedTextColor: Colors.bg
                    clip: true

                    onAccepted: {
                        if (text.trim().length > 0) {
                            Svc.Notes.add(text.trim())
                            text = ""
                        }
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: parent.text.length === 0
                        text: "Nueva nota o tarea…"
                        color: Colors.textSubtle
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeSm
                    }
                }
            }

            ListView {
                id: notesList
                width: parent.width
                height: Math.min(286, contentHeight)
                clip: true
                spacing: 4
                model: notesRoot.trashMode
                    ? Svc.Notes.trashItems
                    : Svc.Notes.items.slice().sort((a, b) => {
                        const doneDiff = (a.done ? 1 : 0) - (b.done ? 1 : 0)
                        return doneDiff !== 0 ? doneDiff : b.created - a.created
                    })

                delegate: Rectangle {
                    required property var modelData

                    width: notesList.width
                    height: 46
                    radius: Colors.radiusSm
                    color: noteHover.containsMouse ? Colors.surface : Colors.overlay

                    HoverHandler { id: noteHover }

                    Row {
                        anchors {
                            fill: parent
                            leftMargin: 10
                            rightMargin: 8
                        }
                        spacing: 9

                        Text {
                            visible: !notesRoot.trashMode
                            text: modelData.done ? "󰄲" : "󰄱"
                            color: modelData.done ? Colors.accent : Colors.textMuted
                            font.family: Colors.iconFont
                            font.pixelSize: 16
                            anchors.verticalCenter: parent.verticalCenter

                            MouseArea {
                                anchors.fill: parent
                                anchors.margins: -6
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Svc.Notes.toggle(modelData.id)
                            }
                        }

                        Text {
                            visible: notesRoot.trashMode
                            text: "󰃷"
                            color: Colors.textSubtle
                            font.family: Colors.iconFont
                            font.pixelSize: 15
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Column {
                            width: parent.width - (notesRoot.trashMode ? 80 : 64)
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 2

                            Text {
                                width: parent.width
                                text: modelData.text
                                color: notesRoot.trashMode ? Colors.textMuted : Colors.text
                                font.family: Colors.fontUi
                                font.pixelSize: Colors.fontSizeSm
                                font.strikeout: !notesRoot.trashMode && modelData.done
                                elide: Text.ElideRight
                            }

                            Text {
                                visible: notesRoot.trashMode && modelData.deletedAt > 0
                                text: "Eliminada " + Qt.formatDateTime(new Date(modelData.deletedAt * 1000), "d MMM")
                                color: Colors.textSubtle
                                font.family: Colors.fontUi
                                font.pixelSize: Colors.fontSizeXs
                            }
                        }

                        Text {
                            visible: notesRoot.trashMode
                            text: "󰑨"
                            color: restoreMouse.containsMouse ? Colors.green : Colors.textMuted
                            font.family: Colors.iconFont
                            font.pixelSize: 14
                            anchors.verticalCenter: parent.verticalCenter

                            MouseArea {
                                id: restoreMouse
                                anchors.fill: parent
                                anchors.margins: -5
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Svc.Notes.restore(modelData.id)
                            }
                        }

                        Text {
                            text: "󰅖"
                            color: deleteMouse.containsMouse
                                ? Colors.red
                                : notesRoot.trashMode ? Colors.textMuted : Colors.textSubtle
                            font.family: Colors.iconFont
                            font.pixelSize: 14
                            anchors.verticalCenter: parent.verticalCenter

                            MouseArea {
                                id: deleteMouse
                                anchors.fill: parent
                                anchors.margins: -5
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: notesRoot.trashMode
                                    ? Svc.Notes.purge(modelData.id)
                                    : Svc.Notes.removeItem(modelData.id)
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        anchors.rightMargin: notesRoot.trashMode ? 54 : 30
                        enabled: !notesRoot.trashMode
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Svc.Notes.toggle(modelData.id)
                    }
                }
            }

            Text {
                width: parent.width
                visible: (notesRoot.trashMode ? Svc.Notes.trashCount : Svc.Notes.count) === 0
                text: notesRoot.trashMode
                    ? "La papelera está vacía."
                    : "Nada pendiente. Escribe arriba para añadir una nota."
                color: Colors.textSubtle
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                horizontalAlignment: Text.AlignHCenter
                topPadding: 8
                bottomPadding: 8
            }

            Row {
                width: parent.width
                spacing: 8

                Text {
                    text: notesRoot.trashMode
                        ? Svc.Notes.trashCount + (Svc.Notes.trashCount === 1 ? " en papelera" : " en papelera")
                        : (Svc.Notes.count === 0
                            ? "Sin notas todavía"
                            : Svc.Notes.pendingCount + " pendiente" + (Svc.Notes.pendingCount === 1 ? "" : "s"))
                    color: Colors.textMuted
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    anchors.verticalCenter: parent.verticalCenter
                }

                Item { width: parent.width - 210; height: 1 }

                Text {
                    visible: notesRoot.trashMode ? Svc.Notes.trashCount > 0 : Svc.Notes.hasDone
                    text: notesRoot.trashMode ? "Vaciar papelera" : "Limpiar hechas"
                    color: emptyMouse.containsMouse ? Colors.red : Colors.textSubtle
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    anchors.verticalCenter: parent.verticalCenter

                    MouseArea {
                        id: emptyMouse
                        anchors.fill: parent
                        anchors.margins: -6
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: notesRoot.trashMode
                            ? Svc.Notes.emptyTrash()
                            : Svc.Notes.clearDone()
                    }
                }
            }
        }
    }

    Component {
        id: pomodoroPanel
        Column {
            width: parent.width
            spacing: 12

            Row {
                width: parent.width
                spacing: 6

                Repeater {
                    model: [
                        { id: "focus", label: "Enfoque" },
                        { id: "short", label: "Corto" },
                        { id: "long", label: "Largo" }
                    ]

                    delegate: Rectangle {
                        required property var modelData
                        width: (parent.width - parent.spacing * 2) / 3
                        height: 30
                        radius: Colors.radiusSm
                        color: Svc.Pomodoro.phase === modelData.id
                            ? Colors.accent : phaseMouse.containsMouse ? Colors.overlay : Colors.surface
                        border.width: 1
                        border.color: Svc.Pomodoro.phase === modelData.id ? Colors.accent : Colors.border

                        Behavior on color { ColorAnimation { duration: Colors.animFast } }

                        Text {
                            anchors.centerIn: parent
                            text: modelData.label
                            color: Svc.Pomodoro.phase === modelData.id ? Colors.bg : Colors.textMuted
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeXs
                        }

                        MouseArea {
                            id: phaseMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Svc.Pomodoro.setPhase(modelData.id)
                        }
                    }
                }
            }

            Item {
                width: parent.width
                height: 174

                Shape {
                    anchors.centerIn: parent
                    width: 156
                    height: 156

                    ShapePath {
                        fillColor: "transparent"
                        strokeColor: Colors.surface
                        strokeWidth: 6
                        PathAngleArc {
                            centerX: 78
                            centerY: 78
                            radiusX: 70
                            radiusY: 70
                            startAngle: -90
                            sweepAngle: 360
                        }
                    }

                    ShapePath {
                        fillColor: "transparent"
                        strokeColor: Colors.accent
                        strokeWidth: 6
                        capStyle: ShapePath.RoundCap
                        PathAngleArc {
                            centerX: 78
                            centerY: 78
                            radiusX: 70
                            radiusY: 70
                            startAngle: -90
                            sweepAngle: 360 * Math.max(0, Math.min(1, Svc.Pomodoro.progress))
                        }
                    }
                }

                Column {
                    anchors.centerIn: parent
                    spacing: 2

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Svc.Pomodoro.timeText
                        color: Colors.text
                        font.family: Colors.fontFamily
                        font.pixelSize: 38
                        font.bold: true
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Svc.Pomodoro.label
                        color: Colors.textMuted
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Svc.Pomodoro.completedFocus + " completados"
                        color: Colors.textSubtle
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                    }
                }
            }

            Row {
                width: parent.width
                spacing: 8

                Rectangle {
                    width: (parent.width - 16) * 0.5
                    height: 38
                    radius: Colors.radiusSm
                    color: playPomodoroMouse.containsMouse ? Colors.accent : Colors.surface

                    Behavior on color { ColorAnimation { duration: Colors.animFast } }

                    Text {
                        anchors.centerIn: parent
                        text: Svc.Pomodoro.running ? "Pausar" : "Iniciar"
                        color: playPomodoroMouse.containsMouse ? Colors.bg : Colors.text
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeSm
                        font.weight: Font.Medium
                    }

                    MouseArea {
                        id: playPomodoroMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Svc.Pomodoro.toggle()
                    }
                }

                Rectangle {
                    width: (parent.width - 16) * 0.25
                    height: 38
                    radius: Colors.radiusSm
                    color: resetPomodoroMouse.containsMouse ? Colors.overlay : Colors.surface

                    Text {
                        anchors.centerIn: parent
                        text: "Reiniciar"
                        color: Colors.textMuted
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                    }

                    MouseArea {
                        id: resetPomodoroMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Svc.Pomodoro.reset()
                    }
                }

                Rectangle {
                    width: (parent.width - 16) * 0.25
                    height: 38
                    radius: Colors.radiusSm
                    color: skipPomodoroMouse.containsMouse ? Colors.overlay : Colors.surface

                    Text {
                        anchors.centerIn: parent
                        text: "Saltar"
                        color: Colors.textMuted
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                    }

                    MouseArea {
                        id: skipPomodoroMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Svc.Pomodoro.skip()
                    }
                }
            }

            Rectangle {
                width: parent.width
                radius: Colors.radiusSm
                color: Colors.surface
                implicitHeight: settingsColumn.implicitHeight + 20

                Column {
                    id: settingsColumn
                    anchors {
                        left: parent.left
                        right: parent.right
                        top: parent.top
                        margins: 10
                    }
                    spacing: 8

                    Text {
                        text: "PERSONALIZAR"
                        color: Colors.textMuted
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                        font.weight: Font.DemiBold
                        font.letterSpacing: 1.1
                    }

                    Repeater {
                        model: [
                            { key: "focus", label: "Enfoque", value: Settings.pomodoroFocus, min: 5, max: 90 },
                            { key: "short", label: "Descanso corto", value: Settings.pomodoroShort, min: 1, max: 30 },
                            { key: "long", label: "Descanso largo", value: Settings.pomodoroLong, min: 5, max: 60 }
                        ]

                        delegate: Row {
                            required property var modelData
                            width: settingsColumn.width
                            height: 26

                            Text {
                                width: parent.width - 104
                                text: modelData.label
                                color: Colors.textMuted
                                font.family: Colors.fontUi
                                font.pixelSize: Colors.fontSizeXs
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Text {
                                width: 24
                                text: "−"
                                color: minusMouse.containsMouse ? Colors.accent : Colors.text
                                font.family: Colors.fontUi
                                font.pixelSize: 15
                                horizontalAlignment: Text.AlignHCenter
                                anchors.verticalCenter: parent.verticalCenter

                                MouseArea {
                                    id: minusMouse
                                    anchors.fill: parent
                                    anchors.margins: -4
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (modelData.key === "focus")
                                            Settings.pomodoroFocus = Math.max(modelData.min, Settings.pomodoroFocus - 1)
                                        else if (modelData.key === "short")
                                            Settings.pomodoroShort = Math.max(modelData.min, Settings.pomodoroShort - 1)
                                        else
                                            Settings.pomodoroLong = Math.max(modelData.min, Settings.pomodoroLong - 1)
                                    }
                                }
                            }

                            Text {
                                width: 40
                                text: {
                                    const value = modelData.key === "focus" ? Settings.pomodoroFocus
                                        : modelData.key === "short" ? Settings.pomodoroShort : Settings.pomodoroLong
                                    return value + " min"
                                }
                                color: Colors.text
                                font.family: Colors.fontFamily
                                font.pixelSize: Colors.fontSizeXs
                                horizontalAlignment: Text.AlignHCenter
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Text {
                                width: 24
                                text: "+"
                                color: plusMouse.containsMouse ? Colors.accent : Colors.text
                                font.family: Colors.fontUi
                                font.pixelSize: 15
                                horizontalAlignment: Text.AlignHCenter
                                anchors.verticalCenter: parent.verticalCenter

                                MouseArea {
                                    id: plusMouse
                                    anchors.fill: parent
                                    anchors.margins: -4
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (modelData.key === "focus")
                                            Settings.pomodoroFocus = Math.min(modelData.max, Settings.pomodoroFocus + 1)
                                        else if (modelData.key === "short")
                                            Settings.pomodoroShort = Math.min(modelData.max, Settings.pomodoroShort + 1)
                                        else
                                            Settings.pomodoroLong = Math.min(modelData.max, Settings.pomodoroLong + 1)
                                    }
                                }
                            }
                        }
                    }

                    Row {
                        width: settingsColumn.width
                        height: 24

                        Text {
                            width: parent.width - 60
                            text: "Iniciar automáticamente"
                            color: Colors.textMuted
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeXs
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Toggle {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            checked: Settings.pomodoroAutoStart
                            onToggled: value => Settings.pomodoroAutoStart = value
                        }
                    }

                    Row {
                        width: settingsColumn.width
                        height: 24

                        Text {
                            width: parent.width - 60
                            text: "Notificar al terminar"
                            color: Colors.textMuted
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeXs
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Toggle {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            checked: Settings.pomodoroNotify
                            onToggled: value => Settings.pomodoroNotify = value
                        }
                    }

                    Row {
                        width: settingsColumn.width
                        height: 24

                        Text {
                            width: parent.width - 100
                            text: "Descanso largo cada"
                            color: Colors.textMuted
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeXs
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            width: 24
                            text: "−"
                            color: intMinusMouse.containsMouse ? Colors.accent : Colors.text
                            font.family: Colors.fontUi
                            font.pixelSize: 15
                            horizontalAlignment: Text.AlignHCenter
                            anchors.verticalCenter: parent.verticalCenter

                            MouseArea {
                                id: intMinusMouse
                                anchors.fill: parent
                                anchors.margins: -4
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Settings.pomodoroInterval = Math.max(2, Settings.pomodoroInterval - 1)
                            }
                        }

                        Text {
                            width: 36
                            text: Settings.pomodoroInterval + "×"
                            color: Colors.text
                            font.family: Colors.fontFamily
                            font.pixelSize: Colors.fontSizeXs
                            horizontalAlignment: Text.AlignHCenter
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            width: 24
                            text: "+"
                            color: intPlusMouse.containsMouse ? Colors.accent : Colors.text
                            font.family: Colors.fontUi
                            font.pixelSize: 15
                            horizontalAlignment: Text.AlignHCenter
                            anchors.verticalCenter: parent.verticalCenter

                            MouseArea {
                                id: intPlusMouse
                                anchors.fill: parent
                                anchors.margins: -4
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Settings.pomodoroInterval = Math.min(8, Settings.pomodoroInterval + 1)
                            }
                        }
                    }
                }
            }
        }
    }

    // ── Piezas compartidas ──────────────────────────────────────
    component Stat: Rectangle {
        id: stat
        property string icon
        property string label
        property string value
        signal clicked()
        height: 46
        radius: Colors.radiusSm
        color: statPointer.containsMouse ? Colors.surface : Colors.overlay

        Behavior on color { ColorAnimation { duration: Colors.animFast } }

        Row {
            anchors.centerIn: parent
            spacing: 7

            Text {
                text: stat.icon
                color: Colors.textMuted
                font.family: Colors.iconFont
                font.pixelSize: 15
            }

            Column {
                spacing: 1

                Text {
                    text: stat.label
                    color: Colors.textMuted
                    font.family: Colors.fontUi
                    font.pixelSize: 9
                }

                Text {
                    text: stat.value
                    color: Colors.text
                    font.family: Colors.fontFamily
                    font.pixelSize: Colors.fontSizeSm
                    font.bold: true
                }
            }
        }

        MouseArea {
            id: statPointer
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: stat.clicked()
        }
    }

    component GithubStat: Rectangle {
        property string label
        property string value
        height: 44
        radius: Colors.radiusSm
        color: Colors.overlay

        Column {
            anchors.centerIn: parent
            spacing: 1

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: label
                color: Colors.textMuted
                font.family: Colors.fontUi
                font.pixelSize: 9
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: value
                color: Colors.text
                font.family: Colors.fontFamily
                font.pixelSize: Colors.fontSizeSm
                font.bold: true
            }
        }
    }

    component Gauge: Item {        id: gauge
        property string label
        property real value
        property real ratio

        height: 38

        Column {
            width: parent.width
            spacing: 4

            Row {
                width: parent.width

                Text {
                    text: gauge.label
                    color: Colors.textMuted
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                }

                Item { width: parent.width - 70; height: 1 }

                Text {
                    text: Math.round(gauge.value) + "%"
                    color: Colors.text
                    font.family: Colors.fontFamily
                    font.pixelSize: Colors.fontSizeXs
                    horizontalAlignment: Text.AlignRight
                }
            }

            Rectangle {
                width: parent.width
                height: 5
                radius: 2.5
                color: Colors.surface

                Rectangle {
                    width: parent.width * Math.max(0, Math.min(1, gauge.ratio))
                    height: parent.height
                    radius: parent.radius
                    color: Colors.accent

                    Behavior on width { NumberAnimation { duration: 180 } }
                }
            }
        }
    }

    component VolumeSlider: Item {
        id: volumeSlider

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: 5
            radius: 2.5
            color: Colors.surface
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width * (Svc.Audio.volume / 100)
            height: 5
            radius: 2.5
            color: Svc.Audio.muted ? Colors.textSubtle : Colors.accent

            Behavior on width { NumberAnimation { duration: Colors.animFast } }
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 8
            height: 8
            radius: 4
            x: Math.max(0, Math.min(volumeSlider.width - width,
                volumeSlider.width * (Svc.Audio.volume / 100) - width / 2))
            color: Colors.accent
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function setFromX(x) {
                Svc.Audio.setVolume(Math.round(
                    Math.max(0, Math.min(1, x / width)) * 100))
            }
            onPressed: mouse => setFromX(mouse.x)
            onPositionChanged: mouse => { if (pressed) setFromX(mouse.x) }
        }
    }

    component QuickAction: Rectangle {
        id: action
        property string icon
        property string label
        signal clicked()
        height: 32
        radius: Colors.radiusSm
        color: actionPointer.containsMouse ? Colors.surface : "transparent"
        border.width: 1
        border.color: Colors.border

        Row {
            anchors.centerIn: parent
            spacing: 7

            Text {
                text: action.icon
                color: Colors.accent
                font.family: Colors.iconFont
                font.pixelSize: 14
            }

            Text {
                text: action.label
                color: Colors.text
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
            }
        }

        MouseArea {
            id: actionPointer
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: action.clicked()
        }
    }

    component ActionIcon: Rectangle {
        id: actionIcon
        property string icon
        property bool available: true
        signal clicked()
        width: 36
        height: 30
        radius: Colors.radiusSm
        color: actionIcon.available && actionPointer.containsMouse ? Colors.surface : "transparent"
        opacity: actionIcon.available ? 1 : 0.35

        Text {
            anchors.centerIn: parent
            text: actionIcon.icon
            color: Colors.text
            font.family: Colors.iconFont
            font.pixelSize: 16
        }

        MouseArea {
            id: actionPointer
            anchors.fill: parent
            enabled: actionIcon.available
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: actionIcon.clicked()
        }
    }

}
