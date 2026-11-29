import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets
import "../Config"
import "../Services" as Svc

// Launcher de aplicaciones — overlay a pantalla completa sobre el monitor
// enfocado. Se controla desde Svc.UI (barra o IPC).
PanelWindow {
    id: root

    // ── Pantalla: seguir al monitor enfocado ─────────────────────
    readonly property var focusedScreen: {
        const fm = Hyprland.focusedMonitor
        if (fm)
            for (const s of Quickshell.screens)
                if (Hyprland.monitorFor(s) === fm) return s
        return Quickshell.screens.length > 0 ? Quickshell.screens[0] : null
    }

    screen: root.focusedScreen

    anchors {
        top:    true
        bottom: true
        left:   true
        right:  true
    }

    color:           "transparent"
    visible:         Svc.UI.launcherOpen
    exclusionMode:   ExclusionMode.Ignore
    WlrLayershell.layer:         WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace:     "dopamine-launcher"

    // ── Búsqueda ─────────────────────────────────────────────────
    function normalize(value) {
        return (value ?? "").toString().toLowerCase()
    }

    function keywordList(app) {
        if (!app.keywords)
            return []
        return Array.isArray(app.keywords) ? app.keywords : [app.keywords]
    }

    function appHaystack(app) {
        const keywords = keywordList(app).map(keyword => normalize(keyword)).join(" ")
        return normalize(app.name) + " " + normalize(app.genericName) + " " +
               normalize(app.comment) + " " + keywords
    }

    // Puntuación para coincidencias por subsecuencia (p. ej. "vsc" -> "Visual Studio Code").
    function subsequenceScore(needle, haystack) {
        let matched = 0
        let last = -1
        let gaps = 0

        for (let i = 0; i < haystack.length && matched < needle.length; i++) {
            if (haystack[i] !== needle[matched])
                continue
            if (last >= 0)
                gaps += i - last - 1
            last = i
            matched++
        }

        if (matched < needle.length)
            return -1

        return Math.max(1, 14 - Math.min(12, gaps))
    }

    function termScore(term, app) {
        const name = normalize(app.name)

        if (name === term)
            return 120
        if (name.startsWith(term))
            return 100 - Math.min(20, name.length - term.length)

        const words = name.split(/\s+/).filter(Boolean)
        if (words.some(word => word.startsWith(term)))
            return 80
        if (name.includes(term))
            return 60
        if (normalize(app.genericName).includes(term))
            return 35
        if (normalize(app.comment).includes(term))
            return 25
        if (keywordList(app).some(keyword => normalize(keyword).includes(term)))
            return 30

        return subsequenceScore(term, name)
    }

    function scoreApp(app, terms) {
        let total = 0
        for (const term of terms) {
            const score = termScore(term, app)
            if (score < 0)
                return -1
            total += score
        }
        return total
    }

    // ── Resultados filtrados ─────────────────────────────────────
    readonly property var filteredApps: {
        const raw = search.text.trim().toLowerCase()
        let apps = DesktopEntries.applications.values.filter(app => !app.noDisplay)

        if (raw === "")
            return apps.sort((a, b) => a.name.localeCompare(b.name))

        const terms = raw.split(/\s+/).filter(Boolean)

        if (!Settings.launcherFuzzy) {
            return apps
                .filter(app => terms.every(term => appHaystack(app).includes(term)))
                .sort((a, b) => a.name.localeCompare(b.name))
        }

        return apps
            .map(app => ({ app: app, score: scoreApp(app, terms) }))
            .filter(entry => entry.score >= 0)
            .sort((a, b) => b.score - a.score || a.app.name.localeCompare(b.app.name))
            .map(entry => entry.app)
    }

    function launch(app) {
        if (!app)
            return
        app.execute()
        Svc.UI.closeLauncher()
    }

    function launchCurrent() {
        if (results.currentIndex >= 0 && results.currentIndex < root.filteredApps.length)
            root.launch(root.filteredApps[results.currentIndex])
    }

    // Resetear al abrir.
    onVisibleChanged: {
        if (root.visible) {
            search.text = ""
            results.currentIndex = 0
            Qt.callLater(() => search.forceActiveFocus())
        }
    }

    Shortcut {
        sequence: "Escape"
        enabled: root.visible
        onActivated: Svc.UI.closeLauncher()
    }

    // ── Fondo y cierre al hacer click fuera ──────────────────────
    Rectangle {
        anchors.fill: parent
        color: Colors.overlayDim

        MouseArea {
            anchors.fill: parent
            onClicked: Svc.UI.closeLauncher()
        }
    }

    // ── Caja del launcher ────────────────────────────────────────
    Rectangle {
        id: box

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top:              parent.top
        anchors.topMargin:        120

        width:  Math.min(Settings.launcherWidth,  parent.width  - 80)
        height: Math.min(Settings.launcherHeight, parent.height - 200)

        radius:       Colors.radiusLg
        color: Qt.rgba(Colors.bgFloat.r, Colors.bgFloat.g, Colors.bgFloat.b,
            Math.max(0.3, Math.min(1, Settings.launcherOpacity * Settings.panelOpacity)))
        border.color: Colors.border
        border.width: 1

        // Absorber clicks dentro de la caja.
        MouseArea { anchors.fill: parent }

        ColumnLayout {
            anchors.fill:    parent
            anchors.margins: Colors.spacingLg
            spacing:         Colors.spacingSm

            // Campo de búsqueda
            Rectangle {
                Layout.fillWidth:   true
                Layout.preferredHeight: 46
                radius: Colors.radius
                color:  Colors.surface
                border.width: search.activeFocus ? 1 : 0
                border.color: Colors.borderFocus

                RowLayout {
                    anchors.fill:        parent
                    anchors.leftMargin:  Colors.spacingMd
                    anchors.rightMargin: Colors.spacingSm
                    spacing:             Colors.spacingSm

                    Text {
                        text:           "󰍉"
                        color:          Colors.textMuted
                        font.family:    Colors.iconFont
                        font.pixelSize: Colors.iconSize + 1
                        Layout.alignment: Qt.AlignVCenter
                    }

                    TextInput {
                        id: search
                        Layout.fillWidth: true
                        Layout.preferredHeight: 30
                        Layout.alignment: Qt.AlignVCenter

                        verticalAlignment: TextInput.AlignVCenter
                        color:             Colors.text
                        font.family:       Colors.fontUi
                        font.pixelSize:    Colors.fontSizeXl
                        selectByMouse:     true
                        selectionColor:    Colors.accent
                        selectedTextColor: Colors.bg

                        onTextChanged: {
                            results.currentIndex = 0
                            results.positionViewAtBeginning()
                        }

                        Keys.onEscapePressed: Svc.UI.closeLauncher()
                        Keys.onDownPressed:   results.incrementCurrentIndex()
                        Keys.onUpPressed:     results.decrementCurrentIndex()
                        Keys.onReturnPressed: root.launchCurrent()
                        Keys.onEnterPressed:  root.launchCurrent()

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text:    "Buscar aplicaciones…"
                            visible: search.text === ""
                            color:   Colors.textMuted
                            font:    search.font
                        }
                    }

                    // Limpiar búsqueda
                    Rectangle {
                        Layout.preferredWidth:  22
                        Layout.preferredHeight: 22
                        Layout.alignment: Qt.AlignVCenter
                        radius: 11
                        visible: search.text !== ""
                        color: clearMouse.containsMouse ? Colors.overlay : "transparent"

                        Behavior on color { ColorAnimation { duration: Colors.animFast } }

                        Text {
                            anchors.centerIn: parent
                            text:           "󰅖"
                            color:          clearMouse.containsMouse ? Colors.text : Colors.textMuted
                            font.family:    Colors.iconFont
                            font.pixelSize: 12
                        }

                        MouseArea {
                            id: clearMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                search.text = ""
                                search.forceActiveFocus()
                            }
                        }
                    }
                }
            }

            // Lista de resultados + estado vacío
            Item {
                Layout.fillWidth:  true
                Layout.fillHeight: true

                ListView {
                    id: results
                    anchors.fill: parent
                    clip:   true
                    spacing: 2
                    model:  root.filteredApps
                    boundsBehavior: Flickable.StopAtBounds

                    onCountChanged: {
                        if (results.currentIndex >= count)
                            results.currentIndex = Math.max(0, count - 1)
                    }

                    onCurrentIndexChanged: {
                        if (results.currentIndex >= 0 && results.currentIndex < results.count)
                            results.positionViewAtIndex(results.currentIndex, ListView.Contain)
                    }

                    delegate: Rectangle {
                        required property var modelData
                        required property int index

                        width:  results.width
                        height: 48
                        radius: Colors.radiusSm
                        color: index === results.currentIndex
                            ? Colors.overlay
                            : itemMouse.containsMouse ? Colors.surface : "transparent"

                        Behavior on color { ColorAnimation { duration: Colors.animFast } }

                        // Franja del elemento seleccionado.
                        Rectangle {
                            anchors {
                                left:           parent.left
                                verticalCenter: parent.verticalCenter
                            }
                            width:  3
                            height: parent.height - 14
                            radius: 1.5
                            color:  Colors.accent
                            visible: index === results.currentIndex
                        }

                        RowLayout {
                            anchors.fill:        parent
                            anchors.leftMargin:  10
                            anchors.rightMargin: 10
                            spacing:             Colors.spacingMd

                            IconImage {
                                Layout.preferredWidth:  26
                                Layout.preferredHeight: 26
                                Layout.alignment: Qt.AlignVCenter
                                source: Quickshell.iconPath(modelData.icon, "application-x-executable")
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                Layout.alignment: Qt.AlignVCenter
                                spacing: 1

                                Text {
                                    Layout.fillWidth: true
                                    text:           modelData.name
                                    color:          Colors.text
                                    font.family:    Colors.fontUi
                                    font.pixelSize: Colors.fontSizeMd
                                    elide:          Text.ElideRight
                                }

                                Text {
                                    Layout.fillWidth: true
                                    visible:        Settings.launcherDescriptions && text !== ""
                                    text: {
                                        const description = modelData.genericName || modelData.comment || ""
                                        return description
                                    }
                                    color:          Colors.textMuted
                                    font.family:    Colors.fontUi
                                    font.pixelSize: Colors.fontSizeXs
                                    elide:          Text.ElideRight
                                }
                            }
                        }

                        MouseArea {
                            id: itemMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onEntered: results.currentIndex = index
                            onClicked: root.launch(modelData)
                        }
                    }
                }

                // Sin resultados
                Column {
                    anchors.centerIn: parent
                    spacing: 6
                    visible: root.filteredApps.length === 0

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text:           "󰍉"
                        color:          Colors.textSubtle
                        font.family:    Colors.iconFont
                        font.pixelSize: 32
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text:           "Sin resultados"
                        color:          Colors.text
                        font.family:    Colors.fontUi
                        font.pixelSize: Colors.fontSizeMd
                        font.weight:    Font.Medium
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text:           "Prueba con otro término"
                        color:          Colors.textMuted
                        font.family:    Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                    }
                }
            }

            // Pie: ayudas de teclado + ajustes
            RowLayout {
                Layout.fillWidth:    true
                Layout.preferredHeight: 26
                spacing: Colors.spacingSm

                Text {
                    Layout.fillWidth: true
                    text: results.count + (results.count === 1 ? " aplicación" : " aplicaciones")
                          + "  ·  ↵ abrir  ·  ↑↓ navegar  ·  esc cerrar"
                    color:          Colors.textMuted
                    font.family:    Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    elide:          Text.ElideRight
                }

                Rectangle {
                    Layout.preferredWidth:  92
                    Layout.preferredHeight: 26
                    radius: Colors.radiusSm
                    color:  settingsMouse.containsMouse ? Colors.overlay : Colors.surface

                    Behavior on color { ColorAnimation { duration: Colors.animFast } }

                    Row {
                        anchors.centerIn: parent
                        spacing: 6

                        Text {
                            text:           "󰒓"
                            color:          settingsMouse.containsMouse ? Colors.accent : Colors.textMuted
                            font.family:    Colors.iconFont
                            font.pixelSize: 12
                        }

                        Text {
                            text:           "Ajustes"
                            color:          settingsMouse.containsMouse ? Colors.text : Colors.textMuted
                            font.family:    Colors.fontUi
                            font.pixelSize: Colors.fontSizeXs
                        }
                    }

                    MouseArea {
                        id: settingsMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            Svc.UI.settingsPage = "appearance"
                            Svc.UI.showSettings()
                        }
                    }
                }
            }
        }
    }
}
