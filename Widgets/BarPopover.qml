import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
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

                Rectangle {
                    width: 56
                    height: 56
                    radius: 10
                    color: Colors.overlay
                    clip: true

                    Image {
                        id: popArt
                        anchors.fill: parent
                        source: Svc.Media.artUrl
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        visible: source.length > 0 && status === Image.Ready
                    }

                    Text {
                        anchors.centerIn: parent
                        visible: !popArt.visible
                        text: "󰝚"
                        color: Colors.textSubtle
                        font.family: Colors.iconFont
                        font.pixelSize: 24
                    }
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
                            : Svc.Notifications.available ? "SwayNC sincronizado" : "SwayNC no disponible"
                        color: Svc.Notifications.dnd ? Colors.yellow : Colors.textMuted
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                    }
                }
            }

            PopButton {
                width: parent.width
                icon: "󰂚"
                text: "Abrir centro de notificaciones"
                onClicked: {
                    Svc.Notifications.openPanel()
                    Svc.Popover.close()
                }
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

    // ── Piezas ──────────────────────────────────────────────────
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
