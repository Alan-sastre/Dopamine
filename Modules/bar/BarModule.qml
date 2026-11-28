import QtQuick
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

                    implicitWidth:  isActive ? 30 : 22
                    implicitHeight: 22
                    radius: Colors.radiusSm
                    color: isActive ? Colors.accent
                        : hovered ? Colors.overlay
                        : "transparent"

                    Behavior on color { ColorAnimation { duration: Colors.animFast } }
                    Behavior on implicitWidth { NumberAnimation { duration: Colors.animFast; easing.type: Easing.OutCubic } }

                    Text {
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

                    Rectangle {
                        anchors {
                            horizontalCenter: parent.horizontalCenter
                            bottom: parent.bottom
                            bottomMargin: 2
                        }
                        width: wsBtn.hasWindows && !wsBtn.isActive ? 4 : 0
                        height: 2
                        radius: 1
                        color: Colors.accentAlt
                        visible: wsBtn.hasWindows && !wsBtn.isActive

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
            color: Colors.text
            verticalAlignment: Text.AlignVCenter
        }
    }

    Component {
        id: dateComponent
        Text {
            text: Svc.Clock.dateShort
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeSm
            color: Colors.textMuted
            verticalAlignment: Text.AlignVCenter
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
        }
    }

    // ── Indicadores ─────────────────────────────────────────────
    Component {
        id: cpuComponent
        StatChip { icon: "󰻠"; value: Math.round(Svc.SystemInfo.cpuUsage) + "%" }
    }

    Component {
        id: ramComponent
        StatChip { icon: "󰍛"; value: Math.round(Svc.SystemInfo.memUsage) + "%" }
    }

    Component {
        id: batteryComponent
        StatChip {
            icon: Svc.SystemInfo.batteryIcon
            value: Math.round(Svc.SystemInfo.batteryPercent) + "%"
        }
    }

    Component {
        id: volumeComponent
        VolumeChip {}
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

        implicitWidth: 62
        implicitHeight: Colors.barHeight - 8

        Row {
            anchors.centerIn: parent
            spacing: 3

            Text {
                text: chip.icon
                height: Colors.barHeight - 8
                font.family: Colors.iconFont
                font.pixelSize: Colors.fontSizeMd
                color: Colors.textMuted
                verticalAlignment: Text.AlignVCenter
            }

            Text {
                text: chip.value
                width: 32
                height: Colors.barHeight - 8
                font.family: Colors.fontFamily
                font.pixelSize: Colors.fontSizeSm
                color: Colors.text
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
            }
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
                width: 34
                height: Colors.barHeight - 8
                text: Svc.Audio.ready
                    ? (Svc.Audio.muted ? "Mute" : Svc.Audio.volume + "%")
                    : "—"
                font.family: Colors.fontFamily
                font.pixelSize: Colors.fontSizeSm
                color: Svc.Audio.muted ? Colors.textMuted : Colors.text
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
            }

            Item {
                id: volumeSlider
                width: 52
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
