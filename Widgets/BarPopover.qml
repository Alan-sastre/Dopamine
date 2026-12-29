import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import Quickshell.Hyprland
import "../Config"
import "../Services" as Svc

// Panel flotante anclado a un módulo de la barra. Se usa para los widgets
// que no necesitan la isla completa: reproductor, volumen, notificaciones
// y batería. La ventana mide solo lo que ocupa el panel, así que no roba
// clics al resto del escritorio.
PanelWindow {
    id: root

    readonly property var pop: Svc.Popover
    readonly property bool shown: pop.open && pop.screen !== null
    readonly property int contentWidth: pop.popupWidth

    screen: pop.screen
    visible: shown
    implicitWidth: contentWidth + 16
    implicitHeight: body.implicitHeight + 48

    anchors {
        top: shown && pop.atTop
        bottom: shown && !pop.atTop
        left: true
    }
    margins {
        top: pop.atTop ? pop.barExtent + pop.gap : 0
        bottom: pop.atTop ? 0 : pop.barExtent + pop.gap
        left: Math.max(4, pop.leftX - 8)
    }

    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    WlrLayershell.namespace: "dopamine-popover"

    property bool grabArmed: false
    property string copiedId: ""

    Timer {
        id: copiedReset
        interval: 1400
        onTriggered: root.copiedId = ""
    }

    Timer {
        id: armGrab
        interval: 280
        onTriggered: root.grabArmed = true
    }

    HyprlandFocusGrab {
        windows: [root]
        active: root.shown && root.grabArmed
        onCleared: Svc.Popover.close()
    }

    Item {
        id: focusScope
        anchors.fill: parent
        focus: true

        Keys.onEscapePressed: Svc.Popover.close()
    }

    onVisibleChanged: {
        root.grabArmed = false
        if (root.visible) {
            opened = false
            focusScope.forceActiveFocus()
            openDelay.restart()
            armGrab.restart()
        }
    }

    property bool opened: false

    Timer {
        id: openDelay
        interval: 16
        onTriggered: root.opened = true
    }

    RectangularShadow {
        anchors.fill: panel
        radius: panel.radius
        blur: 30
        color: Qt.rgba(0, 0, 0, 0.5)
        offset.x: 0
        offset.y: 8
        z: -1
    }

    Rectangle {
        id: panel
        anchors.fill: parent
        anchors.margins: 8
        radius: Math.max(16, Colors.radiusLg)
        color: Colors.menuSurface
        border.width: 1
        border.color: Qt.rgba(Colors.border.r, Colors.border.g, Colors.border.b, 0.6)
        clip: true

        opacity: root.opened ? 1 : 0
        scale: root.opened ? 1 : 0.97
        transformOrigin: root.pop.atTop ? Item.Top : Item.Bottom

        Behavior on opacity { NumberAnimation { duration: Colors.animNormal; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: Colors.animNormal; easing.type: Easing.OutCubic } }

        MouseArea { anchors.fill: parent }

        Column {
            id: body
            width: panel.width - 32
            x: 16
            y: 16
            spacing: 12

            Item {
                width: parent.width
                height: 22

                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.pop.kind === "media" ? "REPRODUCIENDO"
                        : root.pop.kind === "volume" ? "AUDIO"
                        : root.pop.kind === "notifications" ? "NOTIFICACIONES"
                        : root.pop.kind === "clipboard" ? "PORTAPAPELES"
                        : root.pop.kind === "vpn" ? "VPN"
                        : root.pop.kind === "control" ? "CENTRO DE CONTROL"
                        : "BATERÍA"
                    color: Colors.textMuted
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    font.weight: Font.DemiBold
                    font.letterSpacing: 1.2
                }

                Text {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: "󰅖"
                    color: closeMouse.containsMouse ? Colors.red : Colors.textMuted
                    font.family: Colors.iconFont
                    font.pixelSize: 13

                    MouseArea {
                        id: closeMouse
                        anchors.fill: parent
                        anchors.margins: -5
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Svc.Popover.close()
                    }
                }
            }

            Loader {
                width: parent.width
                sourceComponent: root.pop.kind === "media" ? mediaContent
                    : root.pop.kind === "volume" ? volumeContent
                    : root.pop.kind === "notifications" ? notificationsContent
                    : root.pop.kind === "clipboard" ? clipboardContent
                    : root.pop.kind === "vpn" ? vpnContent
                    : root.pop.kind === "control" ? controlContent
                    : batteryContent
            }
        }
    }

    // ── Reproductor ─────────────────────────────────────────────
    Component {
        id: mediaContent
        Column {
            width: parent.width
            spacing: 12

            Row {
                width: parent.width
                spacing: 12

                MediaArt {
                    width: 56
                    height: 56
                    radius: 10
                    iconSize: 24
                }

                Column {
                    width: parent.width - 68
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 3

                    Text {
                        width: parent.width
                        text: Svc.Media.available ? Svc.Media.title : "Sin reproductor"
                        color: Colors.text
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeMd
                        font.weight: Font.Medium
                        elide: Text.ElideRight
                    }

                    Text {
                        width: parent.width
                        text: Svc.Media.available
                            ? (Svc.Media.artist || Svc.Media.identity || "Reproductor")
                            : "Abre algo en tu reproductor"
                        color: Colors.textMuted
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                        elide: Text.ElideRight
                    }

                    Text {
                        width: parent.width
                        visible: Svc.Media.available
                        text: Svc.Media.album || "Álbum desconocido"
                        color: Colors.textSubtle
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                        elide: Text.ElideRight
                    }

                    SoundWave {
                        visible: Settings.mediaVisual === "wave"
                        width: 46
                        height: 10
                        bars: 4
                        level: Svc.Audio.volume / 100
                        seed: Svc.Media.songSeed
                        active: Svc.Media.playing
                    }
                }
            }

            Item {
                width: parent.width
                height: 12
                visible: Svc.Media.available

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    height: 4
                    radius: 2
                    color: Colors.surface

                    Rectangle {
                        width: parent.width * Svc.Media.progress
                        height: parent.height
                        radius: 2
                        color: Colors.accent
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    function seekAt(x) { Svc.Media.seek(x / width) }
                    onPressed: mouse => seekAt(mouse.x)
                    onPositionChanged: mouse => { if (pressed) seekAt(mouse.x) }
                }
            }

            Item {
                width: parent.width
                height: 32

                Row {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8

                    PopButton {
                        icon: "󰒮"
                        enabled: Svc.Media.available
                        onClicked: Svc.Media.previous()
                    }

                    Rectangle {
                        width: 38
                        height: 32
                        radius: 10
                        color: playMouse.containsMouse ? Colors.accent : Colors.overlay

                        Behavior on color { ColorAnimation { duration: Colors.animFast } }

                        Text {
                            anchors.centerIn: parent
                            text: Svc.Media.playing ? "󰏤" : "󰐊"
                            color: playMouse.containsMouse ? Colors.bg : Colors.text
                            font.family: Colors.iconFont
                            font.pixelSize: 15
                        }

                        MouseArea {
                            id: playMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Svc.Media.toggle()
                        }
                    }

                    PopButton {
                        icon: "󰒭"
                        enabled: Svc.Media.available
                        onClicked: Svc.Media.next()
                    }
                }

                PopButton {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    icon: "󰕰"
                    text: "Isla"
                    onClicked: {
                        Svc.Popover.close()
                        Svc.UI.openIsland("media")
                    }
                }
            }
        }
    }

    // ── Volumen ─────────────────────────────────────────────────
    Component {
        id: volumeContent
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
                    font.pixelSize: 30
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2

                    Text {
                        text: Svc.Audio.ready
                            ? (Svc.Audio.muted ? "Silenciado" : Svc.Audio.volume + "%")
                            : "Sin audio"
                        color: Colors.text
                        font.family: Colors.fontFamily
                        font.pixelSize: Colors.fontSizeXl
                        font.bold: true
                    }

                    Text {
                        width: 240
                        text: Svc.Audio.sinkName || "Salida predeterminada"
                        color: Colors.textMuted
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                        elide: Text.ElideRight
                    }
                }
            }

            SliderBar {
                width: parent.width
                value: Svc.Audio.volume / 100
                onMoved: value => Svc.Audio.setVolume(Math.round(value * 100))
            }

            Item {
                width: parent.width
                height: 30

                PopButton {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    icon: Svc.Audio.muted ? "󰝟" : "󰕾"
                    text: Svc.Audio.muted ? "Quitar mute" : "Silenciar"
                    onClicked: Svc.Audio.toggleMute()
                }

                PopButton {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    icon: "󰕰"
                    text: "Isla"
                    onClicked: {
                        Svc.Popover.close()
                        Svc.UI.openIsland("volume")
                    }
                }
            }
        }
    }

    // ── Notificaciones ──────────────────────────────────────────
    Component {
        id: notificationsContent
        Column {
            width: parent.width
            spacing: 10

            Row {
                width: parent.width
                spacing: 10

                Rectangle {
                    width: 38
                    height: 38
                    radius: 12
                    color: Qt.rgba((Svc.Notifications.dnd ? Colors.yellow : Colors.accent).r,
                        (Svc.Notifications.dnd ? Colors.yellow : Colors.accent).g,
                        (Svc.Notifications.dnd ? Colors.yellow : Colors.accent).b, 0.16)

                    Text {
                        anchors.centerIn: parent
                        text: Svc.Notifications.dnd ? "󰂛" : "󰂚"
                        color: Svc.Notifications.dnd ? Colors.yellow : Colors.accent
                        font.family: Colors.iconFont
                        font.pixelSize: 18
                    }
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 1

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
                            : "Dopamine · centro nativo"
                        color: Svc.Notifications.dnd ? Colors.yellow : Colors.textMuted
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                    }
                }
            }

            Column {
                width: parent.width
                spacing: 7
                visible: Svc.Notifications.items.length > 0

                Repeater {
                    model: Svc.Notifications.items.slice(0, 3)

                    delegate: NotificationCard {
                        required property var modelData

                        notification: modelData
                        compact: true
                        onDismissRequested: Svc.Notifications.dismiss(modelData.id)
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 54
                radius: Colors.radiusSm
                color: Colors.overlay
                visible: Svc.Notifications.items.length === 0

                Row {
                    anchors.centerIn: parent
                    spacing: 7

                    Text {
                        text: "󰂜"
                        color: Colors.textSubtle
                        font.family: Colors.iconFont
                        font.pixelSize: 15
                    }

                    Text {
                        text: "Todo al día"
                        color: Colors.textMuted
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeSm
                    }
                }
            }

            Text {
                width: parent.width
                visible: Svc.Notifications.items.length > 3
                text: "+" + (Svc.Notifications.items.length - 3) + " más en la isla"
                color: Colors.textSubtle
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                horizontalAlignment: Text.AlignHCenter
            }

            Row {
                width: parent.width
                spacing: 8

                PopButton {
                    width: (parent.width - 8) / 2
                    icon: Svc.Notifications.dnd ? "󰂛" : "󰂚"
                    text: Svc.Notifications.dnd ? "Desactivar DND" : "No molestar"
                    onClicked: Svc.Notifications.toggleDnd()
                }

                PopButton {
                    width: (parent.width - 8) / 2
                    icon: "󰆴"
                    text: "Limpiar"
                    onClicked: Svc.Notifications.clearAll()
                }
            }

            PopButton {
                width: parent.width
                icon: "󰕰"
                text: "Ver todas en la isla"
                onClicked: {
                    Svc.Popover.close()
                    Svc.UI.openIsland("notifications")
                }
            }
        }
    }

    // ── Portapapeles ────────────────────────────────────────────
    Component {
        id: clipboardContent

        Column {
            id: clipRoot
            width: parent.width
            spacing: 8
            property string copiedId: ""

            Timer {
                id: copiedTimer
                interval: 1400
                onTriggered: clipRoot.copiedId = ""
            }

            Rectangle {
                width: parent.width
                height: 70
                radius: Colors.radiusSm
                color: Colors.overlay
                visible: Svc.Clipboard.count === 0

                Column {
                    anchors.centerIn: parent
                    spacing: 3

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "󰅍"
                        color: Colors.textSubtle
                        font.family: Colors.iconFont
                        font.pixelSize: 20
                    }

                    Text {
                        text: "Nada copiado todavía"
                        color: Colors.textMuted
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeSm
                    }
                }
            }

            Repeater {
                model: Svc.Clipboard.items.slice(0, 6)

                delegate: Rectangle {
                    id: clipRow
                    required property var modelData

                    width: clipRoot.width
                    height: 48
                    radius: Colors.radiusSm
                    color: clipMouse.containsMouse ? Colors.overlay : Colors.surface

                    Behavior on color { ColorAnimation { duration: Colors.animFast } }

                    Row {
                        anchors {
                            fill: parent
                            leftMargin: 10
                            rightMargin: 8
                        }
                        spacing: 8

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: clipRoot.copiedId === modelData.id ? "󰄬" : "󰅍"
                            color: clipRoot.copiedId === modelData.id ? Colors.accent : Colors.textMuted
                            font.family: Colors.iconFont
                            font.pixelSize: 14
                        }

                        Column {
                            width: parent.width - 88
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 2

                            Text {
                                width: parent.width
                                text: modelData.preview
                                color: Colors.text
                                font.family: Colors.fontUi
                                font.pixelSize: Colors.fontSizeSm
                                elide: Text.ElideRight
                            }

                            Text {
                                text: clipRoot.copiedId === modelData.id
                                    ? "Copiado" : Svc.Clipboard.ago(modelData.time)
                                color: clipRoot.copiedId === modelData.id ? Colors.accent : Colors.textSubtle
                                font.family: Colors.fontUi
                                font.pixelSize: Colors.fontSizeXs
                            }
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "󰅖"
                            color: deleteMouse.containsMouse ? Colors.red : Colors.textSubtle
                            font.family: Colors.iconFont
                            font.pixelSize: 11

                            MouseArea {
                                id: deleteMouse
                                anchors.fill: parent
                                anchors.margins: -8
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    Svc.Clipboard.removeItem(modelData.id)
                                    Svc.Toast.info("Elemento eliminado del portapapeles")
                                }
                            }
                        }
                    }

                    MouseArea {
                        id: clipMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            Svc.Clipboard.copy(modelData.id)
                            Svc.Toast.success("Elemento copiado al portapapeles")
                            clipRoot.copiedId = modelData.id
                            copiedTimer.restart()
                        }
                    }
                }
            }

            Item {
                width: parent.width
                height: 24
                visible: Svc.Clipboard.count > 0

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Svc.Clipboard.count + (Svc.Clipboard.count === 1 ? " elemento" : " elementos")
                    color: Colors.textSubtle
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                }

                Text {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Vaciar historial"
                    color: clearMouse.containsMouse ? Colors.red : Colors.textMuted
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs

                    MouseArea {
                        id: clearMouse
                        anchors.fill: parent
                        anchors.margins: -5
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            Svc.Clipboard.clear()
                            Svc.Toast.info("Historial del portapapeles vaciado")
                        }
                    }
                }
            }
        }
    }

    // ── Centro de control ───────────────────────────────────────
    Component {
        id: controlContent

        Column {
            width: parent.width
            spacing: 12

            Grid {
                width: parent.width
                columns: 2
                spacing: 8

                ControlTile {
                    width: (parent.width - parent.spacing) / 2
                    icon: Svc.SystemControls.wifiEnabled ? "󰖩" : "󰖪"
                    label: "Wi-Fi"
                    detail: Svc.SystemControls.wifiEnabled ? "Conectado" : "Desactivado"
                    active: Svc.SystemControls.wifiEnabled
                    onClicked: Svc.SystemControls.toggleWifi()
                }

                ControlTile {
                    width: (parent.width - parent.spacing) / 2
                    icon: Svc.SystemControls.bluetoothEnabled ? "󰂯" : "󰂲"
                    label: "Bluetooth"
                    detail: Svc.SystemControls.bluetoothEnabled ? "Activado" : "Desactivado"
                    active: Svc.SystemControls.bluetoothEnabled
                    onClicked: Svc.SystemControls.toggleBluetooth()
                }

                ControlTile {
                    width: (parent.width - parent.spacing) / 2
                    icon: Svc.Notifications.dnd ? "󰂛" : "󰂚"
                    label: "No molestar"
                    detail: Svc.Notifications.dnd ? "Activo" : "Inactivo"
                    active: Svc.Notifications.dnd
                    onClicked: Svc.Notifications.toggleDnd()
                }

                ControlTile {
                    width: (parent.width - parent.spacing) / 2
                    icon: Svc.SystemControls.powerProfile === "performance" ? "󰾅"
                        : Svc.SystemControls.powerProfile === "power-saver" ? "󰾇" : "󰾆"
                    label: "Energía"
                    detail: Svc.SystemControls.powerProfile === "performance" ? "Rendimiento"
                        : Svc.SystemControls.powerProfile === "power-saver" ? "Ahorro" : "Equilibrado"
                    onClicked: Svc.SystemControls.cyclePowerProfile()
                }
            }

            Row {
                width: parent.width
                spacing: 8

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Svc.Audio.icon
                    color: Svc.Audio.muted ? Colors.textMuted : Colors.text
                    font.family: Colors.iconFont
                    font.pixelSize: 16

                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -5
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Svc.Audio.toggleMute()
                    }
                }

                Text {
                    width: 34
                    anchors.verticalCenter: parent.verticalCenter
                    text: Svc.Audio.ready ? Svc.Audio.volume + "%" : "—"
                    color: Colors.text
                    font.family: Colors.fontFamily
                    font.pixelSize: Colors.fontSizeXs
                    horizontalAlignment: Text.AlignRight
                }

                SliderBar {
                    width: parent.width - 62
                    anchors.verticalCenter: parent.verticalCenter
                    value: Svc.Audio.volume / 100
                    onMoved: value => Svc.Audio.setVolume(Math.round(value * 100))
                }
            }

            Grid {
                width: parent.width
                columns: 2
                spacing: 8

                PopButton {
                    width: (parent.width - parent.spacing) / 2
                    icon: "󰌾"
                    text: "Bloquear"
                    onClicked: root.runAction("hyprlock")
                }

                PopButton {
                    width: (parent.width - parent.spacing) / 2
                    icon: "󰒲"
                    text: "Suspender"
                    onClicked: root.runAction("systemctl suspend")
                }

                PopButton {
                    width: (parent.width - parent.spacing) / 2
                    icon: "󰒓"
                    text: "Ajustes"
                    onClicked: {
                        Svc.Popover.close()
                        Svc.UI.showSettings()
                    }
                }

                PopButton {
                    width: (parent.width - parent.spacing) / 2
                    icon: "󰀻"
                    text: "Launcher"
                    onClicked: {
                        Svc.Popover.close()
                        Svc.UI.showLauncher()
                    }
                }
            }

            Row {
                width: parent.width
                height: 30
                spacing: 5
                visible: SystemTray.items.values.length > 0

                Repeater {
                    model: SystemTray.items.values.slice(0, 8)

                    delegate: Item {
                        required property var modelData

                        width: 30
                        height: 30

                        Rectangle {
                            anchors.fill: parent
                            radius: Colors.radiusSm
                            color: trayMouse.containsMouse ? Colors.overlay : "transparent"
                        }

                        Image {
                            id: popoverTrayIcon
                            anchors.centerIn: parent
                            width: 17
                            height: 17
                            source: {
                                const icon = modelData.icon || ""
                                if (icon === "")
                                    return ""
                                return icon.startsWith("image://") ? icon : Quickshell.iconPath(icon, "")
                            }
                            smooth: true
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: popoverTrayIcon.status !== Image.Ready || popoverTrayIcon.paintedWidth <= 0
                            text: "󰍜"
                            color: Colors.textMuted
                            font.family: Colors.iconFont
                            font.pixelSize: 14
                        }

                        MouseArea {
                            id: trayMouse
                            anchors.fill: parent
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: mouse => {
                                if (mouse.button === Qt.RightButton && modelData.hasMenu) {
                                    const p = mapToItem(null, width, height)
                                    modelData.display(root, p.x, p.y)
                                } else {
                                    modelData.activate()
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // ── VPN ─────────────────────────────────────────────────────
    Component {
        id: vpnContent
        Column {
            width: parent.width
            spacing: 12

            Row {
                width: parent.width
                spacing: 12

                Rectangle {
                    width: 42
                    height: 42
                    radius: 12
                    color: Svc.Vpn.connected
                        ? Qt.rgba(Colors.accent.r, Colors.accent.g, Colors.accent.b, 0.16)
                        : Colors.overlay

                    Text {
                        anchors.centerIn: parent
                        text: "󰖂"
                        color: Svc.Vpn.connected ? Colors.accent : Colors.textMuted
                        font.family: Colors.iconFont
                        font.pixelSize: 20
                    }
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2

                    Text {
                        text: Svc.Vpn.connected ? "VPN conectada" : "Sin VPN activa"
                        color: Colors.text
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeMd
                        font.weight: Font.Medium
                    }

                    Text {
                        width: 210
                        text: Svc.Vpn.connected
                            ? (Svc.Vpn.vpnName + " · " + Svc.Vpn.vpnType)
                            : "No hay ningún túnel VPN activo"
                        color: Svc.Vpn.connected ? Colors.accent : Colors.textMuted
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                        elide: Text.ElideRight
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 62
                radius: Colors.radiusSm
                color: Colors.overlay

                Column {
                    anchors {
                        fill: parent
                        leftMargin: 12
                        rightMargin: 12
                    }
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4

                    Text {
                        text: Svc.Vpn.connected ? "IP DE LA VPN" : "IP LOCAL"
                        color: Colors.textMuted
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                        font.letterSpacing: 1.1
                    }

                    Text {
                        text: Svc.Vpn.connected
                            ? (Svc.Vpn.ip || "Sin dirección")
                            : (Svc.Vpn.localIp || "Sin conexión")
                        color: Colors.text
                        font.family: Colors.fontFamily
                        font.pixelSize: Colors.fontSizeMd
                        elide: Text.ElideRight
                    }
                }
            }

            Row {
                width: parent.width
                spacing: 8

                PopButton {
                    width: (parent.width - 8) / 2
                    icon: "󰑐"
                    text: "Actualizar"
                    onClicked: Svc.Vpn.refresh()
                }

                PopButton {
                    width: (parent.width - 8) / 2
                    icon: "󰖟"
                    text: "Isla"
                    onClicked: {
                        Svc.Popover.close()
                        Svc.UI.openIsland("system")
                    }
                }
            }
        }
    }

    // ── Batería ─────────────────────────────────────────────────
    Component {
        id: batteryContent
        Column {
            width: parent.width
            spacing: 10

            Text {
                text: Svc.SystemInfo.hasBattery
                    ? Math.round(Svc.SystemInfo.batteryPercent) + "%"
                    : "—"
                color: Colors.text
                font.family: Colors.fontFamily
                font.pixelSize: 30
                font.bold: true
            }

            Text {
                width: parent.width
                text: !Svc.SystemInfo.hasBattery
                    ? "No hay batería detectada en este equipo."
                    : Svc.SystemInfo.batteryCharging ? "Cargando"
                    : Svc.SystemInfo.batteryFull ? "Carga completa"
                    : "Usando batería"
                color: Colors.textMuted
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeSm
                wrapMode: Text.WordWrap
            }

            PopButton {
                width: parent.width
                icon: "󰋊"
                text: "Abrir detalles"
                visible: Svc.SystemInfo.hasBattery
                onClicked: {
                    Svc.Popover.close()
                    Svc.UI.openIsland("battery")
                }
            }
        }
    }

    function runAction(command) {
        actionProc.command = command
        actionProc.running = true
        Svc.Popover.close()
    }

    Process {
        id: actionProc
        command: ["true"]
    }

    // ── Piezas ──────────────────────────────────────────────────
    component ControlTile: Rectangle {
        id: tile
        property string icon: ""
        property string label: ""
        property string detail: ""
        property bool active: false
        signal clicked()

        height: 62
        radius: Colors.radiusSm
        color: active
            ? Qt.rgba(Colors.accent.r, Colors.accent.g, Colors.accent.b, 0.16)
            : tileMouse.containsMouse ? Colors.overlay : Colors.surface
        border.width: 1
        border.color: active ? Colors.accent
            : Qt.rgba(Colors.border.r, Colors.border.g, Colors.border.b, 0.5)

        Behavior on color { ColorAnimation { duration: Colors.animFast } }

        Row {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 9

            Text {
                text: tile.icon
                color: tile.active ? Colors.accent : Colors.textMuted
                font.family: Colors.iconFont
                font.pixelSize: 18
                anchors.verticalCenter: parent.verticalCenter
            }

            Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 1

                Text {
                    text: tile.label
                    color: Colors.text
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeSm
                    font.weight: Font.Medium
                }

                Text {
                    text: tile.detail
                    color: Colors.textMuted
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                }
            }
        }

        MouseArea {
            id: tileMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: tile.clicked()
        }
    }

    component PopButton: Rectangle {
        id: button
        property string icon: ""
        property string text: ""
        signal clicked()

        width: text.length > 0 ? buttonRow.implicitWidth + 20 : 42
        height: 30
        radius: Colors.radiusSm
        color: buttonMouse.containsMouse ? Colors.overlay : Colors.surface
        opacity: enabled ? 1 : 0.45

        Behavior on color { ColorAnimation { duration: Colors.animFast } }

        Row {
            id: buttonRow
            anchors.centerIn: parent
            spacing: 6

            Text {
                text: button.icon
                color: Colors.text
                font.family: Colors.iconFont
                font.pixelSize: 13
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                visible: button.text.length > 0
                text: button.text
                color: Colors.textMuted
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        MouseArea {
            id: buttonMouse
            anchors.fill: parent
            hoverEnabled: true
            enabled: button.enabled
            cursorShape: Qt.PointingHandCursor
            onClicked: button.clicked()
        }
    }

    component SliderBar: Item {
        id: bar
        property real value: 0
        signal moved(real value)

        height: 22

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: 6
            radius: 3
            color: Colors.surface

            Rectangle {
                width: parent.width * Math.max(0, Math.min(1, bar.value))
                height: parent.height
                radius: 3
                color: Colors.accent
            }
        }

        Rectangle {
            width: 14
            height: 14
            radius: 7
            color: Colors.accent
            anchors.verticalCenter: parent.verticalCenter
            x: Math.max(0, Math.min(parent.width - width,
                parent.width * Math.max(0, Math.min(1, bar.value)) - width / 2))
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function setAt(x) { bar.moved(Math.max(0, Math.min(1, x / width))) }
            onPressed: mouse => setAt(mouse.x)
            onPositionChanged: mouse => { if (pressed) setAt(mouse.x) }
        }
    }
}
