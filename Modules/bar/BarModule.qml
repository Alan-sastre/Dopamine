import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Hyprland
import "../../Config"
import "../../Services" as Svc
import "../../Widgets"
import "../../Widgets/controls"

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
    readonly property bool available: root.moduleId === "battery" ? Svc.SystemInfo.hasBattery
        : root.moduleId === "mouse" ? Svc.Mouse.present
        : true
    readonly property bool shown: Settings.moduleVisible(root.moduleId)

    readonly property int chipHeight: Math.max(20, Colors.barHeight - 6)
    // El panel de este módulo está abierto, en la isla o junto a la barra.
    readonly property bool panelOpen: Svc.UI.islandOpen
        ? Svc.UI.islandOwner === root.moduleId
        : Svc.Popover.open && Svc.Popover.kind === root.moduleId
            && Svc.Popover.screen === root.screen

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
        case "workspaces": return "Escritorios · clic derecho para verlos todos"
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
        case "mouse": return "Ratón · " + (Svc.Mouse.known
            ? Svc.Mouse.label + " · " : "") + Svc.Mouse.status
        case "microphone": return "Micrófono · " + (!Svc.Microphone.ready ? "No disponible"
            : Svc.Microphone.muted ? "Silenciado" : Svc.Microphone.volume + "%")
            + (Svc.Microphone.inUse ? " · en uso por " + Svc.Microphone.apps.join(", ") : "")
        case "updates": return "Actualizaciones · " + Svc.Updates.status
        case "volume": return Svc.Audio.muted
            ? "Volumen · Silenciado" : "Volumen · " + Svc.Audio.volume + "%"
        case "media": return Svc.Media.available
            ? (Svc.Media.playing ? "Reproduciendo · " : "Pausado · ") + Svc.Media.title
            : "Reproductor"
        case "github": return Svc.Github.available
            ? "GitHub · " + Svc.Github.totalLabel : "GitHub"
        case "weather": return Svc.Weather.enabled
            ? Svc.Weather.summary + (Svc.Weather.detail !== "" ? " · " + Svc.Weather.detail : "")
            : "Clima"
        case "clipboard": return "Portapapeles · " + Svc.Clipboard.count
            + (Svc.Clipboard.count === 1 ? " elemento" : " elementos")
        case "notifications": return Svc.Notifications.dnd
            ? "Notificaciones · No molestar"
            : (Svc.Notifications.count > 0
                ? "Notificaciones · " + Svc.Notifications.count + " pendientes"
                : "Notificaciones")
        case "control": return "Centro de control"
        case "tray": return "Clic derecho: menú · Arrastra: mover"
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

    Binding {
        target: loader.item
        property: "accessibleName"
        value: root._tooltipText()
        when: loader.item !== null && loader.item.accessibleName !== undefined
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
        case "mouse":      return mouseComponent
        case "microphone": return microphoneComponent
        case "updates":    return updatesComponent
        case "volume":     return volumeComponent
        case "media":      return mediaComponent
        case "github":     return githubComponent
        case "weather":    return weatherComponent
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
    function openPopover(kind, anchor = root) {
        if (kind === "notifications") Svc.Notifications.clearPopups()
        root.dismissTooltip()
        Svc.UI.closeAll()
        const point = anchor.mapToItem(null, anchor.width / 2, 0)
        const barExtent = Settings.barHeight
            + (Settings.barStyle !== "integrated" ? Settings.effectiveBarMarginY * 2 : 0)
        Svc.Popover.show(kind, root.screen, point.x, barExtent,
            Settings.barPosition !== "bottom")
    }

    function openIslandAnchored(kind) {
        root.dismissTooltip()
        const point = root.mapToItem(null, root.width / 2, 0)
        Svc.UI.openIsland(kind, point.x)
        Svc.UI.islandOwner = root.moduleId
    }

    function openModulePanel(kind) {
        if (Settings.barPopovers) root.openPopover(kind)
        else root.openIslandAnchored(kind)
    }

    function focusWorkspace(id) {
        root.dismissTooltip()
        Svc.Workspaces.focusWorkspace(String(id))
    }

    // ── Botones de un icono ─────────────────────────────────────
    Component {
        id: launcherComponent
        IconChip {
            icon: "󰀻"
            active: Svc.UI.launcherOpen && !Svc.UI.overviewOpen
            onClicked: Svc.UI.toggleLauncher()
        }
    }

    Component {
        id: controlComponent
        IconChip {
            icon: "󰕮"
            active: root.panelOpen
            onClicked: root.openIslandAnchored("home")
        }
    }

    Component {
        id: settingsComponent
        IconChip {
            icon: "󰒓"
            active: Svc.UI.settingsOpen
            onClicked: Svc.UI.toggleSettings()
        }
    }

    Component {
        id: emptyComponent
        Item { implicitWidth: 0; implicitHeight: 0 }
    }

    // ── Workspaces ──────────────────────────────────────────────
    Component {
        id: workspacesComponent
        Rectangle {
            id: workspaces
            readonly property string style: Settings.workspaceStyle
            // Escritorio con ventanas, en los estilos sin número.
            readonly property color occupied: Colors.customDots ? Colors.barDots : Colors.barInk

            implicitWidth: workspacesRow.implicitWidth + (style === "numbers" ? 0 : 10)
            implicitHeight: root.chipHeight
            radius: Colors.pill(height)
            color: Colors.chipRest

            Row {
                id: workspacesRow
                anchors.centerIn: parent

                Repeater {
                    model: Svc.Workspaces.count(root.monitor)

                    delegate: Rectangle {
                        id: wsBtn
                        required property int index

                        readonly property int wsId: index + 1
                        readonly property bool isActive: (root.monitor?.activeWorkspace?.id ?? -1) === wsId
                        readonly property bool hasWindows: {
                            const ws = Svc.Workspaces.byId(wsId)
                            return ws ? ws.toplevels.values.length > 0 : false
                        }
                        readonly property bool numbered: workspaces.style === "numbers"

                        implicitWidth: numbered ? (isActive ? 38 : 24)
                            : workspaces.style === "dots" ? (isActive ? 30 : 16)
                            : workspaces.style === "bars" ? 13 : 21
                        implicitHeight: root.chipHeight
                        radius: Colors.pill(height)
                        color: numbered && isActive ? Colors.barAccent
                            : wsPointer.containsMouse ? Colors.barControl : "transparent"

                        Behavior on color { ColorAnimation { duration: Colors.animFast } }
                        Behavior on implicitWidth {
                            NumberAnimation {
                                duration: Colors.animShape
                                easing.type: Easing.OutBack
                                easing.overshoot: Colors.overshoot
                            }
                        }

                        Text {
                            visible: wsBtn.numbered
                            anchors.centerIn: parent
                            text: wsBtn.wsId.toString()
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeXs
                            font.weight: wsBtn.isActive || wsBtn.hasWindows
                                ? Font.DemiBold : Font.Normal
                            color: wsBtn.isActive ? Colors.inkOn(Colors.barAccent)
                                : wsBtn.hasWindows ? Colors.barInk : Colors.chipSoftInk

                            Behavior on color { ColorAnimation { duration: Colors.animFast } }
                        }

                        // Ocupado y no activo: un punto bajo el número.
                        Rectangle {
                            visible: wsBtn.numbered && wsBtn.hasWindows && !wsBtn.isActive
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 1
                            width: 4
                            height: 3
                            radius: 1.5
                            color: Colors.barDots
                        }

                        // Punto: el activo se estira, el ocupado va relleno.
                        Rectangle {
                            visible: workspaces.style === "dots"
                            anchors.centerIn: parent
                            width: wsBtn.isActive ? 22 : 8
                            height: 8
                            radius: Colors.pill(height)
                            color: wsBtn.isActive ? Colors.barAccent
                                : wsBtn.hasWindows ? workspaces.occupied : Qt.lighter(Colors.barControl, 1.3)

                            Behavior on width {
                                NumberAnimation {
                                    duration: Colors.animShape
                                    easing.type: Easing.OutBack
                                    easing.overshoot: Colors.overshoot
                                }
                            }
                        }

                        // Barra vertical: activa más alta y con acento.
                        Rectangle {
                            visible: workspaces.style === "bars"
                            anchors.centerIn: parent
                            width: 5
                            height: wsBtn.isActive ? 16 : (wsBtn.hasWindows ? 11 : 6)
                            radius: Colors.pill(width)
                            color: wsBtn.isActive ? Colors.barAccent
                                : wsBtn.hasWindows ? workspaces.occupied : Qt.lighter(Colors.barControl, 1.3)

                            Behavior on height { NumberAnimation { duration: Colors.animFast } }
                        }

                        // Anillo: contorno activo, relleno si tiene ventanas.
                        Rectangle {
                            visible: workspaces.style === "rings"
                            anchors.centerIn: parent
                            width: 14
                            height: 14
                            radius: Colors.pill(height)
                            color: "transparent"
                            border.width: 2
                            border.color: wsBtn.isActive ? Colors.barAccent
                                : wsBtn.hasWindows ? workspaces.occupied : Qt.lighter(Colors.barControl, 1.3)

                            Rectangle {
                                anchors.centerIn: parent
                                width: wsBtn.hasWindows ? 6 : 0
                                height: width
                                radius: Colors.pill(height)
                                color: parent.border.color
                            }
                        }

                        MouseArea {
                            id: wsPointer
                            anchors.fill: parent
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            cursorShape: Qt.PointingHandCursor
                            onClicked: mouse => {
                                if (mouse.button === Qt.RightButton) {
                                    root.dismissTooltip()
                                    Svc.UI.toggleOverview()
                                } else {
                                    root.focusWorkspace(wsBtn.wsId)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // ── Textos ──────────────────────────────────────────────────
    Component {
        id: clockComponent
        TimeText {
            text: Svc.Clock.timeShort
            font.pixelSize: Colors.fontSizeLg
            font.weight: Font.Bold
            restColor: Colors.barInk
        }
    }

    Component {
        id: dateComponent
        TimeText { text: Svc.Clock.dateShort }
    }

    Component {
        id: timeComponent
        TimeText { text: Svc.Clock.timeShort }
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
        id: gpuComponent
        StatChip {
            icon: "󰢮"
            value: Svc.Gpu.available ? Math.round(Svc.Gpu.usage) + "%" : "—"
            ratio: Svc.Gpu.usage / 100
            visual: Settings.gpuVisual
            onClicked: root.openIslandAnchored("system")
        }
    }

    Component {
        id: vpnComponent
        StatChip {
            icon: "󰖂"
            value: Svc.Vpn.connected ? "VPN" : "—"
            ratio: Svc.Vpn.connected ? 1 : 0
            onClicked: root.openModulePanel("vpn")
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
        id: mouseComponent
        StatChip {
            icon: "󰍽"
            value: Svc.Mouse.label
            ratio: Math.max(0, Svc.Mouse.percent) / 100
            alert: Svc.Mouse.low
            onClicked: root.openModulePanel("mouse")
        }
    }

    Component {
        id: updatesComponent
        StatChip {
            icon: "󰚰"
            value: Svc.Updates.label
            ratio: Svc.Updates.count > 0 ? 1 : 0
            onClicked: root.openModulePanel("updates")
        }
    }

    // Clic en el icono: silenciar. Rueda: volumen. Resto: panel.
    Component {
        id: microphoneComponent
        BarChip {
            id: micChip

            active: root.panelOpen
            onClicked: root.openModulePanel("microphone")

            WheelHandler {
                onWheel: event => Svc.Microphone.setVolume(Svc.Microphone.volume
                    + (event.angleDelta.y > 0 ? 5 : -5))
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: 18
                horizontalAlignment: Text.AlignHCenter
                text: Svc.Microphone.icon
                font.family: Colors.iconFont
                font.pixelSize: Colors.iconSize
                color: micChip.active ? micChip.ink
                    : Svc.Microphone.muted ? Colors.red
                    : Svc.Microphone.inUse ? Colors.barAccent : micChip.ink

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -3
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Svc.Microphone.toggleMute()
                }
            }

            Text {
                visible: Settings.chipFigure === "always"
                    || (Settings.chipFigure === "hover" && micChip.hovered)
                anchors.verticalCenter: parent.verticalCenter
                width: micMetrics.advanceWidth
                text: !Svc.Microphone.ready ? "—"
                    : Svc.Microphone.muted ? "Mute" : Svc.Microphone.volume + "%"
                font: micMetrics.font
                color: Svc.Microphone.muted ? micChip.softInk : micChip.ink

                TextMetrics {
                    id: micMetrics
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    font.features: { "tnum": 1 }
                    text: "100%"
                }
            }
        }
    }

    Component {
        id: volumeComponent
        VolumeChip {}
    }

    // ── Icono con cifra ─────────────────────────────────────────
    Component {
        id: githubComponent
        IconChip {
            icon: "󰊤"
            text: Svc.Github.available && Svc.Github.total > 0 ? Svc.Github.totalLabel : ""
            highlighted: Svc.Github.available
            active: root.panelOpen
            onClicked: root.openIslandAnchored("github")
        }
    }

    Component {
        id: weatherComponent
        IconChip {
            icon: Svc.Weather.icon
            text: Svc.Weather.temperature
            highlighted: Svc.Weather.available
            active: root.panelOpen
            onClicked: root.openIslandAnchored("weather")
        }
    }

    Component {
        id: clipboardComponent
        IconChip {
            icon: "󰅍"
            text: Svc.Clipboard.count > 0 ? String(Svc.Clipboard.count) : ""
            highlighted: Svc.Clipboard.count > 0
            active: root.panelOpen
            onClicked: root.openModulePanel("clipboard")
        }
    }

    Component {
        id: notesComponent
        IconChip {
            icon: "󰠮"
            text: Svc.Notes.pendingCount > 0 ? String(Svc.Notes.pendingCount) : ""
            highlighted: Svc.Notes.pendingCount > 0
            active: root.panelOpen
            onClicked: root.openIslandAnchored("notes")
        }
    }

    Component {
        id: pomodoroComponent
        IconChip {
            icon: "󰔛"
            text: Svc.Pomodoro.running ? Svc.Pomodoro.timeText : ""
            highlighted: Svc.Pomodoro.running
            active: root.panelOpen
            onClicked: root.openIslandAnchored("pomodoro")
        }
    }

    Component {
        id: notificationsComponent
        BarChip {
            id: notifChip
            active: root.panelOpen
            onClicked: root.openModulePanel("notifications")

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: Svc.Notifications.dnd ? "󰂛" : "󰂚"
                font.family: Colors.iconFont
                font.pixelSize: Colors.iconSize
                color: notifChip.active ? notifChip.ink
                    : Svc.Notifications.dnd ? Colors.yellow
                    : Svc.Notifications.count > 0 ? notifChip.ink : notifChip.softInk
            }

            Rectangle {
                visible: Svc.Notifications.count > 0
                anchors.verticalCenter: parent.verticalCenter
                width: Math.max(height, badge.implicitWidth + 9)
                height: 16
                radius: Colors.pill(height)
                color: Colors.red

                Text {
                    id: badge
                    anchors.centerIn: parent
                    text: Svc.Notifications.count > 9 ? "9+" : Svc.Notifications.count
                    color: Colors.inkOn(Colors.red)
                    font.family: Colors.fontUi
                    font.pixelSize: 11
                    font.weight: Font.Bold
                }
            }
        }
    }

    // ── Media ───────────────────────────────────────────────────
    Component {
        id: mediaComponent
        BarChip {
            id: mediaChip
            active: root.panelOpen
            onClicked: root.openModulePanel("media")

            MediaArt {
                visible: Settings.mediaVisual === "cover"
                width: 18
                height: 18
                radius: Colors.shapeInner
                iconSize: 12
                anchors.verticalCenter: parent.verticalCenter
            }

            SoundWave {
                visible: Settings.mediaVisual === "wave"
                width: 20
                height: 14
                bars: 4
                level: Svc.Audio.volume / 100
                seed: Svc.Media.songSeed
                active: Svc.Media.playing
                barColor: mediaChip.active ? mediaChip.ink
                    : Svc.Media.available ? Colors.barWave : mediaChip.softInk
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                width: Math.min(implicitWidth, 118)
                visible: Svc.Media.available && text.length > 0
                text: Svc.Media.title
                textFormat: Text.PlainText
                elide: Text.ElideRight
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                color: mediaChip.ink
                anchors.verticalCenter: parent.verticalCenter
            }

            Row {
                visible: Svc.Media.available
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2

                TransportGlyph {
                    icon: "󰒮"
                    chip: mediaChip
                    onClicked: Svc.Media.previous()
                }

                TransportGlyph {
                    icon: Svc.Media.playing ? "󰏤" : "󰐊"
                    chip: mediaChip
                    onClicked: Svc.Media.toggle()
                }

                TransportGlyph {
                    icon: "󰒭"
                    chip: mediaChip
                    onClicked: Svc.Media.next()
                }
            }
        }
    }

    // ── Bandeja del sistema ─────────────────────────────────────
    Component {
        id: trayComponent
        Rectangle {
            id: trayChip
            readonly property var entries: Svc.Tray.entries
            readonly property int slot: 26
            // Mientras se arrastra, los demás iconos enseñan cómo quedarán.
            property string dragKey: ""
            property int dragIndex: 0
            property real pointerAt: 0
            // Fuera de la bandeja, o con un solo icono, se mueve ella por la barra.
            property bool movingAll: false
            readonly property var order: {
                if (trayChip.dragKey === "") return Svc.Tray.keys
                const list = Svc.Tray.keys.filter(key => key !== trayChip.dragKey)
                list.splice(trayChip.dragIndex, 0, trayChip.dragKey)
                return list
            }

            function openMenu(item, icon) {
                // Con el de otro icono abierto, se cambia en vez de cerrarse.
                if (Svc.Tray.selected !== item) Svc.Popover.close()
                Svc.Tray.select(item)
                root.openPopover("tray", icon)
            }

            visible: entries.length > 0
            implicitWidth: visible ? trayIcons.width + 10 : 0
            implicitHeight: root.chipHeight
            radius: Colors.pill(height)
            color: Colors.chipRest
            opacity: movingAll ? 0.4 : 1

            Item {
                id: trayIcons
                anchors.centerIn: parent
                width: trayChip.entries.length * trayChip.slot - 2
                height: root.chipHeight

                Repeater {
                    model: trayChip.entries

                    delegate: Rectangle {
                        id: trayIconSlot
                        required property var modelData
                        readonly property var item: modelData.item
                        readonly property bool dragging: trayChip.dragKey === modelData.key

                        x: dragging
                            ? Math.max(0, Math.min(trayIcons.width - width, trayChip.pointerAt - width / 2))
                            : trayChip.order.indexOf(modelData.key) * trayChip.slot
                        z: dragging ? 1 : 0
                        width: 24
                        height: root.chipHeight
                        radius: Colors.pill(height)
                        color: trayPointer.containsMouse || dragging ? Colors.barControl : "transparent"

                        Accessible.role: Accessible.Button
                        Accessible.name: Svc.Tray.label(item)
                        Accessible.onPressAction: trayChip.openMenu(item, trayIconSlot)

                        Behavior on x {
                            enabled: trayChip.dragKey !== "" && !trayIconSlot.dragging
                            NumberAnimation { duration: Colors.animNormal; easing.type: Easing.OutCubic }
                        }

                        Image {
                            id: trayIcon
                            anchors.centerIn: parent
                            width: 16
                            height: 16
                            source: {
                                const icon = trayIconSlot.item?.icon || ""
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
                            color: Colors.chipSoftInk
                            font.family: Colors.iconFont
                            font.pixelSize: 14
                        }

                        MouseArea {
                            id: trayPointer
                            property real pressAt: 0
                            property bool dragged: false

                            anchors.fill: parent
                            hoverEnabled: true
                            preventStealing: true
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            cursorShape: trayIconSlot.dragging ? Qt.ClosedHandCursor : Qt.PointingHandCursor
                            onPressed: mouse => {
                                pressAt = mapToItem(trayIcons, mouse.x, 0).x
                                dragged = false
                                if (mouse.button === Qt.LeftButton) root.barWindow.grabbing = true
                            }
                            onPositionChanged: mouse => {
                                if (!(pressedButtons & Qt.LeftButton)) return
                                const at = mapToItem(trayIcons, mouse.x, 0).x
                                if (!dragged && Math.abs(at - pressAt) < 8) return
                                dragged = true
                                root.dismissTooltip()
                                trayChip.movingAll = trayChip.entries.length < 2
                                    || at < -12 || at > trayIcons.width + 12
                                if (trayChip.movingAll) {
                                    trayChip.dragKey = ""
                                    root.barWindow.dragModule(root.moduleId,
                                        mapToItem(null, mouse.x, 0).x, trayIcon.source.toString())
                                    return
                                }
                                root.barWindow.dragSpot = null
                                trayChip.pointerAt = at
                                trayChip.dragIndex = Math.max(0, Math.min(trayChip.entries.length - 1,
                                    Math.floor(at / trayChip.slot)))
                                trayChip.dragKey = trayIconSlot.modelData.key
                            }
                            onReleased: {
                                root.barWindow.grabbing = false
                                if (!dragged) return
                                if (trayChip.movingAll) {
                                    trayChip.movingAll = false
                                    root.barWindow.dropModule(root.moduleId)
                                    return
                                }
                                // La lista se rehace al guardar: se copia antes.
                                const order = trayChip.order
                                trayChip.dragKey = ""
                                Svc.Tray.reorder(order)
                            }
                            onCanceled: {
                                trayChip.dragKey = ""
                                trayChip.movingAll = false
                                root.barWindow.cancelDrag()
                            }
                            // La aplicación puede cerrarse con su icono pulsado.
                            Component.onDestruction: if (pressed) root.barWindow?.cancelDrag()
                            onClicked: mouse => {
                                if (dragged) return
                                if (mouse.button === Qt.RightButton || trayIconSlot.item.onlyMenu)
                                    trayChip.openMenu(trayIconSlot.item, trayIconSlot)
                                else
                                    trayIconSlot.item.activate()
                            }
                            onWheel: event => trayIconSlot.item.scroll(event.angleDelta.y > 0 ? 1 : -1, false)
                        }
                    }
                }
            }
        }
    }

    // Indicador con icono, anillo, barras o pulso, según los ajustes.
    component StatChip: BarChip {
        id: chip
        property string icon
        property string value
        property real ratio: 0
        property string visual: "default"
        property bool alert: false

        readonly property bool ring: Settings.chipStyle === "ring"
        readonly property bool bars: visual === "bars"
        readonly property bool pulse: visual === "pulse"
        readonly property bool showValue: Settings.chipFigure === "always"
            || (Settings.chipFigure === "hover" && chip.hovered)
        readonly property color mark: chip.active ? chip.ink
            : chip.alert ? Colors.red : Colors.barAccent
        readonly property color figure: chip.alert && !chip.active ? Colors.red : chip.ink
        property int tick: 0

        active: root.panelOpen

        function _barLevel(index) {
            const base = Math.max(0.08, Math.min(1, chip.ratio))
            if (!Colors.animations)
                return 0.2 + 0.7 * base
            const wave = 0.25 + 0.75 * Math.abs(Math.sin(chip.tick * 0.38 + index * 1.3))
            return Math.max(0.08, wave * (0.35 + 0.65 * base))
        }

        Item {
            width: 20
            height: parent.height

            Timer {
                interval: 170
                repeat: true
                running: Colors.animations && chip.bars
                onTriggered: chip.tick++
            }

            Text {
                anchors.centerIn: parent
                visible: !chip.bars
                text: chip.icon
                font.family: Colors.iconFont
                font.pixelSize: chip.ring ? 11 : Colors.iconSize
                color: chip.figure
            }

            Shape {
                anchors.centerIn: parent
                width: 20
                height: 20
                visible: chip.ring && !chip.bars && !chip.pulse
                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    fillColor: "transparent"
                    strokeColor: Qt.rgba(chip.mark.r, chip.mark.g, chip.mark.b, 0.25)
                    strokeWidth: 2.5
                    PathAngleArc {
                        centerX: 10
                        centerY: 10
                        radiusX: 8.5
                        radiusY: 8.5
                        startAngle: -90
                        sweepAngle: 360
                    }
                }

                ShapePath {
                    fillColor: "transparent"
                    strokeColor: chip.ratio > 0 ? chip.mark : "transparent"
                    strokeWidth: 2.5
                    capStyle: ShapePath.RoundCap
                    PathAngleArc {
                        centerX: 10
                        centerY: 10
                        radiusX: 8.5
                        radiusY: 8.5
                        startAngle: -90
                        sweepAngle: 360 * Math.max(0, Math.min(1, chip.ratio))
                    }
                }
            }

            Rectangle {
                anchors.centerIn: parent
                width: 18
                height: 18
                radius: 9
                color: "transparent"
                border.width: 1
                border.color: chip.mark
                visible: chip.pulse

                SequentialAnimation on scale {
                    running: chip.pulse && Colors.animations
                    loops: Animation.Infinite
                    NumberAnimation { from: 0.85; to: 1.25; duration: 850; easing.type: Easing.OutQuad }
                    NumberAnimation { from: 1.25; to: 0.85; duration: 0 }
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
                        height: Math.max(2, 16 * chip._barLevel(index))
                        radius: 1.5
                        color: chip.mark
                        anchors.verticalCenter: parent.verticalCenter

                        Behavior on height { NumberAnimation { duration: 150; easing.type: Easing.OutQuad } }
                    }
                }
            }
        }

        Text {
            // Ancho fijo: la barra no se mueve al cambiar la cifra.
            width: valueMetrics.advanceWidth
            visible: chip.showValue
            anchors.verticalCenter: parent.verticalCenter
            text: chip.value
            font: valueMetrics.font
            color: chip.figure

            TextMetrics {
                id: valueMetrics
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                font.features: { "tnum": 1 }
                text: "100%"
            }
        }
    }

    // ── Control de volumen ──────────────────────────────────────
    component VolumeChip: BarChip {
        id: volumeChip

        readonly property string mode: Settings.volumeMode
        property bool pinned: false
        property bool collapsed: false
        readonly property bool expanded: !collapsed && (mode === "full"
            || (mode === "hover" && hovered) || pinned)
        readonly property bool bars: Settings.soundVisual === "bars"

        active: root.panelOpen
        onClicked: root.openModulePanel("volume")

        WheelHandler {
            onWheel: event => {
                if (event.angleDelta.y > 0) Svc.Audio.increaseVolume(5)
                else Svc.Audio.decreaseVolume(5)
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: 18
            text: Svc.Audio.icon
            font.family: Colors.iconFont
            font.pixelSize: Colors.iconSize
            color: Svc.Audio.muted ? volumeChip.softInk : volumeChip.ink

            MouseArea {
                anchors.fill: parent
                anchors.margins: -3
                cursorShape: Qt.PointingHandCursor
                onClicked: Svc.Audio.toggleMute()
            }
        }

        Text {
            visible: Settings.chipFigure !== "never"
            anchors.verticalCenter: parent.verticalCenter
            width: volumeMetrics.advanceWidth
            text: !Svc.Audio.ready ? "—"
                : Svc.Audio.muted ? "Mute" : Svc.Audio.volume + "%"
            font: volumeMetrics.font
            color: Svc.Audio.muted ? volumeChip.softInk : volumeChip.ink
            opacity: Settings.chipFigure === "always" || volumeChip.hovered ? 1 : 0

            TextMetrics {
                id: volumeMetrics
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                font.features: { "tnum": 1 }
                text: "100%"
            }
        }

        // Zona que se contrae: slider o ecualizador.
        Item {
            width: volumeChip.expanded ? 84 : 0
            height: parent.height
            clip: true
            visible: width > 0

            Behavior on width { NumberAnimation { duration: Colors.animFast } }

            ThickSlider {
                visible: !volumeChip.bars
                width: 84
                implicitHeight: 12
                anchors.verticalCenter: parent.verticalCenter
                activeFocusOnTab: false
                accessibleName: "Volumen"
                fill: volumeChip.active ? volumeChip.ink
                    : Svc.Audio.muted ? Colors.textMuted : Colors.barAccent
                track: volumeChip.active
                    ? Qt.rgba(volumeChip.ink.r, volumeChip.ink.g, volumeChip.ink.b, 0.28)
                    : volumeChip.hovered ? Qt.lighter(Colors.barControl, 1.3) : Colors.barControl
                value: Svc.Audio.volume / 100
                onMoved: value => Svc.Audio.setVolume(Math.round(value * 100))
            }

            SoundWave {
                visible: volumeChip.bars
                anchors.centerIn: parent
                width: 74
                height: 16
                bars: 9
                level: Svc.Audio.volume / 100
                active: Svc.Media.playing && !Svc.Audio.muted
                barColor: volumeChip.active ? volumeChip.ink
                    : Svc.Audio.muted ? volumeChip.softInk : Colors.barAccent
            }
        }

        // En modo contraíble, un clic en este botón fija el slider abierto.
        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: 12
            horizontalAlignment: Text.AlignHCenter
            text: volumeChip.expanded ? "󰅁" : "󰅂"
            color: volumeChip.softInk
            font.family: Colors.iconFont
            font.pixelSize: 13

            MouseArea {
                anchors.fill: parent
                anchors.margins: -3
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (volumeChip.mode === "full") volumeChip.collapsed = !volumeChip.collapsed
                    else volumeChip.pinned = !volumeChip.pinned
                }
            }
        }
    }
}
