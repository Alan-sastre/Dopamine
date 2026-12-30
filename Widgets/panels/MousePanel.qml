import QtQuick
import "../../Config"
import "../../Services" as Svc
import "../controls"

// Batería del ratón.
Column {
    id: root

    width: parent ? parent.width : 0
    spacing: 12

    EmptyState {
        visible: !Svc.Mouse.known
        icon: "󰍽"
        title: Svc.Mouse.present ? "Sin datos todavía" : "Ratón no encontrado"
        hint: Svc.Mouse.present ? Svc.Mouse.status : "Conecta el receptor o el cable."
    }

    ThickSlider {
        visible: Svc.Mouse.known
        width: parent.width
        implicitHeight: 56
        interactive: false
        icon: Svc.Mouse.charging ? "󰂄" : "󰍽"
        iconPixelSize: 22
        accessibleName: "Batería del ratón"
        fill: Svc.Mouse.low ? Colors.red : Colors.accent
        value: Svc.Mouse.percent / 100
    }

    // La cifra va fuera: cerca del 90 % el tirador la partiría.
    Item {
        visible: Svc.Mouse.known
        width: parent.width
        height: figure.height

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 4
            anchors.right: figure.left
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            text: Svc.Mouse.status
            color: Colors.textOnCard
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeXs
            wrapMode: Text.WordWrap
        }

        Text {
            id: figure
            anchors.right: parent.right
            anchors.rightMargin: 4
            text: Svc.Mouse.label
            color: Svc.Mouse.low ? Colors.red : Colors.textStrong
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeLg
            font.weight: Font.DemiBold
            font.features: { "tnum": 1 }
        }
    }
}
