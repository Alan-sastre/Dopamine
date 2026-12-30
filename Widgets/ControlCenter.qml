import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import "../Config"
import "../Services" as Svc
import "controls"

// Contenido del centro de control: interruptores, volumen y brillo,
// reproductor, bandeja y acciones de sesión.
Column {
    id: root

    // Detalle desplegado bajo los interruptores: "", "wifi", "bluetooth" o "night".
    property string expanded: ""
    property string pendingWifi: ""
    property string wifiPassword: ""
    property var pendingAction: null

    signal commandRequested(var command)

    width: parent ? parent.width : 0
    spacing: 10

    Component.onCompleted: root.reload()

    function reload() {
        Svc.SystemControls.refresh()
        Svc.SystemControls.refreshDetails()
        Svc.Brightness.refresh()
        Svc.NightLight.refresh()
    }

    function toggleExpanded(name) {
        root.expanded = root.expanded === name ? "" : name
    }

    function closePassword() {
        root.pendingWifi = ""
        root.wifiPassword = ""
    }

    function joinWifi() {
        if (root.wifiPassword.length === 0)
            return
        Svc.SystemControls.connectWifi(root.pendingWifi, root.wifiPassword)
        root.closePassword()
    }

    // ── Interruptores ───────────────────────────────────────────
    Grid {
        id: tiles
        readonly property real cell: (width - spacing) / 2

        width: parent.width
        columns: 2
        spacing: 8

        ToggleTile {
            width: tiles.cell
            icon: active ? "󰖩" : "󰖪"
            label: "Wi-Fi"
            detail: active ? (Svc.SystemControls.currentWifi || "Activado") : "Desactivado"
            active: Svc.SystemControls.wifiEnabled
            expandable: true
            expanded: root.expanded === "wifi"
            onClicked: {
                const turningOn = !Svc.SystemControls.wifiEnabled
                Svc.SystemControls.toggleWifi()
                root.expanded = turningOn ? "wifi"
                    : root.expanded === "wifi" ? "" : root.expanded
            }
            onExpandClicked: root.toggleExpanded("wifi")
        }

        ToggleTile {
            width: tiles.cell
            icon: active ? "󰂯" : "󰂲"
            label: "Bluetooth"
            detail: {
                if (!active)
                    return "Desactivado"
                const device = Svc.SystemControls.bluetoothDevices.find(item => item.connected)
                return device ? device.name : "Activado"
            }
            active: Svc.SystemControls.bluetoothEnabled
            expandable: true
            expanded: root.expanded === "bluetooth"
            onClicked: {
                const turningOn = !Svc.SystemControls.bluetoothEnabled
                Svc.SystemControls.toggleBluetooth()
                root.expanded = turningOn ? "bluetooth"
                    : root.expanded === "bluetooth" ? "" : root.expanded
            }
            onExpandClicked: root.toggleExpanded("bluetooth")
        }

        ToggleTile {
            width: tiles.cell
            icon: active ? "󰂛" : "󰂚"
            label: "No molestar"
            detail: active ? "Activo" : "Inactivo"
            active: Svc.Notifications.dnd
            onClicked: {
                Svc.Notifications.toggleDnd()
                Svc.Toast.info(Svc.Notifications.dnd
                    ? "No molestar activado" : "No molestar desactivado")
            }
        }

        ToggleTile {
            width: tiles.cell
            icon: "󰖂"
            label: "VPN"
            detail: active ? (Svc.Vpn.vpnName || "Conectada") : "Sin conexión"
            active: Svc.Vpn.connected
            onClicked: Svc.Popover.show("vpn", Svc.Popover.screen,
                Svc.Popover.anchorX, Svc.Popover.barExtent, Svc.Popover.atTop)
        }

        ToggleTile {
            width: tiles.cell
            icon: "󰓅"
            label: "Energía"
            detail: Svc.SystemControls.profileLabel(Svc.SystemControls.powerProfile)
            active: Svc.SystemControls.powerProfile === "performance"
            onClicked: Svc.SystemControls.cyclePowerProfile()
        }

        ToggleTile {
            width: tiles.cell
            icon: "󰖔"
            label: "Luz nocturna"
            detail: Svc.NightLight.detail
            enabled: Svc.NightLight.available
            active: Svc.NightLight.wanted && !Svc.NightLight.failed
            expandable: Svc.NightLight.available
            expanded: root.expanded === "night"
            onClicked: Svc.NightLight.toggle()
            onExpandClicked: root.toggleExpanded("night")
        }

        ToggleTile {
            width: tiles.cell
            icon: active ? "󰅶" : "󰛊"
            label: "Mantener despierto"
            detail: active ? "Activo"
                : Svc.Idle.enabled ? "Apagado: " + Settings.screenOffMinutes + " min"
                : "No se apaga sola"
            active: Svc.Idle.awake
            onClicked: Svc.Idle.toggleAwake()
        }

        ToggleTile {
            width: tiles.cell
            icon: "󰒓"
            label: "Ajustes"
            detail: "Apariencia y barra"
            onClicked: {
                Svc.Popover.close()
                Svc.UI.showSettings()
            }
        }
    }

    NightLightCard {
        width: parent.width
        visible: root.expanded === "night"
    }

    // ── Lista desplegada ────────────────────────────────────────
    Rectangle {
        width: parent.width
        height: details.implicitHeight + 24
        visible: root.expanded === "wifi" || root.expanded === "bluetooth"
        radius: Colors.shapeCard
        color: Colors.card

        Column {
            id: details
            readonly property bool wifi: root.expanded === "wifi"
            readonly property bool ready: wifi ? Svc.SystemControls.wifiEnabled
                : Svc.SystemControls.bluetoothEnabled
            readonly property bool busy: wifi ? Svc.SystemControls.wifiScanning
                : Svc.SystemControls.bluetoothScanning
            readonly property string error: wifi ? Svc.SystemControls.wifiError
                : Svc.SystemControls.bluetoothError
            readonly property var entries: !ready ? []
                : wifi ? Svc.SystemControls.wifiNetworks
                : Svc.SystemControls.bluetoothDevices

            x: 14
            y: 12
            width: parent.width - 28
            spacing: 8

            SectionHeader {
                width: parent.width
                title: details.wifi ? "Redes Wi-Fi" : "Dispositivos Bluetooth"
                count: details.entries.length

                ExpressiveButton {
                    implicitHeight: 30
                    icon: "󰑐"
                    onCard: true
                    enabled: details.ready
                    busy: details.busy
                    accessibleName: "Buscar de nuevo"
                    onClicked: details.wifi
                        ? Svc.SystemControls.refreshWifiList()
                        : Svc.SystemControls.refreshBluetoothList()
                }
            }

            Text {
                width: parent.width
                visible: details.entries.length === 0
                text: !details.ready
                    ? (details.wifi ? "Activa Wi-Fi para ver las redes."
                        : "Activa Bluetooth para ver los dispositivos.")
                    : details.busy ? "Buscando…"
                    : details.error !== "" ? details.error
                    : details.wifi ? "No hay redes disponibles."
                    : "No hay dispositivos vinculados."
                color: details.ready && !details.busy && details.error !== ""
                    ? Colors.readable(Colors.red, Colors.card) : Colors.textOnCard
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                wrapMode: Text.Wrap
            }

            ListView {
                id: detailList
                width: parent.width
                height: Math.min(186, details.entries.length * 47 - 3
                    + (details.wifi && root.pendingWifi !== "" ? 45 : 0))
                visible: details.entries.length > 0
                clip: true
                spacing: 3
                boundsBehavior: Flickable.StopAtBounds
                model: details.entries

                delegate: Column {
                    id: row
                    required property var modelData
                    required property int index

                    readonly property string key: modelData.ssid ?? modelData.mac ?? ""
                    readonly property bool isWifi: modelData.ssid !== undefined
                    readonly property bool linked: isWifi ? modelData.active === true
                        : modelData.connected === true
                    readonly property bool connecting: key !== ""
                        && key === (isWifi ? Svc.SystemControls.connectingWifi
                            : Svc.SystemControls.connectingBluetooth)
                    readonly property bool passwordOpen: isWifi && root.pendingWifi === key

                    width: detailList.width
                    spacing: 3

                    onPasswordOpenChanged: if (passwordOpen) password.forceActiveFocus()
                    Component.onCompleted: if (passwordOpen) password.forceActiveFocus()

                    Rectangle {
                        width: parent.width
                        height: 44
                        color: rowHover.hovered ? Qt.lighter(Colors.control, 1.08) : Colors.control
                        topLeftRadius: row.index === 0 ? Colors.shapeActive : Colors.shapeInner
                        topRightRadius: topLeftRadius
                        bottomLeftRadius: row.index === detailList.count - 1 && !row.passwordOpen
                            ? Colors.shapeActive : Colors.shapeInner
                        bottomRightRadius: bottomLeftRadius

                        Behavior on color { ColorAnimation { duration: Colors.animFast } }

                        HoverHandler { id: rowHover }

                        Text {
                            id: rowIcon
                            x: 13
                            anchors.verticalCenter: parent.verticalCenter
                            text: !row.isWifi ? "󰂯"
                                : row.modelData.signal >= 75 ? "󰤨"
                                : row.modelData.signal >= 50 ? "󰤥"
                                : row.modelData.signal >= 25 ? "󰤢" : "󰤟"
                            color: row.linked ? Colors.accent : Colors.textStrong
                            font.family: Colors.iconFont
                            font.pixelSize: 17
                        }

                        Column {
                            anchors.left: rowIcon.right
                            anchors.leftMargin: 11
                            anchors.right: rowAction.left
                            anchors.rightMargin: 8
                            anchors.verticalCenter: parent.verticalCenter

                            Text {
                                width: parent.width
                                text: row.isWifi ? row.modelData.ssid : row.modelData.name
                                color: Colors.textStrong
                                font.family: Colors.fontUi
                                font.pixelSize: Colors.fontSizeXs
                                font.weight: row.linked ? Font.DemiBold : Font.Medium
                                textFormat: Text.PlainText
                                elide: Text.ElideRight
                            }

                            Text {
                                width: parent.width
                                text: row.isWifi
                                    ? (row.modelData.secured ? "Protegida" : "Abierta")
                                        + " · " + row.modelData.signal + "%"
                                    : row.linked ? "Conectado" : "Vinculado"
                                color: Colors.textOnControl
                                font.family: Colors.fontUi
                                font.pixelSize: Math.max(9, Colors.fontSizeXs - 1)
                                elide: Text.ElideRight
                            }
                        }

                        ExpressiveButton {
                            id: rowAction
                            anchors.right: parent.right
                            anchors.rightMargin: 7
                            anchors.verticalCenter: parent.verticalCenter
                            implicitHeight: 30
                            text: row.connecting ? "Espera…"
                                : row.isWifi ? (row.linked ? "Conectada" : "Conectar")
                                : row.linked ? "Desconectar" : "Conectar"
                            checked: row.linked
                            busy: row.connecting
                            opacity: enabled || row.linked ? 1 : 0.45
                            enabled: !(row.isWifi && row.linked)
                                && (row.isWifi ? Svc.SystemControls.connectingWifi === ""
                                    : Svc.SystemControls.connectingBluetooth === "")
                                || row.connecting
                            onClicked: {
                                if (!row.isWifi) {
                                    Svc.SystemControls.toggleBluetoothDevice(row.modelData)
                                } else if (row.modelData.secured) {
                                    root.wifiPassword = ""
                                    root.pendingWifi = row.key
                                } else {
                                    root.closePassword()
                                    Svc.SystemControls.connectWifi(row.key, "")
                                }
                            }
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: 42
                        visible: row.passwordOpen
                        radius: Colors.shapeActive
                        color: Colors.sheet
                        border.width: password.activeFocus ? 2 : 0
                        border.color: Colors.accent

                        TextInput {
                            id: password
                            anchors.left: parent.left
                            anchors.leftMargin: 14
                            anchors.right: joinButton.left
                            anchors.rightMargin: 8
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.wifiPassword
                            color: Colors.textStrong
                            selectionColor: Colors.accent
                            selectedTextColor: Colors.inkOn(Colors.accent)
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeXs
                            echoMode: TextInput.Password
                            selectByMouse: true
                            clip: true
                            onTextEdited: root.wifiPassword = text
                            onAccepted: root.joinWifi()

                            Text {
                                anchors.fill: parent
                                visible: password.text.length === 0
                                text: "Contraseña"
                                color: Colors.textOnCard
                                font: password.font
                                elide: Text.ElideRight
                            }
                        }

                        ExpressiveButton {
                            id: joinButton
                            anchors.right: cancelButton.left
                            anchors.rightMargin: 5
                            anchors.verticalCenter: parent.verticalCenter
                            implicitHeight: 30
                            tone: "accent"
                            text: "Unirse"
                            enabled: root.wifiPassword.length > 0
                            onClicked: root.joinWifi()
                        }

                        ExpressiveButton {
                            id: cancelButton
                            anchors.right: parent.right
                            anchors.rightMargin: 6
                            anchors.verticalCenter: parent.verticalCenter
                            implicitHeight: 30
                            icon: "󰅖"
                            iconPixelSize: 12
                            accessibleName: "Cancelar"
                            onClicked: root.closePassword()
                        }
                    }
                }
            }
        }
    }

    // ── Volumen y brillo ────────────────────────────────────────
    ThickSlider {
        width: parent.width
        icon: Svc.Audio.icon
        iconClickable: true
        fill: Svc.Audio.muted ? Colors.textMuted : Colors.accent
        value: Svc.Audio.volume / 100
        valueText: !Svc.Audio.ready ? "N/D"
            : Svc.Audio.muted ? "Silenciado" : Svc.Audio.volume + "%"
        accessibleName: "Volumen"
        enabled: Svc.Audio.ready
        onMoved: value => Svc.Audio.setVolume(Math.round(value * 100))
        onIconClicked: Svc.Audio.toggleMute()
    }

    ThickSlider {
        width: parent.width
        icon: value >= 0.67 ? "󰃠" : value >= 0.34 ? "󰃟" : "󰃞"
        value: Svc.Brightness.supported ? Svc.Brightness.percent / 100 : 0
        valueText: Svc.Brightness.supported ? Svc.Brightness.percent + "%" : "N/D"
        accessibleName: "Brillo"
        enabled: Svc.Brightness.supported
        onMoved: value => Svc.Brightness.setPercent(Math.round(value * 100))
    }

    // ── Reproductor ─────────────────────────────────────────────
    Rectangle {
        width: parent.width
        height: 76
        visible: Svc.Media.available
        radius: Colors.shapeCard
        color: Colors.card

        MediaArt {
            id: art
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            width: 54
            height: 54
            radius: Colors.shapeActive
            background: Colors.control
        }

        Column {
            anchors.left: art.right
            anchors.leftMargin: 13
            anchors.right: transport.left
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            Text {
                width: parent.width
                text: Svc.Media.title || "Sin título"
                color: Colors.textStrong
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeSm
                font.weight: Font.DemiBold
                textFormat: Text.PlainText
                elide: Text.ElideRight
            }

            Text {
                width: parent.width
                text: Svc.Media.artist || Svc.Media.identity || "Reproductor"
                color: Colors.textOnCard
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                textFormat: Text.PlainText
                elide: Text.ElideRight
            }
        }

        Row {
            id: transport
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            spacing: 5

            ExpressiveButton {
                implicitHeight: 34
                onCard: true
                icon: "󰒮"
                anchors.verticalCenter: parent.verticalCenter
                accessibleName: "Anterior"
                onClicked: Svc.Media.previous()
            }

            ExpressiveButton {
                implicitHeight: 46
                icon: Svc.Media.playing ? "󰏤" : "󰐊"
                iconPixelSize: 20
                tone: "alt"
                checked: Svc.Media.playing
                accessibleName: Svc.Media.playing ? "Pausar" : "Reproducir"
                onClicked: Svc.Media.toggle()
            }

            ExpressiveButton {
                implicitHeight: 34
                onCard: true
                icon: "󰒭"
                anchors.verticalCenter: parent.verticalCenter
                accessibleName: "Siguiente"
                onClicked: Svc.Media.next()
            }
        }
    }

    // ── Bandeja del sistema ─────────────────────────────────────
    Row {
        width: parent.width
        spacing: 6
        visible: SystemTray.items.values.length > 0

        Repeater {
            model: SystemTray.items.values.slice(0, 8)

            delegate: Rectangle {
                id: trayItem
                required property var modelData

                width: 36
                height: 36
                radius: trayMouse.pressed ? Colors.shapePressed : Colors.pill(height)
                color: trayMouse.containsMouse ? Colors.control : Colors.card

                Behavior on color { ColorAnimation { duration: Colors.animFast } }

                Image {
                    id: trayIcon
                    anchors.centerIn: parent
                    width: 18
                    height: 18
                    source: {
                        const icon = trayItem.modelData.icon || ""
                        if (icon === "")
                            return ""
                        return icon.startsWith("image://") ? icon : Quickshell.iconPath(icon, "")
                    }
                    smooth: true
                }

                Text {
                    anchors.centerIn: parent
                    visible: trayIcon.status !== Image.Ready || trayIcon.paintedWidth <= 0
                    text: "󰍜"
                    color: Colors.textStrong
                    font.family: Colors.iconFont
                    font.pixelSize: 15
                }

                MouseArea {
                    id: trayMouse
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: mouse => {
                        if (mouse.button === Qt.RightButton && trayItem.modelData.hasMenu) {
                            const point = mapToItem(null, width, height)
                            trayItem.modelData.display(trayItem.QsWindow.window, point.x, point.y)
                        } else {
                            trayItem.modelData.activate()
                        }
                    }
                }
            }
        }
    }

    // ── Sesión ──────────────────────────────────────────────────
    Row {
        id: session
        width: parent.width
        visible: root.pendingAction === null

        Repeater {
            model: [
                { icon: "󰌾", label: "Bloquear", command: ["hyprlock"] },
                {
                    icon: "󰒲", label: "Suspender", command: ["systemctl", "suspend"],
                    title: "¿Suspender el equipo?",
                    message: "La sesión quedará en pausa."
                },
                {
                    icon: "󰜉", label: "Reiniciar", command: ["systemctl", "reboot"], danger: true,
                    title: "¿Reiniciar el equipo?",
                    message: "Se cerrarán las aplicaciones abiertas."
                },
                {
                    icon: "󰐥", label: "Apagar", command: ["systemctl", "poweroff"], danger: true,
                    title: "¿Apagar el equipo?",
                    message: "Se cerrarán las aplicaciones abiertas."
                },
                { icon: "󰀻", label: "Lanzador", special: "launcher" },
                { icon: "󰑐", label: "Actualizar", special: "reload" }
            ]

            delegate: Column {
                id: sessionItem
                required property var modelData

                width: session.width / 6
                spacing: 5

                ExpressiveButton {
                    anchors.horizontalCenter: parent.horizontalCenter
                    implicitHeight: 46
                    icon: sessionItem.modelData.icon
                    iconPixelSize: 18
                    accessibleName: sessionItem.modelData.label
                    onClicked: {
                        const item = sessionItem.modelData
                        if (item.special === "launcher") {
                            Svc.Popover.close()
                            Svc.UI.showLauncher()
                        } else if (item.special === "reload") {
                            root.reload()
                            Svc.Toast.info("Centro de control actualizado")
                        } else if (item.title) {
                            root.pendingAction = item
                        } else {
                            root.commandRequested(item.command)
                        }
                    }
                }

                Text {
                    width: parent.width
                    text: sessionItem.modelData.label
                    color: Colors.textMuted
                    font.family: Colors.fontUi
                    font.pixelSize: Math.max(9, Colors.fontSizeXs - 1)
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                }
            }
        }
    }

    // Suspender, reiniciar y apagar piden confirmación en el mismo sitio.
    Rectangle {
        width: parent.width
        height: 67
        visible: root.pendingAction !== null
        radius: Colors.shapeCard
        color: Colors.card

        Column {
            anchors.left: parent.left
            anchors.leftMargin: 16
            anchors.right: confirmActions.left
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1

            Text {
                width: parent.width
                text: root.pendingAction ? root.pendingAction.title : ""
                color: Colors.textStrong
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeSm
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }

            Text {
                width: parent.width
                text: root.pendingAction ? root.pendingAction.message : ""
                color: Colors.textOnCard
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }
        }

        Row {
            id: confirmActions
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            ExpressiveButton {
                onCard: true
                text: "Cancelar"
                onClicked: root.pendingAction = null
            }

            ExpressiveButton {
                tone: root.pendingAction && root.pendingAction.danger ? "danger" : "accent"
                text: root.pendingAction ? root.pendingAction.label : ""
                onClicked: {
                    const command = root.pendingAction.command
                    root.pendingAction = null
                    root.commandRequested(command)
                }
            }
        }
    }
}
