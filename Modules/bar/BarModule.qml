import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Hyprland
import "../../Config"
import "../../Services" as Svc

// Renderiza un módulo de la barra a partir de su id. El orden y el lado
// viven en Settings; este componente solo conoce cómo dibujar cada uno.
Item {
    id: root

    property string moduleId: ""
    property var screen: null

    readonly property var monitor: root.screen
        ? Hyprland.monitorFor(root.screen)
        : Hyprland.focusedMonitor
    readonly property bool available: root.moduleId !== "battery"
        || Svc.SystemInfo.hasBattery
    readonly property bool shown: Settings.moduleVisible(root.moduleId)

    visible: root.shown && root.available && loader.item !== null
    implicitWidth: loader.item ? loader.item.implicitWidth : 0
    implicitHeight: loader.item ? loader.item.implicitHeight : Colors.barHeight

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
        case "ram":        return ramComponent
        case "battery":    return batteryComponent
        case "volume":     return volumeComponent
        case "media":      return mediaComponent
        case "github":     return githubComponent
        case "clipboard":  return clipboardComponent
        case "notifications": return notificationsComponent
        case "settings":   return settingsComponent
        default:           return emptyComponent
        }
    }

    function workspaceById(id) {
        for (const ws of Hyprland.workspaces.values)
            if (ws.id === id) return ws
        return null
    }

    function focusWorkspace(id) {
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
                onClicked: Svc.UI.openIsland("clock")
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
                onClicked: Svc.UI.openIsland("clock")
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
                onClicked: Svc.UI.openIsland("clock")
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
            onClicked: Svc.UI.openIsland("system")
        }
    }

    Component {
        id: ramComponent
        StatChip {
            icon: "󰍛"
            value: Math.round(Svc.SystemInfo.memUsage) + "%"
            ratio: Svc.SystemInfo.memUsage / 100
            onClicked: Svc.UI.openIsland("system")
        }
    }

    Component {
        id: batteryComponent
        StatChip {
            icon: Svc.SystemInfo.batteryIcon
            value: Math.round(Svc.SystemInfo.batteryPercent) + "%"
            ratio: Svc.SystemInfo.batteryPercent / 100
            onClicked: Svc.UI.openIsland("battery")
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
                onClicked: Svc.UI.openIsland("github")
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
                onClicked: Svc.UI.openIsland("clipboard")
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

            Row {
                id: mediaRow
                anchors.centerIn: parent
                spacing: 5

                Text {
                    text: Svc.Media.playing ? "󰏤" : "󰝚"
                    font.family: Colors.iconFont
                    font.pixelSize: Colors.fontSizeMd
                    color: Svc.Media.available ? Colors.accent : Colors.textSubtle
                }

                Text {
                    width: 130
                    visible: Svc.Media.available && text.length > 0
                    text: Svc.Media.title
                    elide: Text.ElideRight
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    color: Colors.text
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
                text: "󰂚"
                font.family: Colors.iconFont
                font.pixelSize: Colors.iconSize
                color: Svc.Notifications.dnd ? Colors.yellow
                    : Svc.Notifications.count > 0 ? Colors.text : Colors.textMuted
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
                onClicked: Svc.UI.openIsland("notifications")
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

    // ── Chip de indicador ───────────────────────────────────────
    component StatChip: Item {
        id: chip
        property string icon
        property string value
        property real ratio: 0
        signal clicked()

        readonly property bool ring: Settings.chipStyle === "ring"
        readonly property bool hovered: chipHover.hovered
        readonly property bool showValue: Settings.chipFigure === "always"
            || (Settings.chipFigure === "hover" && chipHover.hovered)

        implicitWidth: ring
            ? 24 + (showValue ? 32 : 0)
            : (Settings.chipFigure === "never" ? 26 : 62)
        implicitHeight: Colors.barHeight - 8

        HoverHandler { id: chipHover }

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
                    text: chip.icon
                    font.family: Colors.iconFont
                    font.pixelSize: Colors.fontSizeMd
                    color: Colors.textMuted
                }

                Shape {
                    anchors.centerIn: parent
                    width: 22
                    height: 22
                    visible: chip.ring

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

        implicitWidth: volumeRow.implicitWidth + Colors.spacingSm * 2
        implicitHeight: Colors.barHeight - 8
        readonly property bool hovered: volumeHover.hovered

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
                    onClicked: Svc.UI.openIsland("volume")
                }
            }

            Item {
                id: volumeSlider
                width: 84
                height: Colors.barHeight - 8

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    height: 4
                    radius: 2
                    color: Colors.surface
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: volumeSlider.width * (Svc.Audio.volume / 100)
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
                    x: Math.max(0, Math.min(volumeSlider.width - width,
                        volumeSlider.width * (Svc.Audio.volume / 100) - width / 2))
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
        }

        HoverHandler { id: volumeHover }

        WheelHandler {
            onWheel: event => {
                if (event.angleDelta.y > 0) Svc.Audio.increaseVolume(5)
                else Svc.Audio.decreaseVolume(5)
            }
        }
    }
}
