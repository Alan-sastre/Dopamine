import QtQuick
import QtQuick.Controls
import Quickshell
import "../Config"
import "../Services" as Svc

// Lista de notificaciones compartida por el popover y la isla.
// Agrupa las notificaciones activas por aplicación, permite silenciar una app,
// colapsar grupos y, cuando se pide, consultar el historial persistente.
Column {
    id: root

    property bool compact: false
    property int limit: 0
    property bool allowHistory: false
    property bool historyOpen: false
    property var collapsedApps: []

    width: parent ? parent.width : 0
    spacing: root.compact ? 6 : 8

    readonly property var activeSource: {
        // Las más recientes primero, para que el límite no oculte las nuevas.
        const items = Svc.Notifications.items.slice().reverse()
        return root.limit > 0 ? items.slice(0, root.limit) : items
    }
    readonly property var groups: root.buildGroups(root.activeSource)
    readonly property var historyEntries: Svc.Notifications.history

    function resolveGroupIcon(appIcon) {
        const raw = String(appIcon || "").trim()
        if (raw.length === 0)
            return ""
        if (raw.startsWith("image://") || raw.startsWith("file://")
                || raw.startsWith("/"))
            return raw
        if (Quickshell.hasThemeIcon(raw))
            return Quickshell.iconPath(raw)
        return ""
    }

    function resolveGroupGlyph(appName, appIcon) {
        const haystack = (String(appName || "") + " " + String(appIcon || "")).toLowerCase()
        if (haystack.includes("reboot") || haystack.includes("restart")
                || haystack.includes("reinici"))
            return "󰜉"
        if (haystack.includes("update") || haystack.includes("actualiz")
                || haystack.includes("cachyos"))
            return "󰚰"
        if (haystack.includes("fish") || haystack.includes("terminal")
                || haystack.includes("ghostty") || haystack.includes("kitty")
                || haystack.includes("alacritty") || haystack.includes("shell")
                || haystack.includes("bash") || haystack.includes("zsh"))
            return "󰆍"
        return "󰂚"
    }

    function buildGroups(items) {
        const result = []
        for (let i = 0; i < items.length; i++) {
            const item = items[i]
            const appName = Svc.Notifications.appLabel(item.appName)
            const key = appName.toLowerCase()
            let group = null
            for (let g = 0; g < result.length; g++) {
                if (result[g].key === key) {
                    group = result[g]
                    break
                }
            }
            if (group === null) {
                group = {
                    key: key,
                    appName: appName,
                    appIcon: item.appIcon || "",
                    iconSource: root.resolveGroupIcon(item.appIcon),
                    glyph: root.resolveGroupGlyph(appName, item.appIcon),
                    items: [],
                    muted: Svc.Notifications.mutedApps.indexOf(appName) >= 0,
                    collapsed: root.collapsedApps.indexOf(key) >= 0
                }
                result.push(group)
            }
            group.items.push(item)
        }
        return result
    }

    function toggleGroup(key) {
        const next = root.collapsedApps.slice()
        const index = next.indexOf(key)
        if (index >= 0)
            next.splice(index, 1)
        else
            next.push(key)
        root.collapsedApps = next
    }

    function formatHistoryTime(value) {
        const date = new Date(Number(value || 0))
        if (isNaN(date.getTime()))
            return ""
        const now = new Date()
        const sameDay = date.getFullYear() === now.getFullYear()
            && date.getMonth() === now.getMonth()
            && date.getDate() === now.getDate()
        return Qt.formatDateTime(date, sameDay ? "HH:mm" : "dd/MM HH:mm")
    }

    Repeater {
        model: root.groups

        delegate: Column {
            id: groupColumn
            required property var modelData

            width: root.width
            spacing: root.compact ? 4 : 6

            Rectangle {
                id: groupHeader
                width: parent.width
                height: root.compact ? 26 : 30
                radius: Colors.radiusSm
                color: groupHeaderMouse.containsMouse ? Colors.overlay : Colors.surface
                border.width: 1
                border.color: Qt.rgba(Colors.border.r, Colors.border.g, Colors.border.b, 0.28)

                Behavior on color { ColorAnimation { duration: Colors.animFast } }

                MouseArea {
                    id: groupHeaderMouse
                    anchors.fill: parent
                    anchors.rightMargin: 56
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.toggleGroup(groupColumn.modelData.key)
                }

                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 7

                    Rectangle {
                        width: root.compact ? 18 : 22
                        height: width
                        radius: root.compact ? 6 : 7
                        anchors.verticalCenter: parent.verticalCenter
                        color: Qt.rgba(Colors.accent.r, Colors.accent.g, Colors.accent.b, 0.16)

                        Image {
                            id: groupIcon
                            anchors.fill: parent
                            anchors.margins: root.compact ? 3 : 4
                            source: groupColumn.modelData.iconSource
                            visible: source !== "" && status === Image.Ready
                            fillMode: Image.PreserveAspectFit
                            asynchronous: true
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: !groupIcon.visible
                            text: groupColumn.modelData.glyph || "󰂚"
                            color: groupColumn.modelData.muted ? Colors.yellow : Colors.accent
                            font.family: Colors.iconFont
                            font.pixelSize: root.compact ? 10 : 12
                        }
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.min(implicitWidth,
                            root.width - 126 - (countBadge.visible ? 24 : 0))
                        text: groupColumn.modelData.appName
                        color: groupColumn.modelData.muted ? Colors.textMuted : Colors.text
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                        font.weight: Font.Medium
                        elide: Text.ElideRight
                    }

                    Rectangle {
                        id: countBadge
                        anchors.verticalCenter: parent.verticalCenter
                        visible: groupColumn.modelData.items.length > 1
                        width: visible ? Math.max(16, countText.implicitWidth + 8) : 0
                        height: 16
                        radius: 8
                        color: Qt.rgba(Colors.border.r, Colors.border.g, Colors.border.b, 0.5)

                        Text {
                            id: countText
                            anchors.centerIn: parent
                            text: groupColumn.modelData.items.length
                            color: Colors.textMuted
                            font.family: Colors.fontFamily
                            font.pixelSize: 9
                        }
                    }
                }

                Row {
                    anchors.right: parent.right
                    anchors.rightMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: groupColumn.modelData.muted ? "󰂛" : "󰂚"
                        color: groupColumn.modelData.muted ? Colors.yellow
                            : muteMouse.containsMouse ? Colors.accent : Colors.textSubtle
                        font.family: Colors.iconFont
                        font.pixelSize: 12

                        MouseArea {
                            id: muteMouse
                            anchors.fill: parent
                            anchors.margins: -3
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Svc.Notifications.toggleMute(
                                groupColumn.modelData.appName)
                        }
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: groupColumn.modelData.collapsed ? "󰅂" : "󰅀"
                        color: Colors.textSubtle
                        font.family: Colors.iconFont
                        font.pixelSize: 11

                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -3
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.toggleGroup(groupColumn.modelData.key)
                        }
                    }
                }
            }

            Column {
                width: parent.width
                spacing: root.compact ? 5 : 6
                visible: !groupColumn.modelData.collapsed

                Repeater {
                    model: groupColumn.modelData.items

                    delegate: NotificationCard {
                        required property var modelData

                        width: groupColumn.width
                        notification: modelData
                        compact: root.compact
                        grouped: true
                        onDismissRequested: Svc.Notifications.dismiss(modelData.id)
                    }
                }
            }
        }
    }

    Rectangle {
        visible: root.allowHistory && root.historyEntries.length > 0
        width: parent.width
        height: visible ? 1 : 0
        color: Qt.rgba(Colors.border.r, Colors.border.g, Colors.border.b, 0.35)
    }

    Rectangle {
        id: historyToggle
        visible: root.allowHistory && root.historyEntries.length > 0
        width: parent.width
        height: visible ? (root.compact ? 26 : 30) : 0
        radius: Colors.radiusSm
        color: historyToggleMouse.containsMouse ? Colors.overlay : Colors.surface
        border.width: 1
        border.color: Qt.rgba(Colors.border.r, Colors.border.g, Colors.border.b, 0.28)

        Behavior on color { ColorAnimation { duration: Colors.animFast } }

        MouseArea {
            id: historyToggleMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.historyOpen = !root.historyOpen
        }

        Row {
            anchors.left: parent.left
            anchors.leftMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            spacing: 7

            Text {
                text: "󰥔"
                color: Colors.textMuted
                font.family: Colors.iconFont
                font.pixelSize: 12
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                text: "Historial"
                color: Colors.text
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                font.weight: Font.Medium
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                text: String(root.historyEntries.length)
                color: Colors.textSubtle
                font.family: Colors.fontFamily
                font.pixelSize: Colors.fontSizeXs
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        Row {
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            Text {
                visible: root.historyOpen && root.historyEntries.length > 0
                text: "Limpiar"
                color: clearHistoryMouse.containsMouse ? Colors.red : Colors.textSubtle
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                anchors.verticalCenter: parent.verticalCenter

                MouseArea {
                    id: clearHistoryMouse
                    anchors.fill: parent
                    anchors.margins: -4
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        Svc.Notifications.clearHistory()
                        Svc.Toast.info("Historial de notificaciones limpiado")
                    }
                }
            }

            Text {
                text: root.historyOpen ? "󰅀" : "󰅂"
                color: Colors.textSubtle
                font.family: Colors.iconFont
                font.pixelSize: 11
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }

    Item {
        width: parent.width
        height: visible ? (root.compact ? 16 : 18) : 0
        visible: root.allowHistory && root.historyOpen
            && root.historyEntries.length > 0

        Text {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: "Notificaciones anteriores"
            color: Colors.textSubtle
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeXs
        }
    }

    ListView {
        id: historyList
        visible: root.allowHistory && root.historyOpen
            && root.historyEntries.length > 0
        width: parent.width
        height: visible
            ? Math.min(root.compact ? 148 : 220,
                root.historyEntries.length * (root.compact ? 44 : 48))
            : 0
        clip: true
        spacing: 4
        boundsBehavior: Flickable.StopAtBounds
        model: root.historyOpen ? root.historyEntries : []

        ScrollBar.vertical: ScrollBar {
            policy: ScrollBar.AsNeeded

            contentItem: Rectangle {
                implicitWidth: 4
                radius: 2
                color: Qt.rgba(Colors.textSubtle.r, Colors.textSubtle.g,
                    Colors.textSubtle.b, 0.55)
                opacity: parent.active ? 1 : 0
            }
        }

        delegate: Rectangle {
            id: historyRow
            required property var modelData

            width: historyList.width - 6
            height: root.compact ? 40 : 44
            radius: Colors.radiusSm
            color: Colors.overlay
            border.width: 1
            border.color: Qt.rgba(Colors.border.r, Colors.border.g, Colors.border.b, 0.22)

            Row {
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 8
                spacing: 7

                Rectangle {
                    width: 22
                    height: 22
                    radius: 7
                    anchors.verticalCenter: parent.verticalCenter
                    color: Qt.rgba(Colors.textMuted.r, Colors.textMuted.g, Colors.textMuted.b, 0.12)

                    Text {
                        anchors.centerIn: parent
                        text: "󰂚"
                        color: Colors.textMuted
                        font.family: Colors.iconFont
                        font.pixelSize: 11
                    }
                }

                Column {
                    width: parent.width - 22 - 42 - parent.spacing * 2
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 1

                    Text {
                        width: parent.width
                        text: historyRow.modelData.appName || "Notificación"
                        color: Colors.textMuted
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                        elide: Text.ElideRight
                    }

                    Text {
                        width: parent.width
                        text: {
                            const entry = historyRow.modelData
                            const summary = String(entry.summary || "")
                            const body = String(entry.body || "")
                            return summary.length > 0 ? summary
                                : body.length > 0 ? body : "Sin contenido"
                        }
                        color: Colors.text
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                        elide: Text.ElideRight
                    }
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 42
                    text: root.formatHistoryTime(historyRow.modelData.time)
                    color: Colors.textSubtle
                    font.family: Colors.fontFamily
                    font.pixelSize: 9
                    horizontalAlignment: Text.AlignRight
                }
            }
        }
    }
}
