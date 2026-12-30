import QtQuick
import "../../Config"
import "../../Services" as Svc
import "../controls"

// Volumen de la salida activa. En el popover (`compact`) ofrece abrir la isla.
Column {
    id: root

    property bool compact: false

    width: parent ? parent.width : 0
    spacing: 12

    ThickSlider {
        width: parent.width
        implicitHeight: 56
        icon: Svc.Audio.icon
        iconPixelSize: 22
        iconClickable: true
        accessibleName: "Volumen"
        fill: Svc.Audio.muted ? Colors.textMuted : Colors.accent
        enabled: Svc.Audio.ready
        value: Svc.Audio.volume / 100
        valueText: !Svc.Audio.ready ? "Sin audio"
            : Svc.Audio.muted ? "Silenciado" : Svc.Audio.volume + "%"
        onMoved: value => Svc.Audio.setVolume(Math.round(value * 100))
        onIconClicked: Svc.Audio.toggleMute()
    }

    Text {
        width: parent.width
        leftPadding: 4
        text: Svc.Audio.sinkName || "Salida predeterminada"
        color: Colors.textOnCard
        font.family: Colors.fontUi
        font.pixelSize: Colors.fontSizeXs
        elide: Text.ElideRight
    }

    Row {
        width: parent.width
        spacing: 8

        ExpressiveButton {
            width: parent.width - other.width - parent.spacing
            implicitHeight: 40
            checked: Svc.Audio.muted
            enabled: Svc.Audio.ready
            icon: Svc.Audio.muted ? "󰝟" : "󰕾"
            text: Svc.Audio.muted ? "Silenciado" : "Silenciar"
            onClicked: Svc.Audio.toggleMute()
        }

        ExpressiveButton {
            id: other
            implicitHeight: 40
            icon: root.compact ? "󰏌" : "󰒓"
            accessibleName: root.compact ? "Abrir en la isla" : "Ajustes"
            onClicked: {
                if (root.compact) Svc.UI.openIsland("volume")
                else Svc.UI.showSettings()
            }
        }
    }

    SoundList {}
}
