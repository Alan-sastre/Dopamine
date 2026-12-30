import QtQuick
import "../../Config"
import "../../Services" as Svc
import "../controls"

// Estado de la batería.
Column {
    id: root

    width: parent ? parent.width : 0
    spacing: 12

    EmptyState {
        visible: !Svc.SystemInfo.hasBattery
        icon: "󰚥"
        title: "Conectado a la corriente"
        hint: "No hay batería en este equipo."
    }

    ThickSlider {
        visible: Svc.SystemInfo.hasBattery
        width: parent.width
        implicitHeight: 56
        interactive: false
        icon: Svc.SystemInfo.batteryIcon
        iconPixelSize: 22
        accessibleName: "Nivel de batería"
        fill: Svc.SystemInfo.batteryPercent <= 15 && !Svc.SystemInfo.batteryCharging
            ? Colors.red : Colors.accent
        value: Svc.SystemInfo.batteryPercent / 100
        valueText: Math.round(Svc.SystemInfo.batteryPercent) + "%"
    }

    Text {
        visible: Svc.SystemInfo.hasBattery
        width: parent.width
        leftPadding: 4
        text: Svc.SystemInfo.batteryCharging ? "Cargando"
            : Svc.SystemInfo.batteryFull ? "Carga completa" : "Usando batería"
        color: Colors.textOnCard
        font.family: Colors.fontUi
        font.pixelSize: Colors.fontSizeXs
    }
}
