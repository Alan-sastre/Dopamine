import QtQuick
import "../../Config"

// Texto de ayuda entre tarjetas de ajustes.
Text {
    width: parent ? parent.width : 0
    color: Colors.textOnCard
    font.family: Colors.fontUi
    font.pixelSize: Colors.fontSizeXs
    wrapMode: Text.WordWrap
    lineHeight: 1.2
    leftPadding: 4
    rightPadding: 4
    topPadding: 4
    bottomPadding: 8
}
