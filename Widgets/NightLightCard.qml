import QtQuick
import "../Config"
import "../Services" as Svc
import "controls"

// Calidez y horario de la luz nocturna, dentro de los controles rápidos.
Rectangle {
    id: root

    implicitHeight: content.implicitHeight + 24
    height: implicitHeight
    radius: Colors.shapeCard
    color: Colors.card

    component Label: Text {
        anchors.verticalCenter: parent.verticalCenter
        color: Colors.textStrong
        font.family: Colors.fontUi
        font.pixelSize: Colors.fontSizeSm
    }

    Column {
        id: content
        x: 14
        y: 12
        width: parent.width - 28
        spacing: 10

        // Hacia la derecha, más cálida.
        ThickSlider {
            readonly property int range: Svc.NightLight.coolest - Svc.NightLight.warmest

            width: parent.width
            icon: "󰔏"
            track: Colors.control
            value: (Svc.NightLight.coolest - Svc.NightLight.temperature) / range
            valueText: Svc.NightLight.temperature + " K"
            accessibleName: "Calidez"
            onMoved: value => Svc.NightLight.setTemperature(Svc.NightLight.coolest - value * range)
        }

        Item {
            width: parent.width
            height: 30

            Label { text: "Horario" }

            Toggle {
                anchors.right: parent.right
                accessibleName: "Horario de la luz nocturna"
                checked: Svc.NightLight.scheduled
                onToggled: value => Svc.NightLight.setScheduled(value)
            }
        }

        Repeater {
            model: Svc.NightLight.scheduled ? ["start", "end"] : []

            delegate: Item {
                id: row
                required property string modelData
                readonly property bool start: modelData === "start"
                readonly property int minutes: start ? Settings.nightLightStart
                    : Settings.nightLightEnd

                width: content.width
                height: 30

                Label { text: row.start ? "Se enciende" : "Se apaga" }

                // En medias horas; al pasar de medianoche da la vuelta.
                Stepper {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    accessibleName: row.start ? "la hora de encendido" : "la hora de apagado"
                    from: -1
                    to: 48
                    value: Math.round(row.minutes / 30)
                    text: Svc.NightLight.timeText(row.minutes)
                    onMoved: value => row.start
                        ? Svc.NightLight.setWindow(value * 30, Settings.nightLightEnd)
                        : Svc.NightLight.setWindow(Settings.nightLightStart, value * 30)
                }
            }
        }
    }
}
