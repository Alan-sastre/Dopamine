import QtQuick
import "../../Config"
import "../../Services" as Svc
import "../controls"

// Clima: ahora, las próximas horas y los días siguientes.
Column {
    id: root

    readonly property var now: Svc.Weather.available ? Svc.Weather.report.now : null
    readonly property var today: Svc.Weather.days.length > 0 ? Svc.Weather.days[0] : null
    readonly property var nextDays: Svc.Weather.days.slice(1, 4)

    component Label: Text {
        color: Colors.textStrong
        font.family: Colors.fontUi
        font.pixelSize: Colors.fontSizeXs
        font.features: { "tnum": 1 }
        textFormat: Text.PlainText
        elide: Text.ElideRight
    }

    component Glyph: Text {
        color: Colors.accent
        font.family: Colors.iconFont
        font.pixelSize: 20
        horizontalAlignment: Text.AlignHCenter
    }

    width: parent ? parent.width : 0
    spacing: 12

    // ── Sin nada que enseñar ────────────────────────────────────
    EmptyState {
        visible: !Svc.Weather.available
        icon: "󰖐"
        title: !Settings.weatherEnabled ? "El clima está desactivado"
            : Settings.weatherCity === "" ? "Elige tu ciudad"
            : Svc.Weather.loading ? "Consultando…" : "Sin datos recientes"
        hint: !Svc.Weather.enabled ? "Se configura en Ajustes, en la página Isla."
            : Svc.Weather.loading ? "" : Svc.Weather.problem
    }

    ExpressiveButton {
        visible: !Svc.Weather.enabled
        anchors.horizontalCenter: parent.horizontalCenter
        icon: "󰒓"
        text: "Abrir ajustes"
        onClicked: {
            Svc.UI.settingsPage = "island"
            Svc.UI.showSettings()
        }
    }

    // ── Ahora ───────────────────────────────────────────────────
    Item {
        visible: root.now !== null
        width: parent.width
        height: headline.height

        Glyph {
            id: glyph
            x: 4
            width: 48
            anchors.verticalCenter: parent.verticalCenter
            text: Svc.Weather.icon
            font.pixelSize: 42
        }

        Text {
            id: temperature
            anchors.left: glyph.right
            anchors.leftMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            text: Svc.Weather.temperature
            color: Colors.textStrong
            font.family: Colors.fontUi
            font.pixelSize: 40
            font.weight: Font.DemiBold
            font.features: { "tnum": 1 }
        }

        Column {
            id: headline
            anchors.left: temperature.right
            anchors.leftMargin: 14
            anchors.right: parent.right
            spacing: 2
            topPadding: 6
            bottomPadding: 6

            Label {
                width: parent.width
                text: Svc.Weather.condition
                font.pixelSize: Colors.fontSizeMd
                font.weight: Font.DemiBold
            }

            Label {
                width: parent.width
                text: Settings.weatherCity
                color: Colors.textOnCard
            }

            Label {
                width: parent.width
                visible: root.now !== null && root.now.feels !== null
                text: visible ? "Sensación de " + Svc.Weather.degrees(root.now.feels) : ""
                color: Colors.textOnCard
            }
        }
    }

    Row {
        id: stats
        readonly property real tileWidth: (width - spacing * 2) / 3

        visible: root.now !== null
        width: parent.width
        spacing: 8

        StatTile {
            width: stats.tileWidth
            label: "Lluvia hoy"
            value: root.today && root.today.rain !== null ? root.today.rain + " %" : "—"
        }

        StatTile {
            width: stats.tileWidth
            label: "Viento"
            value: root.now && root.now.wind !== null
                ? Math.round(root.now.wind) + " km/h" : "—"
        }

        StatTile {
            width: stats.tileWidth
            label: "Humedad"
            value: root.now && root.now.humidity !== null ? root.now.humidity + " %" : "—"
        }
    }

    // ── Próximas horas ──────────────────────────────────────────
    Rectangle {
        visible: Svc.Weather.hours.length > 0
        width: parent.width
        height: hours.height + 24
        radius: Colors.shapeCard
        color: Colors.card

        Row {
            id: hours
            x: 8
            y: 12
            width: parent.width - 16

            Repeater {
                model: Svc.Weather.hours

                delegate: Column {
                    id: hour
                    required property var modelData

                    width: hours.width / Svc.Weather.hours.length
                    spacing: 6

                    Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: Svc.Weather.hourText(hour.modelData.time)
                        color: Colors.textOnCard
                    }

                    Glyph {
                        width: parent.width
                        text: Svc.Weather.iconFor(hour.modelData.code, hour.modelData.day !== 0)
                    }

                    Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: Svc.Weather.degrees(hour.modelData.temperature)
                        font.weight: Font.DemiBold
                    }
                }
            }
        }
    }

    // ── Próximos días ───────────────────────────────────────────
    Column {
        visible: root.nextDays.length > 0
        width: parent.width
        spacing: 3

        Repeater {
            model: root.nextDays

            delegate: GroupRow {
                id: day
                required property var modelData
                required property int index

                implicitHeight: 42
                interactive: false
                first: index === 0
                last: index === root.nextDays.length - 1

                Label {
                    anchors.left: parent.left
                    anchors.right: dayGlyph.left
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: Svc.Weather.dayText(day.modelData.time)
                }

                Glyph {
                    id: dayGlyph
                    x: parent.width * 0.4
                    width: 24
                    anchors.verticalCenter: parent.verticalCenter
                    text: Svc.Weather.iconFor(day.modelData.code, true)
                    font.pixelSize: 18
                }

                Label {
                    anchors.left: dayGlyph.right
                    anchors.leftMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: day.modelData.rain !== null ? day.modelData.rain + " %" : ""
                    color: Colors.textOnCard
                }

                Label {
                    anchors.right: parent.right
                    anchors.rightMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    text: Svc.Weather.degrees(day.modelData.max) + " / "
                        + Svc.Weather.degrees(day.modelData.min)
                    font.weight: Font.DemiBold
                }
            }
        }
    }

    // ── Origen ──────────────────────────────────────────────────
    Item {
        visible: Svc.Weather.enabled
        width: parent.width
        height: Math.max(source.implicitHeight, reload.height)

        Label {
            id: source
            anchors.left: parent.left
            anchors.leftMargin: 4
            anchors.right: reload.left
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            text: Svc.Weather.available && Svc.Weather.problem !== "" && !Svc.Weather.loading
                ? Svc.Weather.problem + " Datos de " + Svc.Weather.ageText + "."
                : "Open-Meteo" + (Svc.Weather.ageText !== "" ? " · " + Svc.Weather.ageText : "")
            color: Colors.textOnCard
            wrapMode: Text.WordWrap
            maximumLineCount: 2
        }

        ExpressiveButton {
            id: reload
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            implicitHeight: 32
            icon: "󰑐"
            busy: Svc.Weather.loading
            accessibleName: "Actualizar el clima"
            onClicked: Svc.Weather.refresh()
        }
    }
}
