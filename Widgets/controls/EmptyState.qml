import QtQuick
import "../../Config"

// Estado vacío: icono en círculo, título y una pista opcional.
Column {
    id: root

    property string icon: ""
    property string title: ""
    property string hint: ""

    width: parent ? parent.width : 0
    topPadding: 14
    bottomPadding: 14
    spacing: 9

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        width: 56
        height: 56
        radius: Colors.pill(height)
        color: Colors.card

        Text {
            anchors.centerIn: parent
            text: root.icon
            color: Colors.accent
            font.family: Colors.iconFont
            font.pixelSize: 26
        }
    }

    Text {
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        text: root.title
        color: Colors.textStrong
        font.family: Colors.fontUi
        font.pixelSize: Colors.fontSizeMd
        font.weight: Font.DemiBold
        wrapMode: Text.WordWrap
    }

    Text {
        visible: root.hint !== ""
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        text: root.hint
        color: Colors.textOnCard
        font.family: Colors.fontUi
        font.pixelSize: Colors.fontSizeXs
        wrapMode: Text.WordWrap
    }
}
