import QtQuick
import "../../Config"

// Sección derecha — módulos cuyo lado es "right".
Item {
    id: root

    property var screen: null
    property var barWindow: null

    implicitWidth:  moduleRow.implicitWidth
    implicitHeight: Colors.barHeight

    Row {
        id: moduleRow
        anchors.verticalCenter: parent.verticalCenter
        spacing: Colors.spacingXs

        RecordingChip {}

        Repeater {
            model: Settings.modulesFor("right")

            delegate: BarModule {
                required property var modelData
                moduleId: modelData
                screen: root.screen
                barWindow: root.barWindow
            }
        }
    }
}
