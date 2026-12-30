import QtQuick
import "../../Config"
import "../../Services" as Svc

// Clima: activarlo, elegir la ciudad y las unidades.
Column {
    id: root

    width: parent ? parent.width : 0
    spacing: 3

    SectionTitle { text: "Clima" }

    SettingRow {
        title: "Clima en la isla"
        description: "Consulta Open-Meteo por internet con la ciudad que elijas."

        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            accessibleName: "Clima en la isla"
            checked: Settings.weatherEnabled
            onToggled: value => {
                Settings.weatherEnabled = value
                Svc.Weather.forgetSearch()
            }
        }
    }

    SettingsCard {
        visible: Settings.weatherEnabled
        implicitHeight: city.implicitHeight + 32
        height: implicitHeight

        Column {
            id: city
            x: 18
            y: 16
            width: parent.width - 36
            spacing: 10

            Text {
                width: parent.width
                text: Settings.weatherCity !== "" ? "Ciudad: " + Settings.weatherCity
                    : "Busca tu ciudad"
                color: Colors.textStrong
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeMd
                font.weight: Font.Medium
                textFormat: Text.PlainText
                elide: Text.ElideRight
            }

            TextBox {
                id: field
                width: parent.width
                color: Colors.control
                icon: "󰍉"
                placeholder: "Nombre de la ciudad y Enter"
                onAccepted: Svc.Weather.search(text)
                onEscaped: {
                    if (text === "" && Svc.Weather.places.length === 0) {
                        Svc.UI.closeSettings()
                        return
                    }
                    text = ""
                    Svc.Weather.forgetSearch()
                }
            }

            Text {
                width: parent.width
                visible: text !== ""
                text: Svc.Weather.searching ? "Buscando…" : Svc.Weather.searchMessage
                color: Colors.textOnCard
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                wrapMode: Text.WordWrap
            }

            Column {
                visible: Svc.Weather.places.length > 0
                width: parent.width
                spacing: 3

                Repeater {
                    model: Svc.Weather.places

                    delegate: GroupRow {
                        id: match
                        required property var modelData
                        required property int index

                        implicitHeight: 42
                        onCard: true
                        first: index === 0
                        last: index === Svc.Weather.places.length - 1
                        accessibleName: modelData.name + ", " + modelData.area
                        onClicked: {
                            field.text = ""
                            field.focusInput()
                            Svc.Weather.choose(modelData)
                        }

                        Text {
                            id: name
                            width: Math.min(implicitWidth, parent.width * 0.5)
                            anchors.verticalCenter: parent.verticalCenter
                            text: match.modelData.name
                            color: match.ink
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeXs
                            font.weight: Font.DemiBold
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                        }

                        Text {
                            anchors.left: name.right
                            anchors.leftMargin: 10
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            text: match.modelData.area
                            color: match.softInk
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeXs
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                        }
                    }
                }
            }
        }
    }

    SettingRow {
        visible: Settings.weatherEnabled
        title: "Unidades de temperatura"

        Segmented {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            options: [{ value: "c", label: "°C" }, { value: "f", label: "°F" }]
            current: Settings.weatherFahrenheit ? "f" : "c"
            onSelected: value => Settings.weatherFahrenheit = value === "f"
        }
    }

    SettingsNote { text: "Se envían el nombre que buscas y, después, sus coordenadas redondeadas a unos 11 km. Al desactivarlo no se consulta nada y se borra el último resultado." }
}
