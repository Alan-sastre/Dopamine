import QtQuick
import "../../Config"
import "../../Services" as Svc
import "../controls"

// Actividad de GitHub del último año.
Column {
    id: root

    function levelColor(level) {
        if (level === null || level === undefined) return "transparent"
        if (level <= 0) return Colors.control
        return Qt.tint(Colors.control, Qt.rgba(Colors.accent.r, Colors.accent.g,
            Colors.accent.b, Math.min(1, 0.28 + level * 0.18)))
    }

    readonly property bool hasUser: Svc.Github.user !== ""

    width: parent ? parent.width : 0
    spacing: 12

    EmptyState {
        visible: !root.hasUser
        icon: "󰊤"
        title: "Falta tu usuario de GitHub"
        hint: "Con él se muestran tus contribuciones del último año."
    }

    ExpressiveButton {
        visible: !root.hasUser
        width: parent.width
        implicitHeight: 40
        tone: "accent"
        text: "Elegir usuario"
        onClicked: {
            Svc.UI.settingsPage = "island"
            Svc.UI.showSettings()
        }
    }

    Item {
        visible: root.hasUser
        width: parent.width
        height: totals.height

        Column {
            id: totals
            leftPadding: 4

            Text {
                text: Svc.Github.available ? Svc.Github.totalLabel : "—"
                color: Colors.textStrong
                font.family: Colors.fontUi
                font.pixelSize: 36
                font.weight: Font.DemiBold
                font.features: { "tnum": 1 }
            }

            Text {
                text: Svc.Github.loading && !Svc.Github.available
                    ? "Leyendo el perfil…" : "contribuciones este año"
                color: Colors.textOnCard
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
            }
        }

        Rectangle {
            visible: Svc.Github.user !== ""
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(170, userName.implicitWidth + 26)
            height: 32
            radius: Colors.pill(height)
            color: Colors.card

            Text {
                id: userName
                anchors.centerIn: parent
                width: Math.min(implicitWidth, 144)
                text: "@" + Svc.Github.user
                color: Colors.textStrong
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                font.weight: Font.Medium
                elide: Text.ElideRight
            }
        }
    }

    Rectangle {
        visible: root.hasUser
        width: parent.width
        height: 136
        radius: Colors.shapeCard
        color: Colors.card

        Column {
            visible: Svc.Github.weeks.length > 0
            anchors.centerIn: parent
            spacing: 11

            Row {
                spacing: 3

                Repeater {
                    model: Svc.Github.weeks.slice(-30)

                    delegate: Column {
                        id: week
                        required property var modelData
                        spacing: 3

                        Repeater {
                            model: week.modelData

                            delegate: Rectangle {
                                required property var modelData
                                width: 9
                                height: 9
                                radius: Settings.radius > 0 ? 3 : 0
                                color: root.levelColor(modelData)
                            }
                        }
                    }
                }
            }

            Row {
                spacing: 5

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Menos"
                    color: Colors.textOnCard
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                }

                Repeater {
                    model: 5

                    delegate: Rectangle {
                        required property int index
                        anchors.verticalCenter: parent.verticalCenter
                        width: 9
                        height: 9
                        radius: Settings.radius > 0 ? 3 : 0
                        color: root.levelColor(index)
                    }
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Más"
                    color: Colors.textOnCard
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                }
            }
        }

        Text {
            visible: Svc.Github.weeks.length === 0
            anchors.centerIn: parent
            text: Svc.Github.loading ? "Cargando…"
                : Svc.Github.userUnknown ? "Perfil no encontrado" : "Sin datos"
            color: Colors.textOnCard
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeSm
        }
    }

    Row {
        id: stats
        visible: root.hasUser
        readonly property real tileWidth: (width - spacing * 2) / 3
        width: parent.width
        spacing: 8

        StatTile {
            width: stats.tileWidth
            label: "Racha"
            value: Svc.Github.streak + (Svc.Github.streak === 1 ? " día" : " días")
        }

        StatTile {
            width: stats.tileWidth
            label: "Hoy"
            value: String(Svc.Github.today)
        }

        StatTile {
            width: stats.tileWidth
            label: "Récord"
            value: String(Svc.Github.busiest)
        }
    }

    Text {
        visible: Svc.Github.reason === "network" && !Svc.Github.loading
        width: parent.width
        leftPadding: 4
        text: "No se pudo conectar con GitHub. Se reintentará solo."
        color: Colors.textOnCard
        font.family: Colors.fontUi
        font.pixelSize: Colors.fontSizeXs
        wrapMode: Text.WordWrap
    }
}
