import QtQuick
import "../../Config"

// Fila de ajuste: título + descripción a la izquierda, control a la derecha.
SettingsCard {
    id: root

    property string title: ""
    property string description: ""

    // Los hijos declarados dentro de SettingRow se colocan en `slot`.
    default property alias content: slot.data

    implicitHeight: Math.max(64, textColumn.implicitHeight + 28)
    height: implicitHeight

    Column {
        id: textColumn
        anchors.left: parent.left
        anchors.leftMargin: 18
        anchors.right: slot.left
        anchors.rightMargin: 24
        anchors.verticalCenter: parent.verticalCenter
        spacing: 3

        Text {
            width: parent.width
            text: root.title
            color: Colors.textStrong
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeMd
            font.weight: Font.Medium
            wrapMode: Text.WordWrap
        }

        Text {
            width: parent.width
            visible: text !== ""
            text: root.description
            color: Colors.textOnCard
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeXs
            wrapMode: Text.WordWrap
            lineHeight: 1.15
        }
    }

    Item {
        id: slot
        // Los controles anchos (sliders) ocupan 280; el resto, lo suyo.
        width: {
            const control = children.length > 0 ? children[0] : null
            return control && control.stretchInRow === true ? 280
                : control ? control.implicitWidth : 0
        }
        height: 34
        anchors.right: parent.right
        anchors.rightMargin: 18
        anchors.verticalCenter: parent.verticalCenter
    }
}
