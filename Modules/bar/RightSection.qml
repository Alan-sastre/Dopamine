import QtQuick
import "../../Config"

// Sección derecha — módulos cuyo lado es "right".
Item {
    id: root

    property var screen: null
    property var barWindow: null
    readonly property alias modules: moduleRepeater

    implicitWidth:  moduleRow.implicitWidth
    implicitHeight: Colors.barHeight

    Row {
        id: moduleRow
        anchors.verticalCenter: parent.verticalCenter
        spacing: Colors.spacingXs

        RecordingChip {}

        Repeater {
            id: moduleRepeater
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
