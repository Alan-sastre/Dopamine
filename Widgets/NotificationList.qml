import QtQuick
import QtQuick.Controls
import "../Config"
import "../Services" as Svc
import "controls"

// Lista de notificaciones compartida por el popover y la isla. Cada app es un
// bloque continuo: cabecera arriba y sus notificaciones debajo. Permite
// silenciar una app, plegar grupos y consultar el historial persistente.
Column {
    id: root

    property bool compact: false
    property int limit: 0
    property bool allowHistory: false
    property bool historyOpen: false
    property var collapsedApps: []

    width: parent ? parent.width : 0
    spacing: 10

    readonly property var activeSource: {
        // Las más recientes primero, para que el límite no oculte las nuevas.
        const items = Svc.Notifications.items.slice().reverse()
        return root.limit > 0 ? items.slice(0, root.limit) : items
    }
    readonly property var groups: root.buildGroups(root.activeSource)
    readonly property var historyEntries: Svc.Notifications.history

    function buildGroups(items) {
        const result = []
        for (const item of items) {
            const appName = Svc.Notifications.appLabel(item.appName)
            const key = appName.toLowerCase()
            let group = result.find(entry => entry.key === key)
            if (!group) {
                group = {
                    key: key,
                    appName: appName,
                    appIcon: String(item.appIcon || ""),
                    urgency: 0,
                    items: [],
                    muted: Svc.Notifications.mutedApps.indexOf(appName) >= 0,
                    collapsed: root.collapsedApps.indexOf(key) >= 0
                }
                result.push(group)
            }
            group.urgency = Math.max(group.urgency, Number(item.urgency ?? 1))
            group.items.push(item)
        }
        return result
    }

    function toggleGroup(key) {
        root.collapsedApps = root.collapsedApps.indexOf(key) >= 0
            ? root.collapsedApps.filter(item => item !== key)
            : root.collapsedApps.concat([key])
    }

    Repeater {
        model: root.groups

        delegate: Column {
            id: group
            required property var modelData

            width: root.width
            spacing: 3

            Rectangle {
                id: header
                width: parent.width
                height: 52
                color: headerMouse.containsMouse
                    ? Qt.lighter(Colors.card, 1.08) : Colors.card
                topLeftRadius: Colors.shapeCard
                topRightRadius: Colors.shapeCard
                bottomLeftRadius: group.modelData.collapsed
                    ? Colors.shapeCard : Colors.shapeInner
                bottomRightRadius: bottomLeftRadius

                Behavior on color { ColorAnimation { duration: Colors.animFast } }
                Behavior on bottomLeftRadius {
                    NumberAnimation { duration: Colors.animNormal; easing.type: Easing.OutCubic }
                }

                MouseArea {
                    id: headerMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.toggleGroup(group.modelData.key)
                }

                NotificationAvatar {
                    id: avatar
                    x: 10
                    implicitWidth: 34
                    implicitHeight: 34
                    anchors.verticalCenter: parent.verticalCenter
                    appName: group.modelData.appName
                    appIcon: group.modelData.appIcon
                    urgency: group.modelData.urgency
                    muted: group.modelData.muted
                }

                Column {
                    anchors.left: avatar.right
                    anchors.leftMargin: 11
                    anchors.right: headerActions.left
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter

                    Row {
                        width: parent.width
                        spacing: 7

                        Text {
                            width: Math.min(implicitWidth, parent.width
                                - (badge.visible ? badge.width + parent.spacing : 0))
                            anchors.verticalCenter: parent.verticalCenter
                            text: group.modelData.appName
                            color: Colors.textStrong
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeSm
                            font.weight: Font.DemiBold
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                        }

                        CountBadge {
                            id: badge
                            anchors.verticalCenter: parent.verticalCenter
                            count: group.modelData.items.length
                            visible: count > 1
                        }
                    }

                    Text {
                        width: parent.width
                        visible: text.length > 0
                        text: group.modelData.collapsed
                            ? String(group.modelData.items[0].summary || "")
                            : group.modelData.muted ? "Silenciada" : ""
                        color: Colors.textOnCard
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                    }
                }

                Row {
                    id: headerActions
                    anchors.right: parent.right
                    anchors.rightMargin: 9
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 5

                    ExpressiveButton {
                        implicitHeight: 32
                        onCard: true
                        icon: group.modelData.muted ? "󰂛" : "󰂚"
                        iconPixelSize: 14
                        checked: group.modelData.muted
                        accessibleName: (group.modelData.muted ? "Reactivar " : "Silenciar ")
                            + group.modelData.appName
                        onClicked: Svc.Notifications.toggleMute(group.modelData.appName)
                    }

                    ExpressiveButton {
                        implicitHeight: 32
                        onCard: true
                        icon: group.modelData.collapsed ? "󰅀" : "󰅃"
                        iconPixelSize: 14
                        accessibleName: (group.modelData.collapsed ? "Desplegar " : "Plegar ")
                            + group.modelData.appName
                        onClicked: root.toggleGroup(group.modelData.key)
                    }
                }
            }

            Repeater {
                id: cards
                model: group.modelData.collapsed ? [] : group.modelData.items

                delegate: NotificationCard {
                    required property var modelData
                    required property int index

                    width: group.width
                    notification: modelData
                    compact: root.compact
                    grouped: true
                    topRadius: Colors.shapeInner
                    bottomRadius: index === cards.count - 1
                        ? Colors.shapeCard : Colors.shapeInner
                    onDismissRequested: Svc.Notifications.dismiss(modelData.id)
                }
            }
        }
    }

    Column {
        width: parent.width
        visible: root.allowHistory && root.historyEntries.length > 0
        spacing: 6

        SectionHeader {
            width: parent.width
            title: "Historial"
            count: root.historyEntries.length

            ExpressiveButton {
                visible: root.historyOpen
                implicitHeight: 30
                text: "Vaciar"
                onClicked: Svc.Notifications.clearHistory()
            }

            ExpressiveButton {
                implicitHeight: 30
                icon: root.historyOpen ? "󰅃" : "󰅀"
                accessibleName: root.historyOpen ? "Ocultar historial" : "Mostrar historial"
                onClicked: root.historyOpen = !root.historyOpen
            }
        }

        ListView {
            id: historyList
            visible: root.historyOpen
            width: parent.width
            height: visible ? Math.min(root.compact ? 159 : 218, contentHeight) : 0
            clip: true
            spacing: 3
            boundsBehavior: Flickable.StopAtBounds
            model: root.historyOpen ? root.historyEntries : []

            ScrollBar.vertical: ScrollBar {
                id: scrollBar
                policy: ScrollBar.AsNeeded

                contentItem: Rectangle {
                    implicitWidth: 4
                    radius: 2
                    color: Colors.textMuted
                    opacity: scrollBar.active ? 0.8 : 0
                }
            }

            delegate: Rectangle {
                id: entry
                required property var modelData
                required property int index

                width: historyList.width
                height: 50
                color: Colors.card
                topLeftRadius: index === 0 ? Colors.shapeCard : Colors.shapeInner
                topRightRadius: topLeftRadius
                bottomLeftRadius: index === historyList.count - 1
                    ? Colors.shapeCard : Colors.shapeInner
                bottomRightRadius: bottomLeftRadius

                NotificationAvatar {
                    id: entryAvatar
                    x: 12
                    implicitWidth: 28
                    implicitHeight: 28
                    anchors.verticalCenter: parent.verticalCenter
                    appName: entry.modelData.appName || ""
                    appIcon: entry.modelData.appIcon || ""
                    urgency: Number(entry.modelData.urgency ?? 1)
                }

                Column {
                    anchors.left: entryAvatar.right
                    anchors.leftMargin: 11
                    anchors.right: entryTime.left
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter

                    Text {
                        width: parent.width
                        text: String(entry.modelData.summary
                            || entry.modelData.body || "Sin contenido")
                        color: Colors.textStrong
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                        font.weight: Font.Medium
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                    }

                    Text {
                        width: parent.width
                        text: entry.modelData.appName || "Notificación"
                        color: Colors.textOnCard
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                    }
                }

                Text {
                    id: entryTime
                    anchors.right: parent.right
                    anchors.rightMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                    text: Svc.Notifications.relativeTime(entry.modelData.time)
                    color: Colors.textOnCard
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                }
            }
        }
    }
}
