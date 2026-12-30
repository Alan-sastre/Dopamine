import QtQuick
import Quickshell.Widgets
import "../../Config"

// Miniatura de una imagen guardada. Se reduce al cargarla, sin copias en
// disco; si no se puede leer queda un icono.
ClippingRectangle {
    id: root

    property alias source: picture.source

    implicitWidth: 64
    implicitHeight: 40
    radius: Colors.shapeInner
    color: Colors.control

    Text {
        anchors.centerIn: parent
        visible: picture.status !== Image.Ready
        text: picture.status === Image.Error ? "󰋮" : "󰋩"
        color: Colors.textOnControl
        font.family: Colors.iconFont
        font.pixelSize: 16
    }

    Image {
        id: picture
        anchors.fill: parent
        asynchronous: true
        autoTransform: true
        fillMode: Image.PreserveAspectCrop
        sourceSize: Qt.size(root.implicitWidth * 2, root.implicitHeight * 2)
    }
}
