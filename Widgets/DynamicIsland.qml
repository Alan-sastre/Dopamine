import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import "../Config"
import "../Services" as Svc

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

    readonly property int panelWidth: 390
    readonly property int panelHeight: panelId === "notifications" ? 372
        : panelId === "clock" ? 390
        : panelId === "media" ? 278
        : panelId === "system" ? 310
        : panelId === "battery" ? 258
        : panelId === "volume" ? 238
        : 330

    readonly property var calendarCells: root.calendarDays()

    screen: root.focusedScreen
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    visible: Svc.UI.islandOpen
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer:         WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace:     "dopamine-island"

    onVisibleChanged: {
        if (root.visible) focusScope.forceActiveFocus()
    }

    function closeOrBack() {
        if (root.panelId !== "home") Svc.UI.openIsland("home")
        else Svc.UI.closeIsland()
    }

    function calendarDays() {
        const now = new Date()
        const first = new Date(now.getFullYear(), now.getMonth(), 1)
        const offset = (first.getDay() + 6) % 7
        const total = new Date(now.getFullYear(), now.getMonth() + 1, 0).getDate()
        const cells = []
        for (let i = 0; i < offset; i++) cells.push(0)
        for (let d = 1; d <= total; d++) cells.push(d)
        while (cells.length % 7 !== 0) cells.push(0)
        return cells
    }

    function todayNumber() {
        return new Date().getDate()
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

    Rectangle {
        id: panel
        width: root.panelWidth
        height: root.panelHeight
        radius: Colors.radiusLg
        color: Colors.bgFloat
        border.width: 1
        border.color: Colors.border
        clip: true

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: root.atTop ? parent.top : undefined
        anchors.bottom: root.atTop ? undefined : parent.bottom
        anchors.topMargin: root.atTop ? root.barTotal + 10 : 0
        anchors.bottomMargin: root.atTop ? 0 : root.barTotal + 10

        Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        Behavior on height { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

        MouseArea { anchors.fill: parent }

        Column {
            id: header
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                margins: 16
            }
            height: 24
            spacing: 0

            Row {
                width: parent.width
                height: 20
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
                        : root.panelId === "battery" ? "BATERÍA"
                        : root.panelId === "volume" ? "AUDIO"
                        : root.panelId === "media" ? "REPRODUCTOR"
                        : "NOTIFICACIONES"
                    color: Colors.accent
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    font.weight: Font.Bold
                    font.letterSpacing: 1.2
                    anchors.verticalCenter: parent.verticalCenter
                }

                Item { width: parent.width - 120; height: 1 }

                Text {
                    text: Svc.Clock.dateShort
                    color: Colors.textMuted
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    elide: Text.ElideRight
                    width: 120
                    horizontalAlignment: Text.AlignRight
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
                : root.panelId === "battery" ? batteryPanel
                : root.panelId === "volume" ? volumePanel
                : root.panelId === "media" ? mediaPanel
                : notificationsPanel
        }
    }

    // ── Inicio ──────────────────────────────────────────────────
    Component {
        id: homePanel
        Column {
            width: parent.width
            spacing: 10

            Row {
                width: parent.width
                spacing: 12

                Text {
                    text: Svc.Clock.timeShort
                    color: Colors.text
                    font.family: Colors.fontFamily
                    font.pixelSize: 34
                    font.bold: true
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2

                    Text {
                        text: Svc.Clock.dateShort
                        color: Colors.text
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeSm
                    }

                    Text {
                        text: Settings.wallpaperSync && Wallpaper.ready
                            ? "Paleta del wallpaper activa"
                            : "Tema " + Themes.name(Settings.theme)
                        color: Colors.textMuted
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                    }
                }
            }

            // Media mini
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

                    Image {
                        width: 30
                        height: 30
                        anchors.verticalCenter: parent.verticalCenter
                        source: Svc.Media.artUrl
                        visible: Svc.Media.artUrl !== ""
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: Svc.Media.available ? "󰝚" : "󰝚"
                        color: Svc.Media.available ? Colors.accent : Colors.textSubtle
                        font.family: Colors.iconFont
                        font.pixelSize: 15
                        visible: Svc.Media.artUrl === ""
                    }

                    Column {
                        width: parent.width - 100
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
                        font.pixelSize: 15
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
                    width: (parent.width - 16) / 3
                    icon: "󰻠"
                    label: "CPU"
                    value: Math.round(Svc.SystemInfo.cpuUsage) + "%"
                    onClicked: Svc.UI.openIsland("system")
                }

                Stat {
                    width: (parent.width - 16) / 3
                    icon: "󰍛"
                    label: "RAM"
                    value: Math.round(Svc.SystemInfo.memUsage) + "%"
                    onClicked: Svc.UI.openIsland("system")
                }

                Stat {
                    width: (parent.width - 16) / 3
                    icon: Svc.SystemInfo.hasBattery ? Svc.SystemInfo.batteryIcon : "󰚥"
                    label: Svc.SystemInfo.hasBattery ? "Batería" : "Energía"
                    value: Svc.SystemInfo.hasBattery
                        ? Math.round(Svc.SystemInfo.batteryPercent) + "%"
                        : "AC"
                    onClicked: Svc.UI.openIsland("battery")
                }
            }

            Row {
                width: parent.width
                spacing: 8

                Rectangle {
                    width: 30
                    height: 30
                    radius: Colors.radiusSm
                    color: mutePointer.containsMouse ? Colors.surface : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: Svc.Audio.icon
                        color: Svc.Audio.muted ? Colors.textMuted : Colors.text
                        font.family: Colors.iconFont
                        font.pixelSize: 15
                    }

                    MouseArea {
                        id: mutePointer
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Svc.Audio.toggleMute()
                    }
                }

                VolumeSlider {
                    width: parent.width - 108
                    height: 30
                }

                Text {
                    width: 44
                    height: 30
                    text: Svc.Audio.ready
                        ? (Svc.Audio.muted ? "Mute" : Svc.Audio.volume + "%")
                        : "—"
                    color: Colors.text
                    font.family: Colors.fontFamily
                    font.pixelSize: Colors.fontSizeSm
                    horizontalAlignment: Text.AlignRight
                    verticalAlignment: Text.AlignVCenter

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Svc.UI.openIsland("volume")
                    }
                }
            }

            // Notificaciones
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
                        text: Svc.Notifications.count > 0
                            ? Svc.Notifications.count + " notificación" + (Svc.Notifications.count === 1 ? "" : "es")
                            : "Sin notificaciones"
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

            Text {
                text: Qt.locale(Settings.locale).toString(new Date(), "MMMM yyyy")
                color: Colors.text
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeMd
                font.weight: Font.Medium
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

            Row {
                width: parent.width
                spacing: 8

                Stat {
                    width: (parent.width - 8) / 2
                    icon: "󰍛"
                    label: "Memoria usada"
                    value: Math.round(Svc.SystemInfo.memUsedKb / 1024) + " MB"
                }

                Stat {
                    width: (parent.width - 8) / 2
                    icon: "󰚥"
                    label: "Energía"
                    value: Svc.SystemInfo.hasBattery
                        ? Math.round(Svc.SystemInfo.batteryPercent) + "%"
                        : "AC"
                    onClicked: Svc.UI.openIsland("battery")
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
                            : "Conectado a corriente"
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
                text: "UPower · " + (Svc.SystemInfo.hasBattery ? "batería del sistema" : "alimentación AC")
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

                Image {
                    width: 64
                    height: 64
                    source: Svc.Media.artUrl
                    visible: Svc.Media.artUrl !== ""
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }

                Rectangle {
                    width: 64
                    height: 64
                    visible: Svc.Media.artUrl === ""
                    radius: Colors.radiusSm
                    color: Colors.surface

                    Text {
                        anchors.centerIn: parent
                        text: "󰝚"
                        color: Colors.textMuted
                        font.family: Colors.iconFont
                        font.pixelSize: 26
                    }
                }

                Column {
                    width: parent.width - 90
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
                        text: Svc.Media.available ? (Svc.Media.album || "") : ""
                        color: Colors.textSubtle
                        elide: Text.ElideRight
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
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

    // ── Notificaciones ──────────────────────────────────────────
    Component {
        id: notificationsPanel
        Column {
            width: parent.width
            spacing: 12

            Row {
                width: parent.width
                spacing: 10

                Text {
                    text: Svc.Notifications.dnd ? "󰂛" : "󰂚"
                    color: Svc.Notifications.dnd ? Colors.yellow : Colors.accent
                    font.family: Colors.iconFont
                    font.pixelSize: 30
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2

                    Text {
                        text: Svc.Notifications.count + " notificación"
                            + (Svc.Notifications.count === 1 ? "" : "es")
                        color: Colors.text
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeMd
                        font.weight: Font.Medium
                    }

                    Text {
                        text: Svc.Notifications.dnd ? "No molestar activo" : "SwayNC"
                        color: Colors.textMuted
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 86
                radius: Colors.radiusSm
                color: Colors.surface

                Column {
                    anchors {
                        fill: parent
                        margins: 10
                    }
                    spacing: 3

                    Text {
                        text: "Centro de notificaciones"
                        color: Colors.text
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeSm
                    }

                    Text {
                        width: parent.width
                        text: "SwayNC sigue siendo el daemon del sistema. Desde aquí puedes abrir su centro, activar No molestar o limpiar la lista."
                        color: Colors.textMuted
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                        wrapMode: Text.WordWrap
                    }
                }
            }

            QuickAction {
                width: parent.width
                icon: "󰂚"
                label: "Abrir centro de notificaciones"
                onClicked: { Svc.Notifications.openPanel(); Svc.UI.closeIsland() }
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

            Text {
                width: parent.width
                text: Svc.Notifications.available
                    ? "Estado sincronizado con SwayNC"
                    : "SwayNC no está disponible"
                color: Svc.Notifications.available ? Colors.textMuted : Colors.yellow
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                horizontalAlignment: Text.AlignHCenter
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

    component Gauge: Item {
        id: gauge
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
