import QtQuick
import Quickshell.Widgets
import "../Config"
import "../Services" as Svc

// Carátula de MPRIS con reintento: si la URL local falla (Firefox a veces
// deja un archivo temporal que ya no existe), intenta la miniatura de
// YouTube extraída de la URL del track.
Item {
    id: root

    property int radius: 8
    property string fallbackIcon: "󰝚"
    property int iconSize: 22
    property color background: Colors.surface
    property string currentSource: ""

    readonly property bool ready: image.status === Image.Ready
    readonly property string fallback: Svc.Media.fallbackArtUrl

    function reload() {
        root.currentSource = Svc.Media.artUrl !== ""
            ? Svc.Media.artUrl
            : Svc.Media.fallbackArtUrl
    }

    Component.onCompleted: reload()

    Connections {
        target: Svc.Media
        function onArtUrlChanged() { root.reload() }
        function onFallbackArtUrlChanged() { root.reload() }
    }

    ClippingRectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.background

        Image {
            id: image
            anchors.fill: parent
            source: root.currentSource
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: false
            sourceSize.width: Math.max(1, width)
            sourceSize.height: Math.max(1, height)
            visible: status === Image.Ready

            onStatusChanged: {
                if (status === Image.Error && root.fallback !== ""
                        && root.currentSource !== root.fallback) {
                    root.currentSource = root.fallback
                }
            }
        }

        Text {
            anchors.centerIn: parent
            visible: !root.ready
            text: root.fallbackIcon
            color: Colors.textOnCard
            font.family: Colors.iconFont
            font.pixelSize: root.iconSize
        }
    }
}
