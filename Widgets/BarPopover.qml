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
            id: controlRoot

            property bool wifiExpanded: false
            property bool bluetoothExpanded: false
            property string pendingWifi: ""
            property string wifiPassword: ""
            property var pendingAction: null

            width: parent.width
            spacing: 11

            Component.onCompleted: {
                Svc.SystemControls.refresh()
                Svc.SystemControls.refreshDetails()
                Svc.Brightness.refresh()
            }

            Grid {
                width: parent.width
                columns: 3
                spacing: 8

                ControlTile {
                    width: (parent.width - parent.spacing * 2) / 3
                    icon: Svc.SystemControls.wifiEnabled ? "󰖩" : "󰖪"
                    label: "Wi-Fi"
                    detail: Svc.SystemControls.wifiEnabled
                        ? (Svc.SystemControls.currentWifi !== ""
                            ? Svc.SystemControls.currentWifi : "Activado")
                        : "Desactivado"
                    active: Svc.SystemControls.wifiEnabled
                    onClicked: {
                        const turningOn = !Svc.SystemControls.wifiEnabled
                        Svc.SystemControls.toggleWifi()
                        controlRoot.wifiExpanded = turningOn
                    }
                }

                ControlTile {
                    width: (parent.width - parent.spacing * 2) / 3
                    icon: Svc.SystemControls.bluetoothEnabled ? "󰂯" : "󰂲"
                    label: "Bluetooth"
                    detail: Svc.SystemControls.bluetoothEnabled ? "Activado" : "Desactivado"
                    active: Svc.SystemControls.bluetoothEnabled
                    onClicked: {
                        const turningOn = !Svc.SystemControls.bluetoothEnabled
                        Svc.SystemControls.toggleBluetooth()
                        controlRoot.bluetoothExpanded = turningOn
                    }
                }

                ControlTile {
                    width: (parent.width - parent.spacing * 2) / 3
                    icon: Svc.Notifications.dnd ? "󰂛" : "󰂚"
                    label: "No molestar"
                    detail: Svc.Notifications.dnd ? "Activo" : "Inactivo"
                    active: Svc.Notifications.dnd
                    onClicked: {
                        Svc.Notifications.toggleDnd()
                        Svc.Toast.info(Svc.Notifications.dnd
                            ? "No molestar activado" : "No molestar desactivado")
                    }
                }

                ControlTile {
                    width: (parent.width - parent.spacing * 2) / 3
                    icon: "󰖂"
                    label: "VPN"
                    detail: Svc.Vpn.connected
                        ? (Svc.Vpn.vpnName || "Conectada") : "Sin conexión"
                    active: Svc.Vpn.connected
                    onClicked: Svc.Popover.show("vpn", Svc.Popover.screen,
                        Svc.Popover.anchorX, Svc.Popover.barExtent, Svc.Popover.atTop)
                }

                ControlTile {
                    width: (parent.width - parent.spacing * 2) / 3
                    icon: Svc.SystemControls.powerProfile === "performance" ? "󰾅"
                        : Svc.SystemControls.powerProfile === "power-saver" ? "󰾇" : "󰾆"
                    label: "Energía"
                    detail: Svc.SystemControls.profileLabel(
                        Svc.SystemControls.powerProfile)
                    active: Svc.SystemControls.powerProfile === "performance"
                    onClicked: Svc.SystemControls.cyclePowerProfile()
                }

                ControlTile {
                    width: (parent.width - parent.spacing * 2) / 3
                    icon: "󰒓"
                    label: "Ajustes"
                    detail: "Apariencia y barra"
                    onClicked: {
                        Svc.Popover.close()
                        Svc.UI.showSettings()
                    }
                }
            }

            // Volumen
            Rectangle {
                width: parent.width
                height: 38
                radius: Colors.radiusSm
                color: Colors.surface
                border.width: 1
                border.color: Qt.rgba(Colors.border.r, Colors.border.g, Colors.border.b, 0.45)

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 8

                    Text {
                        width: 18
                        anchors.verticalCenter: parent.verticalCenter
                        text: Svc.Audio.icon
                        color: Svc.Audio.muted ? Colors.textMuted : Colors.text
                        font.family: Colors.iconFont
                        font.pixelSize: 16
                        horizontalAlignment: Text.AlignHCenter
                        opacity: Svc.Audio.ready ? 1 : 0.45

                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -4
                            enabled: Svc.Audio.ready
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Svc.Audio.toggleMute()
                        }
                    }

                    Text {
                        width: 58
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Volumen"
                        color: Colors.textMuted
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                        elide: Text.ElideRight
                    }

                    SliderBar {
                        width: Math.max(60, parent.width - 134)
                        anchors.verticalCenter: parent.verticalCenter
                        value: Svc.Audio.volume / 100
                        enabled: Svc.Audio.ready
                        opacity: Svc.Audio.ready ? 1 : 0.45
                        onMoved: value => Svc.Audio.setVolume(Math.round(value * 100))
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
                }
            }

            // Brillo
            Rectangle {
                width: parent.width
                height: 38
                radius: Colors.radiusSm
                color: Colors.surface
                border.width: 1
                border.color: Qt.rgba(Colors.border.r, Colors.border.g, Colors.border.b, 0.45)
                opacity: Svc.Brightness.supported ? 1 : 0.55

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 8

                    Text {
                        width: 18
                        anchors.verticalCenter: parent.verticalCenter
                        text: !Svc.Brightness.supported ? "󰃞"
                            : Svc.Brightness.percent >= 67 ? "󰃠"
                            : Svc.Brightness.percent >= 34 ? "󰃟" : "󰃞"
                        color: Colors.text
                        font.family: Colors.iconFont
                        font.pixelSize: 16
                        horizontalAlignment: Text.AlignHCenter
                    }

                    Text {
                        width: 58
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Brillo"
                        color: Colors.textMuted
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                        elide: Text.ElideRight
                    }

                    SliderBar {
                        width: Math.max(60, parent.width - 134)
                        anchors.verticalCenter: parent.verticalCenter
                        value: Svc.Brightness.supported ? Svc.Brightness.percent / 100 : 0
                        enabled: Svc.Brightness.supported
                        onMoved: value => Svc.Brightness.setPercent(Math.round(value * 100))
                    }

                    Text {
                        width: 34
                        anchors.verticalCenter: parent.verticalCenter
                        text: Svc.Brightness.supported
                            ? Math.round(Svc.Brightness.percent) + "%" : "N/D"
                        color: Colors.text
                        font.family: Colors.fontFamily
                        font.pixelSize: Colors.fontSizeXs
                        horizontalAlignment: Text.AlignRight
                    }
                }
            }

            // Redes Wi-Fi
            Column {
                width: parent.width
                spacing: 6

                Item {
                    width: parent.width
                    height: 26

                    Row {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 6

                        Text {
                            text: Svc.SystemControls.wifiEnabled ? "󰖩" : "󰖪"
                            color: Svc.SystemControls.wifiEnabled
                                ? Colors.accent : Colors.textMuted
                            font.family: Colors.iconFont
                            font.pixelSize: 13
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            text: "Redes Wi-Fi"
                            color: Colors.textMuted
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeXs
                            font.weight: Font.Medium
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            visible: Svc.SystemControls.wifiEnabled
                                && Svc.SystemControls.wifiNetworks.length > 0
                            text: String(Svc.SystemControls.wifiNetworks.length)
                            color: Colors.textSubtle
                            font.family: Colors.fontFamily
                            font.pixelSize: Colors.fontSizeXs
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            text: controlRoot.wifiExpanded ? "󰅀" : "󰅂"
                            color: Colors.textSubtle
                            font.family: Colors.iconFont
                            font.pixelSize: 11
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    MouseArea {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.rightMargin: 30
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        cursorShape: Qt.PointingHandCursor
                        onClicked: controlRoot.wifiExpanded = !controlRoot.wifiExpanded
                    }

                    Text {
                        anchors.right: parent.right
                        anchors.rightMargin: 2
                        anchors.verticalCenter: parent.verticalCenter
                        text: "󰑐"
                        color: wifiRefreshMouse.containsMouse ? Colors.accent : Colors.textSubtle
                        font.family: Colors.iconFont
                        font.pixelSize: 12

                        MouseArea {
                            id: wifiRefreshMouse
                            anchors.fill: parent
                            anchors.margins: -6
                            enabled: Svc.SystemControls.wifiEnabled
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                controlRoot.wifiExpanded = true
                                Svc.SystemControls.refreshWifiList()
                            }
                        }
                    }
                }

                Text {
                    width: parent.width
                    visible: !Svc.SystemControls.wifiEnabled
                    text: "Activa Wi-Fi para ver las redes disponibles."
                    color: Colors.textSubtle
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    wrapMode: Text.Wrap
                }

                Text {
                    width: parent.width
                    visible: controlRoot.wifiExpanded
                        && Svc.SystemControls.wifiEnabled
                        && Svc.SystemControls.wifiNetworks.length === 0
                    text: Svc.SystemControls.wifiScanning
                        ? "Buscando redes…"
                        : Svc.SystemControls.wifiError !== ""
                            ? Svc.SystemControls.wifiError
                            : "No hay redes Wi-Fi disponibles."
                    color: Svc.SystemControls.wifiError !== ""
                        && !Svc.SystemControls.wifiScanning
                        ? Colors.red : Colors.textSubtle
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    wrapMode: Text.Wrap
                }

                ListView {
                    id: wifiListView
                    width: parent.width
                    height: Math.min(176, Svc.SystemControls.wifiNetworks.length * 44
                    + (controlRoot.pendingWifi !== "" ? 40 : 0))
                    visible: controlRoot.wifiExpanded
                        && Svc.SystemControls.wifiNetworks.length > 0
                    clip: true
                    spacing: 4
                    boundsBehavior: Flickable.StopAtBounds
                    model: controlRoot.wifiExpanded ? Svc.SystemControls.wifiNetworks : []

                    delegate: Column {
                        id: wifiRow
                        required property var modelData

                        readonly property bool isActive: modelData.active === true
                        readonly property bool passwordOpen: controlRoot.pendingWifi === modelData.ssid
                        readonly property bool isConnecting: Svc.SystemControls.connectingWifi === modelData.ssid

                        width: wifiListView.width
                        spacing: 4

                        Rectangle {
                            width: parent.width
                            height: 40
                            radius: Colors.radiusSm
                            color: wifiRow.isActive
                                ? Qt.rgba(Colors.accent.r, Colors.accent.g, Colors.accent.b, 0.14)
                                : wifiRowMouse.hovered ? Colors.overlay : Colors.surface
                            border.width: 1
                            border.color: wifiRow.isActive ? Colors.accent
                                : Qt.rgba(Colors.border.r, Colors.border.g, Colors.border.b, 0.4)

                            Row {
                                anchors.fill: parent
                                anchors.leftMargin: 9
                                anchors.rightMargin: 9
                                spacing: 8

                                Text {
                                    text: "󰖩"
                                    color: wifiRow.isActive ? Colors.accent : Colors.textMuted
                                    font.family: Colors.iconFont
                                    font.pixelSize: 15
                                    anchors.verticalCenter: parent.verticalCenter
                                }

                                Column {
                                    width: parent.width - 18 - 8 - 92
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 1

                                    Text {
                                        width: parent.width
                                        text: wifiRow.modelData.ssid
                                        color: Colors.text
                                        font.family: Colors.fontUi
                                        font.pixelSize: Colors.fontSizeSm
                                        font.weight: wifiRow.isActive ? Font.Medium : Font.Normal
                                        elide: Text.ElideRight
                                    }

                                    Text {
                                        width: parent.width
                                        text: (wifiRow.modelData.secured ? "󰌾 Protegida" : "Abierta")
                                            + " · " + wifiRow.modelData.signal + "%"
                                        color: Colors.textSubtle
                                        font.family: Colors.fontUi
                                        font.pixelSize: Colors.fontSizeXs
                                        elide: Text.ElideRight
                                    }
                                }

                                Item { width: 1; height: 1 }

                                Rectangle {
                                    width: 86
                                    height: 24
                                    radius: Colors.radiusSm
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: wifiRow.isActive
                                        ? Qt.rgba(Colors.accent.r, Colors.accent.g, Colors.accent.b, 0.12)
                                        : wifiActionMouse.containsMouse ? Colors.surface : Colors.overlay
                                    border.width: 1
                                    border.color: wifiRow.isActive ? Colors.accent
                                        : Qt.rgba(Colors.border.r, Colors.border.g, Colors.border.b, 0.5)
                                    opacity: 1

                                    Text {
                                        anchors.centerIn: parent
                                        text: wifiRow.isActive ? "Conectada"
                                            : wifiRow.isConnecting ? "Conectando…"
                                            : "Conectar"
                                        color: wifiRow.isActive ? Colors.accent : Colors.text
                                        font.family: Colors.fontUi
                                        font.pixelSize: Colors.fontSizeXs
                                    }

                                    MouseArea {
                                        id: wifiActionMouse
                                        anchors.fill: parent
                                        enabled: !wifiRow.isActive && !wifiRow.isConnecting
                                            && Svc.SystemControls.connectingWifi === ""
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            if (wifiRow.modelData.secured) {
                                                controlRoot.pendingWifi = wifiRow.modelData.ssid
                                                controlRoot.wifiPassword = ""
                                            } else {
                                                controlRoot.pendingWifi = ""
                                                Svc.SystemControls.connectWifi(
                                                    wifiRow.modelData.ssid, "")
                                            }
                                        }
                                    }
                                }
                            }

                            HoverHandler { id: wifiRowMouse }
                        }

                        Rectangle {
                            width: parent.width
                            height: 36
                            visible: wifiRow.passwordOpen
                            radius: Colors.radiusSm
                            color: Colors.overlay
                            border.width: 1
                            border.color: Qt.rgba(Colors.border.r, Colors.border.g, Colors.border.b, 0.5)

                            Row {
                                anchors.fill: parent
                                anchors.leftMargin: 8
                                anchors.rightMargin: 5
                                spacing: 6

                                Item {
                                    width: parent.width - 116
                                    height: parent.height

                                    TextInput {
                                        id: wifiPasswordInput
                                        anchors.fill: parent
                                        text: controlRoot.wifiPassword
                                        color: Colors.text
                                        selectionColor: Colors.accent
                                        selectedTextColor: Colors.bg
                                        font.family: Colors.fontUi
                                        font.pixelSize: Colors.fontSizeXs
                                        echoMode: TextInput.Password
                                        selectByMouse: true
                                        clip: true
                                        onTextChanged: controlRoot.wifiPassword = text
                                        Keys.onReturnPressed: {
                                            if (text.length > 0) {
                                                Svc.SystemControls.connectWifi(
                                                    wifiRow.modelData.ssid, text)
                                                controlRoot.pendingWifi = ""
                                                controlRoot.wifiPassword = ""
                                            }
                                        }
                                    }

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        visible: wifiPasswordInput.text.length === 0
                                        text: "Contraseña de " + wifiRow.modelData.ssid
                                        color: Colors.textSubtle
                                        font.family: Colors.fontUi
                                        font.pixelSize: Colors.fontSizeXs
                                        elide: Text.ElideRight
                                        width: parent.width
                                    }
                                }

                                Rectangle {
                                    width: 54
                                    height: 24
                                    radius: Colors.radiusSm
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: wifiPasswordInput.text.length > 0
                                        ? Qt.rgba(Colors.accent.r, Colors.accent.g, Colors.accent.b, 0.18)
                                        : Colors.surface
                                    border.width: 1
                                    border.color: Colors.accent
                                    opacity: wifiPasswordInput.text.length > 0 ? 1 : 0.4

                                    Text {
                                        anchors.centerIn: parent
                                        text: "Unir"
                                        color: Colors.accent
                                        font.family: Colors.fontUi
                                        font.pixelSize: Colors.fontSizeXs
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        enabled: wifiPasswordInput.text.length > 0
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            Svc.SystemControls.connectWifi(
                                                wifiRow.modelData.ssid,
                                                wifiPasswordInput.text)
                                            controlRoot.pendingWifi = ""
                                            controlRoot.wifiPassword = ""
                                        }
                                    }
                                }

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: "󰅖"
                                    color: cancelWifiMouse.containsMouse
                                        ? Colors.text : Colors.textSubtle
                                    font.family: Colors.iconFont
                                    font.pixelSize: 12

                                    MouseArea {
                                        id: cancelWifiMouse
                                        anchors.fill: parent
                                        anchors.margins: -5
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            controlRoot.pendingWifi = ""
                                            controlRoot.wifiPassword = ""
                                        }
                                    }
                                }
                            }
                        }

                        Component.onCompleted: {
                            if (passwordOpen)
                                wifiPasswordInput.forceActiveFocus()
                        }
                        onPasswordOpenChanged: {
                            if (passwordOpen)
                                wifiPasswordInput.forceActiveFocus()
                        }
                    }
                }
            }

            // Dispositivos Bluetooth
            Column {
                width: parent.width
                spacing: 6

                Item {
                    width: parent.width
                    height: 26

                    Row {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 6

                        Text {
                            text: Svc.SystemControls.bluetoothEnabled ? "󰂯" : "󰂲"
                            color: Svc.SystemControls.bluetoothEnabled
                                ? Colors.accent : Colors.textMuted
                            font.family: Colors.iconFont
                            font.pixelSize: 13
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            text: "Dispositivos Bluetooth"
                            color: Colors.textMuted
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeXs
                            font.weight: Font.Medium
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            visible: Svc.SystemControls.bluetoothEnabled
                                && Svc.SystemControls.bluetoothDevices.length > 0
                            text: String(Svc.SystemControls.bluetoothDevices.length)
                            color: Colors.textSubtle
                            font.family: Colors.fontFamily
                            font.pixelSize: Colors.fontSizeXs
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            text: controlRoot.bluetoothExpanded ? "󰅀" : "󰅂"
                            color: Colors.textSubtle
                            font.family: Colors.iconFont
                            font.pixelSize: 11
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    MouseArea {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.rightMargin: 30
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        cursorShape: Qt.PointingHandCursor
                        onClicked: controlRoot.bluetoothExpanded
                            = !controlRoot.bluetoothExpanded
                    }

                    Text {
                        anchors.right: parent.right
                        anchors.rightMargin: 2
                        anchors.verticalCenter: parent.verticalCenter
                        text: "󰑐"
                        color: bluetoothRefreshMouse.containsMouse
                            ? Colors.accent : Colors.textSubtle
                        font.family: Colors.iconFont
                        font.pixelSize: 12

                        MouseArea {
                            id: bluetoothRefreshMouse
                            anchors.fill: parent
                            anchors.margins: -6
                            enabled: Svc.SystemControls.bluetoothEnabled
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                controlRoot.bluetoothExpanded = true
                                Svc.SystemControls.refreshBluetoothList()
                            }
                        }
                    }
                }

                Text {
                    width: parent.width
                    visible: !Svc.SystemControls.bluetoothEnabled
                    text: "Activa Bluetooth para ver los dispositivos."
                    color: Colors.textSubtle
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    wrapMode: Text.Wrap
                }

                Text {
                    width: parent.width
                    visible: controlRoot.bluetoothExpanded
                        && Svc.SystemControls.bluetoothEnabled
                        && Svc.SystemControls.bluetoothDevices.length === 0
                    text: Svc.SystemControls.bluetoothError !== ""
                        ? Svc.SystemControls.bluetoothError
                        : Svc.SystemControls.bluetoothScanning
                            ? "Buscando dispositivos…"
                            : "No hay dispositivos Bluetooth."
                    color: Svc.SystemControls.bluetoothError !== ""
                        ? Colors.red : Colors.textSubtle
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    wrapMode: Text.Wrap
                }

                ListView {
                    id: bluetoothListView
                    width: parent.width
                    height: Math.min(148, Svc.SystemControls.bluetoothDevices.length * 40)
                    visible: controlRoot.bluetoothExpanded
                        && Svc.SystemControls.bluetoothDevices.length > 0
                    clip: true
                    spacing: 4
                    boundsBehavior: Flickable.StopAtBounds
                    model: controlRoot.bluetoothExpanded
                        ? Svc.SystemControls.bluetoothDevices : []

                    delegate: Rectangle {
                        id: bluetoothRow
                        required property var modelData

                        readonly property bool isConnecting:
                            Svc.SystemControls.connectingBluetooth === modelData.mac

                        width: bluetoothListView.width
                        height: 36
                        radius: Colors.radiusSm
                        color: modelData.connected
                            ? Qt.rgba(Colors.accent.r, Colors.accent.g, Colors.accent.b, 0.14)
                            : bluetoothRowMouse.hovered ? Colors.overlay : Colors.surface
                        border.width: 1
                        border.color: modelData.connected ? Colors.accent
                            : Qt.rgba(Colors.border.r, Colors.border.g, Colors.border.b, 0.4)

                        HoverHandler { id: bluetoothRowMouse }

                        Row {
                            anchors.fill: parent
                            anchors.leftMargin: 9
                            anchors.rightMargin: 7
                            spacing: 8

                            Text {
                                text: "󰂯"
                                color: modelData.connected ? Colors.accent : Colors.textMuted
                                font.family: Colors.iconFont
                                font.pixelSize: 15
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Column {
                                width: parent.width - 18 - 8 - 86
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 0

                                Text {
                                    width: parent.width
                                    text: modelData.name
                                    color: Colors.text
                                    font.family: Colors.fontUi
                                    font.pixelSize: Colors.fontSizeXs
                                    elide: Text.ElideRight
                                }

                                Text {
                                    width: parent.width
                                    text: modelData.mac
                                    color: Colors.textSubtle
                                    font.family: Colors.fontFamily
                                    font.pixelSize: Math.max(8, Colors.fontSizeXs - 2)
                                    elide: Text.ElideRight
                                }
                            }

                            Rectangle {
                                width: 80
                                height: 24
                                radius: Colors.radiusSm
                                anchors.verticalCenter: parent.verticalCenter
                                color: modelData.connected
                                    ? Qt.rgba(Colors.accent.r, Colors.accent.g, Colors.accent.b, 0.16)
                                    : Colors.overlay
                                border.width: 1
                                border.color: modelData.connected ? Colors.accent : Colors.border

                                Text {
                                    anchors.centerIn: parent
                                    text: bluetoothRow.isConnecting ? "…"
                                        : modelData.connected ? "Desconectar" : "Conectar"
                                    color: modelData.connected ? Colors.accent : Colors.text
                                    font.family: Colors.fontUi
                                    font.pixelSize: Colors.fontSizeXs
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    enabled: Svc.SystemControls.connectingBluetooth === ""
                                        && !bluetoothRow.isConnecting
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Svc.SystemControls.toggleBluetoothDevice(
                                        bluetoothRow.modelData)
                                }
                            }
                        }
                    }
                }
            }

            // Confirmación de acciones de sesión
            Rectangle {
                width: parent.width
                height: 72
                visible: controlRoot.pendingAction !== null
                radius: Colors.radiusSm
                color: Qt.rgba((controlRoot.pendingAction && controlRoot.pendingAction.danger
                        ? Colors.red : Colors.yellow).r,
                    (controlRoot.pendingAction && controlRoot.pendingAction.danger
                        ? Colors.red : Colors.yellow).g,
                    (controlRoot.pendingAction && controlRoot.pendingAction.danger
                        ? Colors.red : Colors.yellow).b, 0.10)
                border.width: 1
                border.color: Qt.rgba((controlRoot.pendingAction && controlRoot.pendingAction.danger
                        ? Colors.red : Colors.yellow).r,
                    (controlRoot.pendingAction && controlRoot.pendingAction.danger
                        ? Colors.red : Colors.yellow).g,
                    (controlRoot.pendingAction && controlRoot.pendingAction.danger
                        ? Colors.red : Colors.yellow).b, 0.45)

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: 11
                    anchors.rightMargin: 9
                    spacing: 9

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: controlRoot.pendingAction
                            ? controlRoot.pendingAction.icon : ""
                        color: controlRoot.pendingAction && controlRoot.pendingAction.danger
                            ? Colors.red : Colors.yellow
                        font.family: Colors.iconFont
                        font.pixelSize: 18
                    }

                    Column {
                        width: parent.width - 18 - 9 - 122 - 9
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2

                        Text {
                            width: parent.width
                            text: controlRoot.pendingAction
                                ? controlRoot.pendingAction.title : ""
                            color: Colors.text
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeSm
                            font.weight: Font.Medium
                            elide: Text.ElideRight
                        }

                        Text {
                            width: parent.width
                            text: controlRoot.pendingAction
                                ? controlRoot.pendingAction.message : ""
                            color: Colors.textMuted
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeXs
                            wrapMode: Text.Wrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                        }
                    }

                    PopButton {
                        width: 56
                        anchors.verticalCenter: parent.verticalCenter
                        text: "No"
                        onClicked: controlRoot.pendingAction = null
                    }

                    PopButton {
                        width: 66
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Sí"
                        onClicked: {
                            const action = controlRoot.pendingAction
                            controlRoot.pendingAction = null
                            if (action)
                                root.runAction(action.command)
                        }
                    }
                }
            }

            // Acciones de sesión
            Grid {
                width: parent.width
                columns: 2
                spacing: 8

                PopButton {
                    width: (parent.width - parent.spacing) / 2
                    icon: "󰌾"
                    text: "Bloquear"
                    onClicked: root.runAction(["hyprlock"])
                }

                PopButton {
                    width: (parent.width - parent.spacing) / 2
                    icon: "󰒲"
                    text: "Suspender"
                    onClicked: controlRoot.pendingAction = {
                        icon: "󰒲",
                        title: "¿Suspender el equipo?",
                        message: "La sesión quedará en pausa hasta que vuelvas a usar el equipo.",
                        command: ["systemctl", "suspend"],
                        danger: false
                    }
                }

                PopButton {
                    width: (parent.width - parent.spacing) / 2
                    icon: "󰜉"
                    text: "Reiniciar"
                    onClicked: controlRoot.pendingAction = {
                        icon: "󰜉",
                        title: "¿Reiniciar el equipo?",
                        message: "Se cerrarán las aplicaciones abiertas.",
                        command: ["systemctl", "reboot"],
                        danger: true
                    }
                }

                PopButton {
                    width: (parent.width - parent.spacing) / 2
                    icon: "󰐥"
                    text: "Apagar"
                    onClicked: controlRoot.pendingAction = {
                        icon: "󰐥",
                        title: "¿Apagar el equipo?",
                        message: "Se cerrarán las aplicaciones abiertas.",
                        command: ["systemctl", "poweroff"],
                        danger: true
                    }
                }
            }

            Row {
                width: parent.width
                spacing: 8

                PopButton {
                    width: (parent.width - 8) / 2
                    icon: "󰀻"
                    text: "Launcher"
                    onClicked: {
                        Svc.Popover.close()
                        Svc.UI.showLauncher()
                    }
                }

                PopButton {
                    width: (parent.width - 8) / 2
                    icon: "󰑐"
                    text: "Actualizar"
                    onClicked: {
                        Svc.SystemControls.refresh()
                        Svc.SystemControls.refreshDetails()
                        Svc.Brightness.refresh()
                        Svc.Toast.info("Centro de control actualizado")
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
        actionProc.command = Array.isArray(command) ? command : [String(command)]
        actionProc.running = true
        Svc.Popover.close()
    }

    Process {
        id: actionProc
        command: ["true"]
        onExited: exitCode => {
            if (exitCode !== 0)
                Svc.Toast.error("No se pudo completar la acción del sistema.")
        }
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
                width: 18
                text: tile.icon
                color: tile.active ? Colors.accent : Colors.textMuted
                font.family: Colors.iconFont
                font.pixelSize: 18
                horizontalAlignment: Text.AlignHCenter
                anchors.verticalCenter: parent.verticalCenter
            }

            Column {
                width: parent.width - 18 - 9
                anchors.verticalCenter: parent.verticalCenter
                spacing: 1

                Text {
                    width: parent.width
                    text: tile.label
                    color: Colors.text
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeSm
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                }

                Text {
                    width: parent.width
                    text: tile.detail
                    color: Colors.textMuted
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    elide: Text.ElideRight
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
            enabled: bar.enabled
            cursorShape: bar.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            function setAt(x) { bar.moved(Math.max(0, Math.min(1, x / width))) }
            onPressed: mouse => { if (enabled) setAt(mouse.x) }
            onPositionChanged: mouse => { if (pressed) setAt(mouse.x) }
        }
    }
}
