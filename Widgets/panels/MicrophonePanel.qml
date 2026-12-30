import QtQuick
import "../../Config"
import "../../Services" as Svc
import "../controls"

// Volumen y silencio del micrófono, y quién lo usa.
Column {
    id: root

    width: parent ? parent.width : 0
    spacing: 12

    ThickSlider {
        width: parent.width
        implicitHeight: 56
        icon: Svc.Microphone.icon
        iconPixelSize: 22
        iconClickable: true
        accessibleName: "Volumen del micrófono"
        fill: Svc.Microphone.muted ? Colors.textMuted : Colors.accent
        enabled: Svc.Microphone.ready
        value: Svc.Microphone.volume / 100
        valueText: !Svc.Microphone.ready ? "Sin micrófono"
            : Svc.Microphone.muted ? "Silenciado" : Svc.Microphone.volume + "%"
        onMoved: value => Svc.Microphone.setVolume(Math.round(value * 100))
        onIconClicked: Svc.Microphone.toggleMute()
    }

    Column {
        width: parent.width
        spacing: 2

        Text {
            width: parent.width
            leftPadding: 4
            text: Svc.Microphone.name || "No hay ningún micrófono"
            color: Colors.textOnCard
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeXs
            textFormat: Text.PlainText
            elide: Text.ElideRight
        }

        Text {
            width: parent.width
            leftPadding: 4
            text: Svc.Microphone.inUse
                ? "En uso por " + Svc.Microphone.apps.join(", ") : "Nadie lo está usando"
            color: Svc.Microphone.inUse ? Colors.textStrong : Colors.textOnCard
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeXs
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
            maximumLineCount: 3
            elide: Text.ElideRight
        }
    }

    ExpressiveButton {
        width: parent.width
        implicitHeight: 40
        checked: Svc.Microphone.muted
        enabled: Svc.Microphone.ready
        icon: Svc.Microphone.muted ? "󰍭" : "󰍬"
        text: Svc.Microphone.muted ? "Activar micrófono" : "Silenciar micrófono"
        onClicked: Svc.Microphone.toggleMute()
    }
}
