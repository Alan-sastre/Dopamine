import QtQuick
import "../../Config"

// Botón de icono sin fondo, para acciones dentro de un chip pequeño.
Text {
    id: mini
    property string icon: ""
    property string label: ""
    property color hoverColor: Colors.accent
    signal clicked()

    width: 20
    horizontalAlignment: Text.AlignHCenter
    text: mini.icon
    color: miniPointer.containsMouse ? mini.hoverColor : Colors.textOnControl
    font.family: Colors.iconFont
    font.pixelSize: 13

    Accessible.role: Accessible.Button
    Accessible.name: mini.label
    Accessible.onPressAction: mini.clicked()

    MouseArea {
        id: miniPointer
        anchors.fill: parent
        anchors.topMargin: -8
        anchors.bottomMargin: -8
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: mini.clicked()
    }
}
