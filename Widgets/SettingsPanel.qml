import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import "../Config"
import "../Services" as Svc

// Panel de personalización — overlay a pantalla completa sobre el monitor
// enfocado. Se abre desde el engranaje de la barra o por IPC.
PanelWindow {
    id: root

    readonly property string page: Svc.UI.settingsPage

    readonly property var focusedScreen: {
        const fm = Hyprland.focusedMonitor
        if (fm)
            for (const s of Quickshell.screens)
                if (Hyprland.monitorFor(s) === fm) return s
        return Quickshell.screens.length > 0 ? Quickshell.screens[0] : null
    }

    readonly property var tabs: [
        { id: "appearance", label: "Apariencia", icon: "󰏘" },
        { id: "bar",        label: "Barra",      icon: "󰍜" },
        { id: "modules",    label: "Módulos",    icon: "󰕰" },
        { id: "island",     label: "Isla",       icon: "󰕰" },
        { id: "launcher",   label: "Launcher",   icon: "󰀻" },
        { id: "advanced",   label: "Avanzado",   icon: "󰒓" }
    ]

    readonly property string pageSource: root.page === "appearance" ? "settings/AppearancePage.qml"
        : root.page === "bar" ? "settings/BarPage.qml"
        : root.page === "modules" ? "settings/ModulesPage.qml"
        : root.page === "island" ? "settings/IslandPage.qml"
        : root.page === "launcher" ? "settings/LauncherPage.qml"
        : "settings/AdvancedPage.qml"

    readonly property string pageTitle: root.page === "appearance" ? "Apariencia"
        : root.page === "bar" ? "Barra"
        : root.page === "modules" ? "Módulos"
        : root.page === "island" ? "Isla"
        : root.page === "launcher" ? "Launcher"
        : "Avanzado"

    readonly property string pageSubtitle: root.page === "appearance"
            ? "Temas, tipografía, movimiento, reloj y opacidad. Todo se aplica al instante."
        : root.page === "bar"
            ? "Forma, posición, dimensiones y comportamiento de los módulos."
        : root.page === "modules"
            ? "Elige qué elementos quieres ver en la barra."
        : root.page === "island"
            ? "Contenido de la isla central, reproductor y notificaciones."
        : root.page === "launcher"
            ? "Tamaño y comportamiento de la búsqueda de aplicaciones."
        : "Archivo de configuración, restablecimiento y versión."

    screen: root.focusedScreen

    anchors {
        top:    true
        bottom: true
        left:   true
        right:  true
    }

    color:         "transparent"
    visible:       Svc.UI.settingsOpen
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer:          WlrLayer.Overlay
    WlrLayershell.keyboardFocus:  WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace:      "dopamine-settings"

    onVisibleChanged: {
        if (root.visible)
            focusScope.forceActiveFocus()
    }

    // Foco para Escape y teclado
    Item {
        id: focusScope
        anchors.fill: parent
        focus: true

        Keys.onEscapePressed: Svc.UI.closeSettings()
    }

    // ── Fondo y cierre ───────────────────────────────────────────
    Rectangle {
        anchors.fill: parent
        color: Colors.overlayDim

        MouseArea {
            anchors.fill: parent
            onClicked: Svc.UI.closeSettings()
        }
    }

    // ── Panel ────────────────────────────────────────────────────
    Rectangle {
        id: panel

        width:  Math.min(1040, parent.width  - 72)
        height: Math.min(760, parent.height - 72)

        anchors.centerIn: parent
        radius:       Colors.radiusLg
        color:        Colors.panelSurface
        border.width: 1
        border.color: Colors.border
        clip:         true

        // Absorber clicks dentro del panel
        MouseArea { anchors.fill: parent }

        Row {
            anchors.fill: parent
            spacing: 0

            // ── Barra lateral ────────────────────────────────────
            Rectangle {
                id: sidebar
                width:  238
                height: parent.height
                color:  Colors.bgAlt

                Column {
                    id: nav
                    anchors {
                        top:   parent.top
                        left:  parent.left
                        right: parent.right
                        margins: 22
                    }
                    spacing: 6

                    Row {
                        width:  parent.width
                        height: 26
                        spacing: 9

                        Rectangle {
                            width:  8
                            height: 8
                            radius: 4
                            color:  Colors.accent
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            text:           "DOPAMINE"
                            color:          Colors.text
                            font.family:    Colors.fontUi
                            font.pixelSize: Colors.fontSizeMd
                            font.weight:    Font.Bold
                            font.letterSpacing: 1.6
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    Text {
                        text:           "Personalización"
                        color:          Colors.textMuted
                        font.family:    Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                    }

                    Text {
                        text:           "v" + Settings.version
                        color:          Colors.textSubtle
                        font.family:    Colors.fontFamily
                        font.pixelSize: Colors.fontSizeXs
                    }

                    Item { width: 1; height: 14 }

                    Repeater {
                        model: root.tabs

                        delegate: Rectangle {
                            required property var modelData

                            width:  nav.width
                            height: 42
                            radius: Colors.radiusSm
                            color: root.page === modelData.id
                                ? Colors.overlay
                                : tabMouse.containsMouse ? Colors.surface : "transparent"

                            Behavior on color { ColorAnimation { duration: Colors.animFast } }

                            Row {
                                anchors {
                                    fill:        parent
                                    leftMargin:  10
                                    rightMargin: 10
                                }
                                spacing: 10

                                Text {
                                    text:           modelData.icon
                                    color:          root.page === modelData.id ? Colors.accent : Colors.textMuted
                                    font.family:    Colors.iconFont
                                    font.pixelSize: 15
                                    anchors.verticalCenter: parent.verticalCenter
                                }

                                Text {
                                    text:           modelData.label
                                    color:          root.page === modelData.id ? Colors.text : Colors.textMuted
                                    font.family:    Colors.fontUi
                                    font.pixelSize: Colors.fontSizeSm
                                    font.weight:    root.page === modelData.id ? Font.Medium : Font.Normal
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }

                            MouseArea {
                                id: tabMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Svc.UI.settingsPage = modelData.id
                            }
                        }
                    }
                }

                Rectangle {
                    id: closeButton
                    anchors {
                        left:   parent.left
                        right:  parent.right
                        bottom: parent.bottom
                        margins: 22
                    }
                    height: 40
                    radius: Colors.radiusSm
                    color:  closeMouse.containsMouse ? Colors.surface : "transparent"

                    Behavior on color { ColorAnimation { duration: Colors.animFast } }

                    Row {
                        anchors.centerIn: parent
                        spacing: 8

                        Text {
                            text:           "󰅖"
                            color:          closeMouse.containsMouse ? Colors.red : Colors.textMuted
                            font.family:    Colors.iconFont
                            font.pixelSize: 14
                        }

                        Text {
                            text:           "Cerrar"
                            color:          closeMouse.containsMouse ? Colors.text : Colors.textMuted
                            font.family:    Colors.fontUi
                            font.pixelSize: Colors.fontSizeSm
                        }
                    }

                    MouseArea {
                        id: closeMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Svc.UI.closeSettings()
                    }
                }
            }

            // ── Contenido ────────────────────────────────────────
            Item {
                id: content
                width:  panel.width - sidebar.width
                height: panel.height

                Column {
                    id: header
                    anchors {
                        top:   parent.top
                        left:  parent.left
                        right: parent.right
                        margins: 32
                    }
                    height: implicitHeight
                    spacing: 4

                    Text {
                        width: parent.width
                        text:  root.pageTitle
                        color: Colors.text
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXxl
                        font.weight: Font.Bold
                    }

                    Text {
                        width: parent.width
                        text:  root.pageSubtitle
                        color: Colors.textMuted
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeSm
                        wrapMode: Text.WordWrap
                    }
                }

                Flickable {
                    id: flick
                    anchors {
                        top:    header.bottom
                        left:   parent.left
                        right:  parent.right
                        bottom: parent.bottom
                        topMargin:    24
                        leftMargin:   32
                        rightMargin:  32
                        bottomMargin: 28
                    }
                    contentWidth: width
                    contentHeight: pageLoader.implicitHeight + 4
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    Loader {
                        id: pageLoader
                        width: flick.width
                        source: root.pageSource
                    }

                }

                // Indicador de scroll: deja claro que hay más ajustes
                // debajo cuando la página no cabe completa.
                Rectangle {
                    parent:  content
                    visible: flick.contentHeight > flick.height
                    width:   4
                    height:  Math.max(28, flick.visibleArea.heightRatio * flick.height)
                    radius:  2
                    color:   Colors.textSubtle
                    opacity: 0.7
                    x:       flick.x + flick.width - 8
                    y:       flick.y + flick.visibleArea.yPosition * flick.height
                }
            }
        }
    }
}
