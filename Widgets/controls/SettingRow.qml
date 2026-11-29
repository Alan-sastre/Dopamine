import QtQuick
import QtQuick.Layouts
import "../../Config"

// Fila de ajuste: título + descripción a la izquierda, control a la derecha.
Item {
    id: root

    property string title: ""
    property string description: ""

    // Los hijos declarados dentro de SettingRow se colocan en `slot`.
    default property alias content: slot.data

    implicitWidth:  460
    implicitHeight: Math.max(54, textColumn.implicitHeight) + 28

    RowLayout {
        anchors.fill: parent
        spacing: 58

        ColumnLayout {
            id: textColumn
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 5

            Text {
                text:           root.title
                color:          Colors.text
                font.family:    Colors.fontUi
                font.pixelSize: Colors.fontSizeMd
                font.weight:    Font.Medium
                Layout.fillWidth: true
            }

            Text {
                text:           root.description
                visible:        text !== ""
                color:          Colors.textMuted
                font.family:    Colors.fontUi
                font.pixelSize: Colors.fontSizeSm
                wrapMode:       Text.WordWrap
                lineHeight:     1.25
                Layout.fillWidth: true
            }
        }

        Item {
            id: slot
            Layout.preferredWidth: 300
            Layout.alignment: Qt.AlignVCenter | Qt.AlignRight
            implicitHeight: 34
        }
    }

    Rectangle {
        anchors {
            left:   parent.left
            right:  parent.right
            bottom: parent.bottom
        }
        height: 1
        color:  Colors.border
        opacity: 0.25
    }
}
