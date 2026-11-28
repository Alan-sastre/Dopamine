pragma Singleton
import QtQuick

// Compatibilidad: el estado real vive en Services/UI.qml.
QtObject {
    readonly property bool open: UI.launcherOpen

    function toggle(): void { UI.toggleLauncher() }
    function show(): void { UI.showLauncher() }
    function close(): void { UI.closeLauncher() }
}
