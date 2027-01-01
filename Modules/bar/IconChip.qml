import QtQuick
import "../../Config"

// Chip con un icono y, si hace falta, una cifra.
BarChip {
    id: iconChip

    property string icon: ""
    property string text: ""
    property bool highlighted: false

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: iconChip.icon
        color: iconChip.active ? iconChip.ink
            : iconChip.highlighted ? Colors.barAccent : iconChip.ink
        font.family: Colors.iconFont
        font.pixelSize: Colors.iconSize
    }

    Text {
        visible: text.length > 0
        anchors.verticalCenter: parent.verticalCenter
        text: iconChip.text
        color: iconChip.ink
        font.family: Colors.fontUi
        font.pixelSize: Colors.fontSizeXs
        font.features: { "tnum": 1 }
    }
}
