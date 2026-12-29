import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.SystemTray
import "../../Config"
import "../../Services" as Svc
import "../../Widgets"

// Renderiza un módulo de la barra a partir de su id. El orden y el lado
// viven en Settings; este componente solo conoce cómo dibujar cada uno.
Item {
    id: root

    property string moduleId: ""
    property var screen: null
    property var barWindow: null

    readonly property var monitor: root.screen
        ? Hyprland.monitorFor(root.screen)
        : Hyprland.focusedMonitor
    readonly property bool available: root.moduleId !== "battery"
        || Svc.SystemInfo.hasBattery
    readonly property bool shown: Settings.moduleVisible(root.moduleId)

    visible: root.shown && root.available && loader.item !== null
    implicitWidth: loader.item ? loader.item.implicitWidth : 0
    implicitHeight: loader.item ? loader.item.implicitHeight : Colors.barHeight

    HoverHandler {
        id: barHover

        onHoveredChanged: {
            if (hovered) {
                tooltipDelay.restart()
            } else {
                tooltipDelay.stop()
                Svc.Tooltip.hideIfOwner(root)
            }
        }
    }

    Timer {
        id: tooltipDelay
        interval: 420

        onTriggered: {
            if (!barHover.hovered || !root.visible)
                return
            const point = root.mapToItem(null, root.width / 2, 0)
            const extent = Settings.barHeight
                + (Settings.barStyle !== "integrated"
                    ? Settings.effectiveBarMarginY * 2 : 0)
            Svc.Tooltip.show(root._tooltipText(), root.screen, point.x, extent,
                Settings.barPosition !== "bottom", root)
        }
    }

    function dismissTooltip() {
        tooltipDelay.stop()
        Svc.Tooltip.hide()
    }

    function _tooltipText() {
        switch (root.moduleId) {
        case "launcher": return "Abrir lanzador"
        case "workspaces": return "Cambiar de escritorio"
        case "clock": return "Hora · " + Svc.Clock.timeShort
        case "date": return Svc.Clock.dateShort
        case "time": return Svc.Clock.timeShort
        case "cpu": return "CPU · " + Math.round(Svc.SystemInfo.cpuUsage) + "%"
        case "gpu": return Svc.Gpu.available
            ? "GPU · " + Math.round(Svc.Gpu.usage) + "%" : "GPU · No disponible"
        case "ram": return "RAM · " + Math.round(Svc.SystemInfo.memUsage) + "%"
        case "vpn": return Svc.Vpn.connected
            ? "VPN · " + (Svc.Vpn.vpnName || "Conectada") : "VPN · Sin conexión"
        case "battery": return Svc.SystemInfo.hasBattery
            ? "Batería · " + Math.round(Svc.SystemInfo.batteryPercent) + "%"
            : "Batería"
        case "volume": return Svc.Audio.muted
            ? "Volumen · Silenciado" : "Volumen · " + Svc.Audio.volume + "%"
        case "media": return Svc.Media.available
            ? (Svc.Media.playing ? "Reproduciendo · " : "Pausado · ") + Svc.Media.title
            : "Reproductor"
        case "github": return Svc.Github.available
            ? "GitHub · " + Svc.Github.totalLabel : "GitHub"
        case "clipboard": return "Portapapeles · " + Svc.Clipboard.count
            + (Svc.Clipboard.count === 1 ? " elemento" : " elementos")
        case "notifications": return Svc.Notifications.dnd
            ? "Notificaciones · No molestar"
            : (Svc.Notifications.count > 0
                ? "Notificaciones · " + Svc.Notifications.count + " pendientes"
                : "Notificaciones")
        case "control": return "Centro de control"
        case "tray": return "Bandeja del sistema"
        case "notes": {
            const pending = Svc.Notes.pendingCount
            return "Notas · " + (pending > 0
                ? pending + (pending === 1 ? " pendiente" : " pendientes")
                : "Sin pendientes")
        }
        case "pomodoro": return "Pomodoro · " + Svc.Pomodoro.label
            + (Svc.Pomodoro.running ? " · " + Svc.Pomodoro.timeText : "")
        case "settings": return "Ajustes de Dopamine"
        default: return root.moduleId
        }
    }

    Loader {
        id: loader
        sourceComponent: root._component()
    }

    function _component() {
        switch (root.moduleId) {
        case "launcher":   return launcherComponent
        case "workspaces": return workspacesComponent
        case "clock":      return clockComponent
        case "date":       return dateComponent
        case "time":       return timeComponent
        case "cpu":        return cpuComponent
        case "gpu":        return gpuComponent
        case "ram":        return ramComponent
        case "vpn":        return vpnComponent
        case "battery":    return batteryComponent
        case "volume":     return volumeComponent
        case "media":      return mediaComponent
        case "github":     return githubComponent
        case "clipboard":  return clipboardComponent
        case "notifications": return notificationsComponent
        case "control":    return controlComponent
        case "tray":       return trayComponent
        case "notes":      return notesComponent
        case "pomodoro":   return pomodoroComponent
        case "settings":   return settingsComponent
        default:           return emptyComponent
        }
    }

    // Abre un panel flotante pegado al módulo. La barra ocupa todo el ancho,
    // así que el centro del chip en coordenadas de ventana es su X en pantalla.
    function openPopover(kind) {
        if (kind === "notifications") Svc.Notifications.clearPopups()
        root.dismissTooltip()
        Svc.UI.closeAll()
        const point = root.mapToItem(null, root.width / 2, 0)
        const barExtent = Settings.barHeight
            + (Settings.barStyle !== "integrated" ? Settings.effectiveBarMarginY * 2 : 0)
        Svc.Popover.show(kind, root.screen, point.x, barExtent,
            Settings.barPosition !== "bottom")
    }

    function openIslandAnchored(kind) {
        root.dismissTooltip()
        const point = root.mapToItem(null, root.width / 2, 0)
        Svc.UI.openIsland(kind, point.x)
    }

    function openModulePanel(kind) {
        if (Settings.barPopovers) root.openPopover(kind)
        else root.openIslandAnchored(kind)
    }

    function workspaceById(id) {
        for (const ws of Hyprland.workspaces.values)
            if (ws.id === id) return ws
        return null
    }

    function focusWorkspace(id) {
        root.dismissTooltip()
        if (Hyprland.usingLua)
            Hyprland.dispatch(`hl.dsp.focus({ workspace = "${id}" })`)
        else
            Hyprland.dispatch("workspace " + id)
    }

    function workspaceModel() {
        let maxId = Math.max(1, Settings.workspaceCount)
        const activeId = root.monitor?.activeWorkspace?.id ?? -1
        for (const ws of Hyprland.workspaces.values) {
            const occupied = ws.toplevels ? ws.toplevels.values.length > 0 : false
            if (ws.id > maxId && (occupied || ws.id === activeId))
                maxId = ws.id
        }
        return maxId
    }

    // ── Launcher ────────────────────────────────────────────────
    Component {
        id: launcherComponent
        Rectangle {
            id: launchBtn
            implicitWidth: 28
            implicitHeight: 24
            radius: Colors.radiusSm
            color: launchPointer.containsMouse ? Colors.overlay : "transparent"

            Behavior on color { ColorAnimation { duration: Colors.animFast } }

            Text {
                anchors.centerIn: parent
                text: "󰀻"
                font.family: Colors.iconFont
                font.pixelSize: Colors.iconSize + 1
                color: launchPointer.containsMouse ? Colors.accent : Colors.textMuted

                Behavior on color { ColorAnimation { duration: Colors.animFast } }
            }

            MouseArea {
                id: launchPointer
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Svc.UI.toggleLauncher()
            }
        }
    }

    // ── Workspaces ──────────────────────────────────────────────
    Component {
        id: workspacesComponent
        Row {
            id: workspacesRow
            spacing: Colors.spacingSm

            Repeater {
                model: root.workspaceModel()

                delegate: Rectangle {
                    id: wsBtn
                    required property int index

                    readonly property int wsId: index + 1
                    readonly property bool isActive: (root.monitor?.activeWorkspace?.id ?? -1) === wsId
                    readonly property bool hasWindows: {
                        const ws = root.workspaceById(wsId)
                        return ws ? ws.toplevels.values.length > 0 : false
                    }
                    readonly property bool hovered: wsPointer.containsMouse
                    readonly property string style: Settings.workspaceStyle

                    implicitWidth: style === "numbers"
                        ? (isActive ? 30 : 22)
                        : style === "dots"
                            ? (isActive ? 18 : 10)
                            : style === "bars"
                                ? 10
                                : 20
                    implicitHeight: 22
                    radius: style === "numbers" ? Colors.radiusSm : width / 2
                    color: style === "numbers" && isActive ? Colors.accent
                        : hovered ? Colors.overlay
                        : "transparent"

                    Behavior on color { ColorAnimation { duration: Colors.animFast } }
                    Behavior on implicitWidth { NumberAnimation { duration: Colors.animFast; easing.type: Easing.OutCubic } }

                    Text {
                        visible: wsBtn.style === "numbers"
                        anchors.centerIn: parent
                        text: wsBtn.wsId.toString()
                        font.family: Colors.fontFamily
                        font.pixelSize: Colors.fontSizeSm
                        font.bold: wsBtn.isActive
                        color: wsBtn.isActive ? Colors.bg
                            : wsBtn.hasWindows ? Colors.text
                            : Colors.textMuted

                        Behavior on color { ColorAnimation { duration: Colors.animFast } }
                    }

                    // Punto: activo grande, ocupado relleno, vacío tenue.
                    Rectangle {
                        visible: wsBtn.style === "dots"
                        anchors.centerIn: parent
                        width: wsBtn.isActive ? 8 : 6
                        height: width
                        radius: width / 2
                        color: wsBtn.isActive ? Colors.accent
                            : wsBtn.hasWindows ? Colors.text
                            : Colors.textSubtle
                    }

                    // Barra vertical: activa más alta y con acento.
                    Rectangle {
                        visible: wsBtn.style === "bars"
                        anchors.centerIn: parent
                        width: 4
                        height: wsBtn.isActive ? 16 : (wsBtn.hasWindows ? 11 : 6)
                        radius: 2
                        color: wsBtn.isActive ? Colors.accent
                            : wsBtn.hasWindows ? Colors.textMuted
                            : Colors.textSubtle

                        Behavior on height { NumberAnimation { duration: Colors.animFast } }
                    }

                    // Anillo: contorno activo, relleno si tiene ventanas.
                    Rectangle {
                        visible: wsBtn.style === "rings"
                        anchors.centerIn: parent
                        width: 14
                        height: 14
                        radius: 7
                        color: "transparent"
                        border.width: 2
                        border.color: wsBtn.isActive ? Colors.accent
                            : wsBtn.hasWindows ? Colors.textMuted
                            : Colors.textSubtle

                        Rectangle {
                            anchors.centerIn: parent
                            width: wsBtn.hasWindows ? 6 : 0
                            height: width
                            radius: width / 2
                            color: wsBtn.isActive ? Colors.accent : Colors.textMuted
                        }
                    }

                    Rectangle {
                        anchors {
                            horizontalCenter: parent.horizontalCenter
                            bottom: parent.bottom
                            bottomMargin: 2
                        }
                        width: wsBtn.style === "numbers" && wsBtn.hasWindows && !wsBtn.isActive ? 4 : 0
                        height: 2
                        radius: 1
                        color: Colors.accentAlt
                        visible: width > 0

                        Behavior on width { NumberAnimation { duration: Colors.animFast } }
                    }

                    MouseArea {
                        id: wsPointer
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.focusWorkspace(wsBtn.wsId)
                    }
                }
            }
        }
    }

    // ── Textos ──────────────────────────────────────────────────
    Component {
        id: clockComponent
        Text {
            text: Svc.Clock.timeShort
            font.family: Colors.fontFamily
            font.pixelSize: Colors.fontSizeLg
            font.bold: true
            color: clockPointer.containsMouse ? Colors.accent : Colors.text
            verticalAlignment: Text.AlignVCenter
            Behavior on color { ColorAnimation { duration: Colors.animFast } }

            MouseArea {
                id: clockPointer
                anchors.fill: parent
                anchors.margins: -4
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Svc.UI.openIsland("home")
            }
        }
    }

    Component {
        id: dateComponent
        Text {
            text: Svc.Clock.dateShort
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeSm
            color: datePointer.containsMouse ? Colors.accentAlt : Colors.textMuted
            verticalAlignment: Text.AlignVCenter
            Behavior on color { ColorAnimation { duration: Colors.animFast } }

            MouseArea {
                id: datePointer
                anchors.fill: parent
                anchors.margins: -4
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Svc.UI.openIsland("home")
            }
        }
    }

    Component {
        id: timeComponent
        Text {
            text: Svc.Clock.timeShort
            font.family: Colors.fontFamily
            font.pixelSize: Colors.fontSizeSm
            color: Colors.textMuted
            verticalAlignment: Text.AlignVCenter

            MouseArea {
                anchors.fill: parent
                anchors.margins: -4
                cursorShape: Qt.PointingHandCursor
                onClicked: Svc.UI.openIsland("home")
            }
        }
    }

    // ── Indicadores ─────────────────────────────────────────────
    Component {
        id: cpuComponent
        StatChip {
            icon: "󰻠"
            value: Math.round(Svc.SystemInfo.cpuUsage) + "%"
            ratio: Svc.SystemInfo.cpuUsage / 100
            visual: Settings.cpuVisual
            onClicked: root.openIslandAnchored("system")
        }
    }

    Component {
        id: ramComponent
        StatChip {
            icon: "󰍛"
            value: Math.round(Svc.SystemInfo.memUsage) + "%"
            ratio: Svc.SystemInfo.memUsage / 100
            visual: Settings.ramVisual
            onClicked: root.openIslandAnchored("system")
        }
    }

    Component {
        id: batteryComponent
        StatChip {
            icon: Svc.SystemInfo.batteryIcon
            value: Math.round(Svc.SystemInfo.batteryPercent) + "%"
            ratio: Svc.SystemInfo.batteryPercent / 100
            onClicked: root.openModulePanel("battery")
        }
    }

    Component {
        id: volumeComponent
        VolumeChip {}
    }

    // ── GitHub ──────────────────────────────────────────────────
    Component {
        id: githubComponent
        Rectangle {
            id: githubChip
            implicitWidth: githubRow.implicitWidth + 14
            implicitHeight: Colors.barHeight - 8
            radius: Colors.radiusSm
            color: githubPointer.containsMouse ? Colors.overlay : "transparent"

            Behavior on color { ColorAnimation { duration: Colors.animFast } }

            Row {
                id: githubRow
                anchors.centerIn: parent
                spacing: 5

                Text {
                    text: "󰊤"
                    color: Svc.Github.available ? Colors.accent : Colors.textMuted
                    font.family: Colors.iconFont
                    font.pixelSize: Colors.iconSize
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    visible: Svc.Github.available && Svc.Github.total > 0
                    text: Svc.Github.totalLabel
                    color: Colors.textMuted
                    font.family: Colors.fontFamily
                    font.pixelSize: Colors.fontSizeXs
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            MouseArea {
                id: githubPointer
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.openIslandAnchored("github")
            }
        }
    }

    // ── Portapapeles ────────────────────────────────────────────
    Component {
        id: clipboardComponent
        Rectangle {
            id: clipboardChip
            implicitWidth: clipboardRow.implicitWidth + 14
            implicitHeight: Colors.barHeight - 8
            radius: Colors.radiusSm
            color: clipboardPointer.containsMouse ? Colors.overlay : "transparent"

            Behavior on color { ColorAnimation { duration: Colors.animFast } }

            Row {
                id: clipboardRow
                anchors.centerIn: parent
                spacing: 5

                Text {
                    text: "󰅍"
                    color: Svc.Clipboard.count > 0 ? Colors.accent : Colors.textMuted
                    font.family: Colors.iconFont
                    font.pixelSize: Colors.iconSize
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    visible: Svc.Clipboard.count > 0
                    text: String(Svc.Clipboard.count)
                    color: Colors.textMuted
                    font.family: Colors.fontFamily
                    font.pixelSize: Colors.fontSizeXs
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            MouseArea {
                id: clipboardPointer
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.openModulePanel("clipboard")
            }
        }
    }

    // ── Media ───────────────────────────────────────────────────
    Component {
        id: mediaComponent
        Item {
            id: mediaChip
            implicitWidth: mediaRow.implicitWidth + 14
            implicitHeight: Colors.barHeight - 8
            readonly property bool hovered: mediaPointer.containsMouse

            Rectangle {
                anchors.fill: parent
                radius: Colors.radiusSm
                color: mediaChip.hovered ? Colors.overlay : "transparent"
                Behavior on color { ColorAnimation { duration: Colors.animFast } }
            }

            MouseArea {
                id: mediaPointer
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.openModulePanel("media")
            }

            Row {
                id: mediaRow
                anchors.centerIn: parent
                spacing: 5

                MediaArt {
                    visible: Settings.mediaVisual === "cover"
                    width: visible ? 18 : 0
                    height: 18
                    radius: 5
                    iconSize: 11
                    anchors.verticalCenter: parent.verticalCenter
                }

                SoundBars {
                    visible: Settings.mediaVisual === "wave"
                    width: visible ? 18 : 0
                    height: 14
                    bars: 4
                    level: Svc.Audio.volume / 100
                    seed: Svc.Media.songSeed
                    active: Svc.Media.playing
                    barColor: Svc.Media.available ? Colors.accent : Colors.textSubtle
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    width: 118
                    visible: Svc.Media.available && text.length > 0
                    text: Svc.Media.title
                    elide: Text.ElideRight
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    color: Colors.text
                }

                Item {
                    width: visible ? 52 : 0
                    height: Colors.barHeight - 8
                    visible: Svc.Media.available

                    Row {
                        anchors.centerIn: parent
                        spacing: 3

                        Text {
                            z: 2
                            text: "󰒮"
                            color: prevMouse.containsMouse ? Colors.accent : Colors.textMuted
                            font.family: Colors.iconFont
                            font.pixelSize: 12

                            MouseArea {
                                id: prevMouse
                                anchors.fill: parent
                                anchors.margins: -3
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Svc.Media.previous()
                            }
                        }

                        Text {
                            z: 2
                            text: Svc.Media.playing ? "󰏤" : "󰐊"
                            color: playMouse.containsMouse ? Colors.accent : Colors.text
                            font.family: Colors.iconFont
                            font.pixelSize: 13

                            MouseArea {
                                id: playMouse
                                anchors.fill: parent
                                anchors.margins: -3
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Svc.Media.toggle()
                            }
                        }

                        Text {
                            z: 2
                            text: "󰒭"
                            color: nextMouse.containsMouse ? Colors.accent : Colors.textMuted
                            font.family: Colors.iconFont
                            font.pixelSize: 12

                            MouseArea {
                                id: nextMouse
                                anchors.fill: parent
                                anchors.margins: -3
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Svc.Media.next()
                            }
                        }
                    }
                }
            }

        }
    }

    // ── Notificaciones ──────────────────────────────────────────
    Component {
        id: notificationsComponent
        Item {
            id: notifChip
            implicitWidth: 34
            implicitHeight: Colors.barHeight - 8
            readonly property bool hovered: notifPointer.containsMouse

            Rectangle {
                anchors.fill: parent
                radius: Colors.radiusSm
                color: notifChip.hovered ? Colors.overlay : "transparent"
                Behavior on color { ColorAnimation { duration: Colors.animFast } }
            }

            Text {
                anchors.centerIn: parent
                text: Svc.Notifications.dnd ? "󰂛" : "󰂚"
                font.family: Colors.iconFont
                font.pixelSize: Colors.iconSize
                color: Svc.Notifications.dnd ? Colors.yellow
                    : Svc.Notifications.count > 0 ? Colors.text : Colors.textMuted

                Behavior on color { ColorAnimation { duration: Colors.animFast } }
            }

            Rectangle {
                visible: Svc.Notifications.count > 0
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.rightMargin: 1
                anchors.topMargin: 1
                width: Math.max(12, badge.implicitWidth + 4)
                height: 12
                radius: 6
                color: Colors.red

                Text {
                    id: badge
                    anchors.centerIn: parent
                    text: Svc.Notifications.count > 9 ? "9+" : Svc.Notifications.count
                    color: Colors.bg
                    font.family: Colors.fontFamily
                    font.pixelSize: 8
                    font.bold: true
                }
            }

            MouseArea {
                id: notifPointer
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.openModulePanel("notifications")
            }
        }
    }

    // ── Centro de control ───────────────────────────────────────
    Component {
        id: controlComponent
        Rectangle {
            id: controlChip
            implicitWidth: 30
            implicitHeight: Colors.barHeight - 8
            radius: Colors.radiusSm
            color: controlPointer.containsMouse ? Colors.overlay : "transparent"

            Behavior on color { ColorAnimation { duration: Colors.animFast } }

            Text {
                anchors.centerIn: parent
                text: "󰕮"
                color: controlPointer.containsMouse ? Colors.accent : Colors.textMuted
                font.family: Colors.iconFont
                font.pixelSize: Colors.iconSize
            }

            MouseArea {
                id: controlPointer
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.openPopover("control")
            }
        }
    }

    // ── Bandeja del sistema ─────────────────────────────────────
    Component {
        id: trayComponent
        Item {
            id: trayChip
            readonly property var trayItems: SystemTray.items.values
            visible: trayItems.length > 0
            implicitWidth: visible ? trayRow.implicitWidth : 0
            implicitHeight: Colors.barHeight - 8

            Row {
                id: trayRow
                anchors.centerIn: parent
                spacing: 4

                Repeater {
                    model: trayChip.trayItems

                    delegate: Item {
                        required property var modelData
                        width: 22
                        height: Colors.barHeight - 8

                        Image {
                    id: trayIcon
                    anchors.centerIn: parent
                    width: 16
                    height: 16
                    source: {
                        const icon = modelData.icon || ""
                        if (icon === "")
                            return ""
                        // Los pixmaps SNI ya son URLs válidas de Qt (image://qspixmap/...).
                        return icon.startsWith("image://") ? icon : Quickshell.iconPath(icon, "")
                    }
                    sourceSize.width: 16
                    sourceSize.height: 16
                    fillMode: Image.PreserveAspectFit
                }

                Text {
                    anchors.centerIn: parent
                    visible: trayIcon.status !== Image.Ready || trayIcon.paintedWidth <= 0
                    text: "󰍜"
                    color: Colors.textMuted
                    font.family: Colors.iconFont
                    font.pixelSize: 14
                }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            cursorShape: Qt.PointingHandCursor
                            onClicked: mouse => {
                                if (mouse.button === Qt.RightButton && modelData.hasMenu) {
                                    const point = mapToItem(null, width, height)
                                    modelData.display(root.barWindow, point.x, point.y)
                                } else if (mouse.button === Qt.LeftButton) {
                                    modelData.activate()
                                }
                            }
                            onWheel: event => modelData.scroll(event.angleDelta.y > 0 ? 1 : -1, false)
                        }
                    }
                }
            }
        }
    }

    // ── Notas ───────────────────────────────────────────────────
    Component {
        id: notesComponent
        Rectangle {
            id: notesChip
            implicitWidth: notesRow.implicitWidth + 14
            implicitHeight: Colors.barHeight - 8
            radius: Colors.radiusSm
            color: notesPointer.containsMouse ? Colors.overlay : "transparent"

            Behavior on color { ColorAnimation { duration: Colors.animFast } }

            Row {
                id: notesRow
                anchors.centerIn: parent
                spacing: 5

                Text {
                    text: "󰠮"
                    color: Svc.Notes.pendingCount > 0 ? Colors.accent : Colors.textMuted
                    font.family: Colors.iconFont
                    font.pixelSize: Colors.iconSize
                }

                Text {
                    visible: Svc.Notes.pendingCount > 0
                    text: String(Svc.Notes.pendingCount)
                    color: Colors.textMuted
                    font.family: Colors.fontFamily
                    font.pixelSize: Colors.fontSizeXs
                }
            }

            MouseArea {
                id: notesPointer
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.openIslandAnchored("notes")
            }
        }
    }

    // ── Pomodoro ────────────────────────────────────────────────
    Component {
        id: pomodoroComponent
        Rectangle {
            id: pomodoroChip
            implicitWidth: pomodoroRow.implicitWidth + 14
            implicitHeight: Colors.barHeight - 8
            radius: Colors.radiusSm
            color: pomodoroPointer.containsMouse ? Colors.overlay : "transparent"

            Behavior on color { ColorAnimation { duration: Colors.animFast } }

            Row {
                id: pomodoroRow
                anchors.centerIn: parent
                spacing: 5

                Text {
                    text: "󰔛"
                    color: Svc.Pomodoro.running ? Colors.accent : Colors.textMuted
                    font.family: Colors.iconFont
                    font.pixelSize: Colors.iconSize
                }

                Text {
                    visible: Svc.Pomodoro.running
                    text: Svc.Pomodoro.timeText
                    color: Colors.text
                    font.family: Colors.fontFamily
                    font.pixelSize: Colors.fontSizeXs
                }
            }

            MouseArea {
                id: pomodoroPointer
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.openIslandAnchored("pomodoro")
            }
        }
    }

    Component {
        id: settingsComponent
        Rectangle {
            id: settingsBtn
            implicitWidth: 28
            implicitHeight: 24
            radius: Colors.radiusSm
            color: settingsPointer.containsMouse ? Colors.surface : "transparent"

            Behavior on color { ColorAnimation { duration: Colors.animFast } }

            Text {
                anchors.centerIn: parent
                text: "󰒓"
                font.family: Colors.iconFont
                font.pixelSize: Colors.iconSize
                color: settingsPointer.containsMouse ? Colors.accent : Colors.textMuted

                Behavior on color { ColorAnimation { duration: Colors.animFast } }
            }

            MouseArea {
                id: settingsPointer
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Svc.UI.toggleSettings()
            }
        }
    }

    Component {
        id: emptyComponent
        Item { implicitWidth: 0; implicitHeight: 0 }
    }

    // ── GPU ────────────────────────────────────────────────────
    Component {
        id: gpuComponent
        StatChip {
            icon: "󰢮"
            value: Svc.Gpu.available ? Math.round(Svc.Gpu.usage) + "%" : "—"
            ratio: Svc.Gpu.usage / 100
            onClicked: root.openIslandAnchored("system")
        }
    }

    // ── VPN ────────────────────────────────────────────────────
    Component {
        id: vpnComponent
        StatChip {
            icon: "󰖂"
            value: Svc.Vpn.connected ? "VPN" : "—"
            ratio: Svc.Vpn.connected ? 1 : 0
            onClicked: root.openModulePanel("vpn")
        }
    }

    // ── Chip de indicador ───────────────────────────────────────
    component StatChip: Item {
        id: chip
        property string icon
        property string value
        property real ratio: 0
        property string visual: "default"
        signal clicked()

        readonly property bool ring: Settings.chipStyle === "ring"
        readonly property bool bars: visual === "bars"
        readonly property bool pulse: visual === "pulse"
        readonly property bool hovered: chipHover.hovered
        readonly property bool showValue: Settings.chipFigure === "always"
            || (Settings.chipFigure === "hover" && chipHover.hovered)
        property int tick: 0

        implicitWidth: bars
            ? 24 + (showValue ? 32 : 0)
            : ring
                ? 24 + (showValue ? 32 : 0)
                : (Settings.chipFigure === "never" ? 26 : 62)
        implicitHeight: Colors.barHeight - 8

        HoverHandler { id: chipHover }

        Timer {
            interval: 170
            repeat: true
            running: Colors.animations && chip.bars
            onTriggered: chip.tick++
        }

        Rectangle {
            anchors.fill: parent
            radius: Colors.radiusSm
            color: chip.hovered ? Colors.overlay : "transparent"
            Behavior on color { ColorAnimation { duration: Colors.animFast } }
        }

        Row {
            anchors.centerIn: parent
            spacing: 3

            Item {
                width: 22
                height: 22

                Text {
                    anchors.centerIn: parent
                    visible: !chip.bars
                    text: chip.icon
                    font.family: Colors.iconFont
                    font.pixelSize: Colors.fontSizeMd
                    color: Colors.textMuted
                }

                Shape {
                    anchors.centerIn: parent
                    width: 22
                    height: 22
                    visible: chip.ring && !chip.bars && !chip.pulse

                    ShapePath {
                        fillColor: "transparent"
                        strokeColor: Colors.accent
                        strokeWidth: 2
                        capStyle: ShapePath.RoundCap
                        PathAngleArc {
                            centerX: 11
                            centerY: 11
                            radiusX: 9
                            radiusY: 9
                            startAngle: -90
                            sweepAngle: 360 * Math.max(0, Math.min(1, chip.ratio))
                        }
                    }
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: 20
                    height: 20
                    radius: 10
                    color: "transparent"
                    border.width: 1
                    border.color: Colors.accent
                    visible: chip.pulse

                    SequentialAnimation on scale {
                        running: chip.pulse && Colors.animations
                        loops: Animation.Infinite
                        NumberAnimation { from: 0.85; to: 1.35; duration: 850; easing.type: Easing.OutQuad }
                        NumberAnimation { from: 1.35; to: 0.85; duration: 0 }
                    }

                    SequentialAnimation on opacity {
                        running: chip.pulse && Colors.animations
                        loops: Animation.Infinite
                        NumberAnimation { from: 0.75; to: 0.1; duration: 850; easing.type: Easing.OutQuad }
                        NumberAnimation { from: 0.1; to: 0.75; duration: 0 }
                    }
                }

                Row {
                    anchors.centerIn: parent
                    spacing: 2
                    visible: chip.bars

                    Repeater {
                        model: 4

                        delegate: Rectangle {
                            required property int index

                            width: 3
                            height: Math.max(2, 18 * chip._barLevel(index))
                            radius: 1.5
                            color: Colors.accent
                            anchors.verticalCenter: parent.verticalCenter

                            Behavior on height { NumberAnimation { duration: 150; easing.type: Easing.OutQuad } }
                        }
                    }
                }
            }

            Text {
                width: 30
                height: 22
                visible: chip.showValue
                text: chip.value
                font.family: Colors.fontFamily
                font.pixelSize: Colors.fontSizeSm
                color: Colors.text
                horizontalAlignment: Text.AlignLeft
                verticalAlignment: Text.AlignVCenter
            }
        }

        function _barLevel(index) {
            const base = Math.max(0.08, Math.min(1, chip.ratio))
            if (!Colors.animations)
                return 0.2 + 0.7 * base
            const wave = 0.25 + 0.75 * Math.abs(Math.sin(chip.tick * 0.38 + index * 1.3))
            return Math.max(0.08, wave * (0.35 + 0.65 * base))
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: chip.clicked()
        }
    }

    // ── Control de volumen ──────────────────────────────────────
    component VolumeChip: Item {
        id: volumeChip

        readonly property bool hovered: volumeHover.hovered
        readonly property string mode: Settings.volumeMode
        property bool pinned: false
        property bool collapsed: false
        readonly property bool expanded: !collapsed && (mode === "full"
            || (mode === "hover" && hovered) || pinned)
        readonly property bool bars: Settings.soundVisual === "bars"

        implicitWidth: volumeRow.implicitWidth + Colors.spacingSm * 2
        implicitHeight: Colors.barHeight - 8

        Rectangle {
            anchors.fill: parent
            radius: Colors.radiusSm
            color: volumeChip.hovered ? Colors.surface : "transparent"

            Behavior on color { ColorAnimation { duration: Colors.animFast } }
        }

        Row {
            id: volumeRow
            anchors.centerIn: parent
            spacing: Colors.spacingXs

            Item {
                width: 22
                height: Colors.barHeight - 8

                Text {
                    anchors.centerIn: parent
                    text: Svc.Audio.icon
                    font.family: Colors.iconFont
                    font.pixelSize: Colors.iconSize
                    color: Svc.Audio.muted ? Colors.textMuted : Colors.text
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Svc.Audio.toggleMute()
                }
            }

            Text {
                width: Settings.chipFigure === "never" ? 0 : 38
                height: Colors.barHeight - 8
                text: Svc.Audio.ready
                    ? (Svc.Audio.muted ? "Mute" : Svc.Audio.volume + "%")
                    : "—"
                font.family: Colors.fontFamily
                font.pixelSize: Colors.fontSizeSm
                color: Svc.Audio.muted ? Colors.textMuted : Colors.text
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
                opacity: Settings.chipFigure === "always"
                    || (Settings.chipFigure === "hover" && volumeChip.hovered)
                    ? 1 : 0
                visible: width > 0

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.openModulePanel("volume")
                }
            }

            // Zona que se contrae: slider o ecualizador.
            Item {
                id: volumeSlider
                width: volumeChip.expanded ? 84 : 0
                height: Colors.barHeight - 8
                clip: true

                Behavior on width { NumberAnimation { duration: Colors.animFast } }

                Item {
                    anchors.fill: parent
                    visible: !volumeChip.bars

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        height: 4
                        radius: 2
                        color: Colors.surface
                    }

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width * (Svc.Audio.volume / 100)
                        height: 4
                        radius: 2
                        color: Svc.Audio.muted ? Colors.textSubtle : Colors.accent

                        Behavior on width { NumberAnimation { duration: Colors.animFast } }
                    }

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 6
                        height: 6
                        radius: 3
                        x: Math.max(0, Math.min(parent.width - width,
                            parent.width * (Svc.Audio.volume / 100) - width / 2))
                        color: Colors.accent
                        visible: volumeChip.hovered || volumeSliderMouse.containsMouse
                    }

                    MouseArea {
                        id: volumeSliderMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor

                        function setFromX(x) {
                            const ratio = Math.max(0, Math.min(1, x / width))
                            Svc.Audio.setVolume(Math.round(ratio * 100))
                        }

                        onPressed: mouse => setFromX(mouse.x)
                        onPositionChanged: mouse => {
                            if (pressed) setFromX(mouse.x)
                        }
                    }
                }

                SoundBars {
                    anchors.centerIn: parent
                    visible: volumeChip.bars
                    width: 74
                    height: 16
                    bars: 9
                    level: Svc.Audio.volume / 100
                    active: Svc.Media.playing && !Svc.Audio.muted
                    barColor: Svc.Audio.muted ? Colors.textSubtle : Colors.accent

                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -4
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.openModulePanel("volume")
                    }
                }
            }

            // En modo contraíble, un clic en este botón fija el slider abierto.
            Text {
                text: volumeChip.expanded ? "▾" : "▸"
                color: chevronMouse.containsMouse ? Colors.accent : Colors.textSubtle
                font.family: Colors.iconFont
                font.pixelSize: 11
                width: 12
                height: Colors.barHeight - 8
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignHCenter

                MouseArea {
                    id: chevronMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                    if (volumeChip.mode === "full") volumeChip.collapsed = !volumeChip.collapsed
                    else volumeChip.pinned = !volumeChip.pinned
                }
                }
            }
        }

        HoverHandler { id: volumeHover }

        WheelHandler {
            onWheel: event => {
                if (event.angleDelta.y > 0) Svc.Audio.increaseVolume(5)
                else Svc.Audio.decreaseVolume(5)
            }
        }
    }

    // ── Ecualizador animado ─────────────────────────────────────
    component SoundBars: Item {
        id: sound

        property int bars: 5
        property real level: 0.5
        property bool active: false
        property color barColor: Colors.accent
        property int seed: 0
        property int tick: 0

        readonly property int barWidth: 3
        Timer {
            interval: 170
            repeat: true
            running: Colors.animations && sound.active
            onTriggered: sound.tick++
        }

        Row {
            anchors.centerIn: parent
            spacing: 2

            Repeater {
                model: sound.bars

                delegate: Rectangle {
                    required property int index

                    width: sound.barWidth
                    height: Math.max(2, sound.height * sound._level(index))
                    radius: width / 2
                    color: sound.barColor
                    anchors.verticalCenter: parent.verticalCenter

                    Behavior on height { NumberAnimation { duration: 150; easing.type: Easing.OutQuad } }
                }
            }
        }

        function _level(index) {
            if (!Colors.animations || !sound.active)
                return 0.18 + 0.62 * Math.abs(Math.sin(index * 1.1)) * (0.4 + 0.6 * sound.level)
            const offset = (sound.seed % 89) / 89 * Math.PI * 2
            const tempo = 1 + (sound.seed % 7) * 0.055
            const wave = 0.26 + 0.74 * Math.abs(
                Math.sin(sound.tick * 0.42 * tempo + index * 1.35 + offset))
            return Math.max(0.12, wave * (0.35 + 0.65 * sound.level))
        }
    }
}
