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
                    width: Settings.mediaVisual === "cover" ? 56 : 0
                    height: 56
                    visible: width > 0
                    radius: 10
                    iconSize: 24
                }

                Rectangle {
                    width: Settings.mediaVisual === "wave" ? 56 : 0
                    height: 56
                    visible: width > 0
                    radius: 10
                    color: Colors.overlay

                    SoundWave {
                        anchors.centerIn: parent
                        width: 40
                        height: 30
                        bars: 5
                        level: Svc.Audio.volume / 100
                        seed: Svc.Media.songSeed
                        active: Svc.Media.playing
                    }
                }

                Column {
                    width: parent.width - (Settings.mediaVisual === "title" ? 0 : 68)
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
                            ? (Svc.Media.artist || Svc.Media.album || Svc.Media.identity)
                            : "Abre algo en tu reproductor"
                        color: Colors.textMuted
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                        elide: Text.ElideRight
                    }

                    Text {
                        width: parent.width
                        visible: Svc.Media.available && Svc.Media.album.length > 0
                        text: Svc.Media.album
                        color: Colors.textSubtle
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                        elide: Text.ElideRight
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
            spacing: 12

            Row {
                width: parent.width
                spacing: 12

                Text {
                    text: Svc.Notifications.dnd ? "󰂛" : "󰂚"
                    color: Svc.Notifications.dnd ? Colors.yellow : Colors.accent
                    font.family: Colors.iconFont
                    font.pixelSize: 28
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
                            : "Dopamine · centro nativo"
                        color: Svc.Notifications.dnd ? Colors.yellow : Colors.textMuted
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                    }
                }
            }

            Column {
                width: parent.width
                spacing: 6
                visible: Svc.Notifications.items.length > 0

                Repeater {
                    model: Svc.Notifications.items.slice(0, 4)

                    delegate: Rectangle {
                        required property var modelData

                        width: parent.width
                        height: 56
                        radius: Colors.radiusSm
                        color: entryMouse.containsMouse ? Colors.surface : Colors.overlay

                        Behavior on color { ColorAnimation { duration: Colors.animFast } }

                        Column {
                            anchors {
                                left: parent.left
                                leftMargin: 10
                                right: parent.right
                                rightMargin: 30
                                verticalCenter: parent.verticalCenter
                            }
                            spacing: 2

                            Text {
                                width: parent.width
                                text: (modelData.appName || "Notificación")
                                    + " · " + (modelData.summary || "")
                                color: Colors.text
                                font.family: Colors.fontUi
                                font.pixelSize: Colors.fontSizeSm
                                font.weight: Font.Medium
                                elide: Text.ElideRight
                            }

                            Text {
                                width: parent.width
                                visible: text.length > 0
                                text: modelData.body || ""
                                color: Colors.textMuted
                                font.family: Colors.fontUi
                                font.pixelSize: Colors.fontSizeXs
                                maximumLineCount: 2
                                elide: Text.ElideRight
                                wrapMode: Text.Wrap
                            }
                        }

                        Text {
                            anchors.right: parent.right
                            anchors.rightMargin: 10
                            anchors.verticalCenter: parent.verticalCenter
                            text: "󰅖"
                            color: dismissMouse.containsMouse ? Colors.red : Colors.textSubtle
                            font.family: Colors.iconFont
                            font.pixelSize: 12

                            MouseArea {
                                id: dismissMouse
                                anchors.fill: parent
                                anchors.margins: -6
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Svc.Notifications.dismiss(modelData.id)
                            }
                        }

                        MouseArea {
                            id: entryMouse
                            anchors.fill: parent
                            z: -1
                            hoverEnabled: true
                            onClicked: Svc.Notifications.dismiss(modelData.id)
                        }
                    }
                }

                Text {
                    width: parent.width
                    visible: Svc.Notifications.items.length > 4
                    text: "+" + (Svc.Notifications.items.length - 4) + " más en la isla"
                    color: Colors.textSubtle
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    horizontalAlignment: Text.AlignHCenter
                }
            }

            Text {
                width: parent.width
                visible: Svc.Notifications.items.length === 0
                text: "No hay notificaciones."
                color: Colors.textMuted
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeSm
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
                icon: "󰂚"
                text: "Ver todas en la isla"
                onClicked: {
                    Svc.Notifications.openPanel()
                    Svc.Popover.close()
                }
            }
        }
    }

    // ── Portapapeles ────────────────────────────────────────────
    Component {
        id: clipboardContent
        Column {
            width: parent.width
            spacing: 8

            Text {
                text: Svc.Clipboard.count === 0
                    ? "Nada copiado todavía"
                    : Svc.Clipboard.count + (Svc.Clipboard.count === 1
                        ? " elemento" : " elementos")
                color: Colors.textMuted
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
            }

            Column {
                width: parent.width
                spacing: 6

                Repeater {
                    model: Svc.Clipboard.items.slice(0, 6)

                    delegate: Rectangle {
                        required property var modelData

                        width: parent.width
                        height: 46
                        radius: Colors.radiusSm
                        color: entryMouse.containsMouse ? Colors.overlay : Colors.surface
                        border.width: 1
                        border.color: Qt.rgba(Colors.border.r, Colors.border.g, Colors.border.b, 0.45)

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
                                text: root.copiedId === modelData.id ? "󰄬" : "󰅍"
                                color: root.copiedId === modelData.id ? Colors.green : Colors.textMuted
                                font.family: Colors.iconFont
                                font.pixelSize: 14
                            }

                            Column {
                                width: parent.width - 100
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 2

                                Text {
                                    width: parent.width
                                    text: root.copiedId === modelData.id
                                        ? "Copiado" : modelData.preview
                                    color: root.copiedId === modelData.id ? Colors.green : Colors.text
                                    elide: Text.ElideRight
                                    font.family: Colors.fontUi
                                    font.pixelSize: Colors.fontSizeXs
                                }

                                Text {
                                    width: parent.width
                                    text: Svc.Clipboard.ago(modelData.time)
                                    color: Colors.textSubtle
                                    font.family: Colors.fontUi
                                    font.pixelSize: 9
                                }
                            }

                            Text {
                                z: 1
                                anchors.verticalCenter: parent.verticalCenter
                                text: "󰅖"
                                color: deleteMouse.containsMouse ? Colors.red : Colors.textSubtle
                                font.family: Colors.iconFont
                                font.pixelSize: 12

                                MouseArea {
                                    id: deleteMouse
                                    anchors.fill: parent
                                    anchors.margins: -6
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Svc.Clipboard.removeItem(modelData.id)
                                }
                            }
                        }

                        MouseArea {
                            id: entryMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                Svc.Clipboard.copy(modelData.id)
                                root.copiedId = modelData.id
                                copiedReset.restart()
                            }
                        }
                    }
                }
            }

            Item {
                width: parent.width
                height: 14
                visible: Svc.Clipboard.count === 0

                Text {
                    anchors.centerIn: parent
                    text: "Lo que copies aparecerá aquí."
                    color: Colors.textSubtle
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                }
            }

            Row {
                width: parent.width
                height: 26
                visible: Svc.Clipboard.count > 0

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Svc.Clipboard.count + " en el historial"
                    color: Colors.textSubtle
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                }

                Item { width: parent.width - 190; height: 1 }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Vaciar historial"
                    color: clearMouse.containsMouse ? Colors.red : Colors.textMuted
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs

                    MouseArea {
                        id: clearMouse
                        anchors.fill: parent
                        anchors.margins: -4
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Svc.Clipboard.clear()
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
                rowSpacing: 8
                columnSpacing: 8

                ControlTile {
                    width: (parent.width - parent.columnSpacing) / 2
                    icon: Svc.SystemControls.wifiEnabled ? "󰖩" : "󰖪"
                    label: "Wi-Fi"
                    detail: Svc.SystemControls.wifiEnabled ? "Activado" : "Apagado"
                    active: Svc.SystemControls.wifiEnabled
                    onClicked: Svc.SystemControls.toggleWifi()
                }

                ControlTile {
                    width: (parent.width - parent.columnSpacing) / 2
                    icon: Svc.SystemControls.bluetoothEnabled ? "󰂯" : "󰂲"
                    label: "Bluetooth"
                    detail: Svc.SystemControls.bluetoothEnabled ? "Activado" : "Apagado"
                    active: Svc.SystemControls.bluetoothEnabled
                    onClicked: Svc.SystemControls.toggleBluetooth()
                }

                ControlTile {
                    width: (parent.width - parent.columnSpacing) / 2
                    icon: Svc.Notifications.dnd ? "󰂛" : "󰂚"
                    label: "No molestar"
                    detail: Svc.Notifications.dnd ? "Silenciado" : "Normal"
                    active: Svc.Notifications.dnd
                    onClicked: Svc.Notifications.toggleDnd()
                }

                ControlTile {
                    width: (parent.width - parent.columnSpacing) / 2
                    icon: "󰓅"
                    label: "Energía"
                    detail: Svc.SystemControls.powerProfile === "performance" ? "Rendimiento"
                        : Svc.SystemControls.powerProfile === "power-saver" ? "Ahorro"
                        : "Equilibrado"
                    active: Svc.SystemControls.powerProfile === "performance"
                    onClicked: Svc.SystemControls.cyclePowerProfile()
                }
            }

            Row {
                width: parent.width
                spacing: 10

                Text {
                    text: Svc.Audio.icon
                    color: Svc.Audio.muted ? Colors.textMuted : Colors.accent
                    font.family: Colors.iconFont
                    font.pixelSize: 18
                    anchors.verticalCenter: parent.verticalCenter
                }

                SliderBar {
                    width: parent.width - 60
                    value: Svc.Audio.volume / 100
                    onMoved: value => Svc.Audio.setVolume(Math.round(value * 100))
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    text: Svc.Audio.volume + "%"
                    color: Colors.text
                    font.family: Colors.fontFamily
                    font.pixelSize: Colors.fontSizeXs
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            Grid {
                width: parent.width
                columns: 2
                rowSpacing: 8
                columnSpacing: 8

                PopButton {
                    width: (parent.width - parent.columnSpacing) / 2
                    icon: "󰌾"
                    text: "Bloquear"
                    onClicked: root.runAction(["hyprlock"])
                }

                PopButton {
                    width: (parent.width - parent.columnSpacing) / 2
                    icon: "󰒲"
                    text: "Suspender"
                    onClicked: root.runAction(["systemctl", "suspend"])
                }

                PopButton {
                    width: (parent.width - parent.columnSpacing) / 2
                    icon: "󰒓"
                    text: "Ajustes"
                    onClicked: {
                        Svc.Popover.close()
                        Svc.UI.showSettings()
                    }
                }

                PopButton {
                    width: (parent.width - parent.columnSpacing) / 2
                    icon: "󰀻"
                    text: "Launcher"
                    onClicked: {
                        Svc.Popover.close()
                        Svc.UI.showLauncher()
                    }
                }
            }

            Column {
                width: parent.width
                spacing: 6
                visible: SystemTray.items.values.length > 0

                Text {
                    text: "BANDEJA DEL SISTEMA"
                    color: Colors.textMuted
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    font.weight: Font.DemiBold
                    font.letterSpacing: 1.1
                }

                Row {
                    spacing: 6

                    Repeater {
                        model: SystemTray.items

                        delegate: Rectangle {
                            required property var modelData
                            width: 30
                            height: 30
                            radius: 8
                            color: trayMouse.containsMouse ? Colors.overlay : Colors.surface

                            Image {
                                anchors.centerIn: parent
                                width: 18
                                height: 18
                                source: Quickshell.iconPath(modelData.icon, "application-x-executable")
                                fillMode: Image.PreserveAspectFit
                            }

                            MouseArea {
                                id: trayMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                cursorShape: Qt.PointingHandCursor
                                onClicked: mouse => {
                                    if (mouse.button === Qt.RightButton && modelData.hasMenu) {
                                        const point = mapToItem(null, width, height)
                                        modelData.display(root, point.x, point.y)
                                    } else if (mouse.button === Qt.LeftButton) {
                                        modelData.activate()
                                    }
                                }
                            }
                        }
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
