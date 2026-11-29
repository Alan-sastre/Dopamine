import QtQuick
import "../../Config"

// Sección izquierda — módulos cuyo lado es "left".
Item {
    id: root

    property var screen: null
    property var barWindow: null

    implicitWidth:  moduleRow.implicitWidth
    implicitHeight: Colors.barHeight

    Row {
        id: moduleRow
        anchors.verticalCenter: parent.verticalCenter
        spacing: Colors.spacingSm

        Repeater {
            model: Settings.modulesFor("left")

            delegate: BarModule {
                required property var modelData
                moduleId: modelData
                screen: root.screen
                barWindow: root.barWindow
            }
        }
    }
}
