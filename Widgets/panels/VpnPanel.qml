import QtQuick
import "../../Config"
import "../../Services" as Svc
import "../controls"

// Estado de la VPN.
Column {
    id: root

    width: parent ? parent.width : 0
    spacing: 12

    Rectangle {
        width: parent.width
        height: 72
        radius: Svc.Vpn.connected ? Colors.shapeActive : Colors.shapeCard
        color: Svc.Vpn.connected ? Colors.accent : Colors.card

        readonly property color ink: Svc.Vpn.connected
            ? Colors.inkOn(Colors.accent) : Colors.textStrong

        Text {
            id: glyph
            x: 18
            width: 26
            anchors.verticalCenter: parent.verticalCenter
            text: "󰖂"
            color: parent.ink
            font.family: Colors.iconFont
            font.pixelSize: 24
        }

        Column {
            anchors.left: glyph.right
            anchors.leftMargin: 14
            anchors.right: parent.right
            anchors.rightMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            Text {
                width: parent.width
                text: Svc.Vpn.connected ? "VPN conectada" : "Sin VPN activa"
                color: glyph.color
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeSm
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }

            Text {
                width: parent.width
                text: Svc.Vpn.connected ? Svc.Vpn.vpnName + " · " + Svc.Vpn.vpnType
                    : "No hay ningún túnel activo"
                color: Svc.Vpn.connected ? glyph.color : Colors.textOnCard
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                elide: Text.ElideRight
            }
        }
    }

    StatTile {
        width: parent.width
        icon: "󰩟"
        label: Svc.Vpn.connected ? "IP de la VPN" : "IP local"
        value: Svc.Vpn.connected ? (Svc.Vpn.ip || "Sin dirección")
            : (Svc.Vpn.localIp || "Sin conexión")
    }

    ExpressiveButton {
        width: parent.width
        implicitHeight: 40
        icon: "󰑐"
        text: "Actualizar"
        busy: Svc.Vpn.loading
        onClicked: Svc.Vpn.refresh()
    }
}
