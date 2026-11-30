import QtQuick
import QtQuick.Controls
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
        { id: "terminal",   label: "Terminal",   icon: "󰆍" },
        { id: "advanced",   label: "Avanzado",   icon: "󰒓" }
    ]

    readonly property string pageSource: root.page === "appearance" ? "settings/AppearancePage.qml"
        : root.page === "bar" ? "settings/BarPage.qml"
        : root.page === "modules" ? "settings/ModulesPage.qml"
        : root.page === "island" ? "settings/IslandPage.qml"
        : root.page === "launcher" ? "settings/LauncherPage.qml"
        : root.page === "terminal" ? "settings/TerminalPage.qml"
        : "settings/AdvancedPage.qml"

    readonly property string pageTitle: root.page === "appearance" ? "Apariencia"
        : root.page === "bar" ? "Barra"
        : root.page === "modules" ? "Módulos"
        : root.page === "island" ? "Isla"
        : root.page === "launcher" ? "Launcher"
        : root.page === "terminal" ? "Terminal"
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
            ? "Tamaño, opacidad y comportamiento de la búsqueda de aplicaciones."
        : root.page === "terminal"
            ? "Fuente, tamaño, opacidad y relleno de tu terminal Ghostty."
        : "Archivo de configuración, restablecimiento y versión."

    // ── Búsqueda de ajustes ─────────────────────────────────────
    property string searchQuery: ""
    readonly property int maxSearchResults: 8

    readonly property var searchIndex: [
        { page: "appearance", label: "Tema", keys: "colores paleta theme colores" },
        { page: "appearance", label: "Sincronizar con el wallpaper", keys: "fondo paleta colores wallpaper" },
        { page: "appearance", label: "Carpetas de fondos", keys: "wallpapers directorios imagenes galeria" },
        { page: "appearance", label: "Color de acento", keys: "accent color principal" },
        { page: "appearance", label: "Fuente de interfaz", keys: "tipografia font ui" },
        { page: "appearance", label: "Fuente monoespaciada", keys: "tipografia font mono codigo" },
        { page: "appearance", label: "Escala del texto", keys: "tamano fuente font scale" },
        { page: "appearance", label: "Idioma", keys: "locale espanol english" },
        { page: "appearance", label: "Formato del reloj", keys: "hora 12 24 am pm" },
        { page: "appearance", label: "Animaciones", keys: "movimiento transiciones motion" },
        { page: "appearance", label: "Opacidad de la isla y paneles", keys: "menu transparencia opacidad" },
        { page: "appearance", label: "Opacidad de ajustes y launcher", keys: "panel transparencia opacidad" },
        { page: "bar", label: "Estilo de la barra", keys: "integrada flotante capsula barra" },
        { page: "bar", label: "Posición de la barra", keys: "arriba abajo top bottom" },
        { page: "bar", label: "Superficie de la barra", keys: "completa desnuda fondo" },
        { page: "bar", label: "Autoocultar", keys: "ocultar auto hide barra" },
        { page: "bar", label: "Reservar espacio", keys: "exclusive zone ventanas espacio" },
        { page: "bar", label: "Sombra de la barra", keys: "shadow sombra" },
        { page: "bar", label: "Paneles junto a la barra", keys: "popover popovers interaccion" },
        { page: "bar", label: "Layouts rápidos", keys: "presets isla agrupada minimal" },
        { page: "bar", label: "Altura de la barra", keys: "height tamano" },
        { page: "bar", label: "Opacidad de la barra", keys: "transparencia fondo" },
        { page: "bar", label: "Márgenes de la barra", keys: "margen exterior horizontal vertical" },
        { page: "bar", label: "Padding interior", keys: "espaciado padding barra" },
        { page: "bar", label: "Grosor del borde", keys: "borde border barra" },
        { page: "bar", label: "Radio de la barra", keys: "redondeo esquinas barra" },
        { page: "bar", label: "Radio de tarjetas y paneles", keys: "redondeo esquinas menus" },
        { page: "bar", label: "Estilo de workspaces", keys: "numeros puntos barras anillos" },
        { page: "bar", label: "Forma de los indicadores", keys: "icono anillo chip" },
        { page: "bar", label: "Cifras de los indicadores", keys: "porcentaje siempre hover nunca" },
        { page: "bar", label: "Cantidad de workspaces", keys: "escritorios workspaces" },
        { page: "bar", label: "Esquinas de pantalla", keys: "redondear monitor bordes" },
        { page: "bar", label: "Isla central", keys: "capsula clock reloj isla" },
        { page: "bar", label: "Separadores", keys: "lineas barra" },
        { page: "modules", label: "Editor de módulos", keys: "arrastrar orden columnas layout" },
        { page: "modules", label: "Visibilidad de módulos", keys: "ocultar mostrar ojo" },
        { page: "modules", label: "Estilo del volumen", keys: "volumen compacto hover slider" },
        { page: "modules", label: "Estilo del sonido", keys: "ecualizador sound bars visual" },
        { page: "modules", label: "Estilo de media", keys: "caratula portada wave reproductor" },
        { page: "modules", label: "Estilo de CPU", keys: "barras pulso anillo procesador" },
        { page: "modules", label: "Estilo de RAM", keys: "memoria barras pulso anillo" },
        { page: "modules", label: "Widgets de escritorio", keys: "reloj sistema desktop escala" },
        { page: "island", label: "Activar isla", keys: "isla capsula centro" },
        { page: "island", label: "Reproductor en la isla", keys: "media musica mpris" },
        { page: "island", label: "Notificaciones en la isla", keys: "notificaciones nativo dnd no molestar" },
        { page: "island", label: "GitHub en la isla", keys: "contribuciones actividad" },
        { page: "island", label: "Portapapeles en la isla", keys: "clipboard historial" },
        { page: "island", label: "Acciones rápidas", keys: "notificaciones nativo no molestar abrir isla" },
        { page: "launcher", label: "Tamaño del launcher", keys: "ancho alto width height" },
        { page: "launcher", label: "Opacidad del launcher", keys: "transparencia fondo" },
        { page: "launcher", label: "Descripciones del launcher", keys: "detalles aplicaciones" },
        { page: "launcher", label: "Búsqueda difusa", keys: "fuzzy buscar aplicaciones" },
        { page: "launcher", label: "Atajo del launcher", keys: "super a teclado atajo" },
        { page: "terminal", label: "Emulador de terminal", keys: "ghostty alacritty terminal" },
        { page: "terminal", label: "Fuente de la terminal", keys: "tipografia font terminal" },
        { page: "terminal", label: "Tamaño de la terminal", keys: "font size tamano" },
        { page: "terminal", label: "Opacidad de la terminal", keys: "transparencia fondo" },
        { page: "terminal", label: "Padding de la terminal", keys: "relleno espaciado" },
        { page: "terminal", label: "Aplicar configuración de terminal", keys: "guardar aplicar ghostty" },
        { page: "advanced", label: "Archivo de configuración", keys: "settings json ruta config" },
        { page: "advanced", label: "Restablecer ajustes", keys: "reset fabrica valores" },
        { page: "advanced", label: "Restablecer layout", keys: "reset modulos layout" },
        { page: "advanced", label: "Versión de Dopamine", keys: "version about acerca" }
    ]

    readonly property var searchResults: root.filterSearch(root.searchQuery)

    function normalizeSearch(value) {
        return (value ?? "").toString().toLowerCase()
            .replace(/[áàäâã]/g, "a").replace(/[éèëê]/g, "e")
            .replace(/[íìïî]/g, "i").replace(/[óòöôõ]/g, "o")
            .replace(/[úùüû]/g, "u").replace(/ñ/g, "n")
    }

    function pageLabel(id) {
        for (const tab of root.tabs)
            if (tab.id === id) return tab.label
        return id
    }

    function pageIcon(id) {
        for (const tab of root.tabs)
            if (tab.id === id) return tab.icon
        return "󰒓"
    }

    function filterSearch(query) {
        const text = root.normalizeSearch(query).trim()
        if (text.length === 0) return []
        const terms = text.split(/\s+/)
        const results = []
        for (const entry of root.searchIndex) {
            const haystack = root.normalizeSearch(entry.label + " " + entry.keys
                + " " + root.pageLabel(entry.page))
            let matches = true
            for (const term of terms) {
                if (haystack.indexOf(term) === -1) {
                    matches = false
                    break
                }
            }
            if (matches) results.push(entry)
            if (results.length >= root.maxSearchResults) break
        }
        return results
    }

    function openSearchResult(entry) {
        Svc.UI.settingsPage = entry.page
        root.searchQuery = ""
        searchField.text = ""
        focusScope.forceActiveFocus()
    }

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
        if (root.visible) {
            root.searchQuery = ""
            searchField.text = ""
            focusScope.forceActiveFocus()
        }
    }

    // Foco para Escape y teclado
    Item {
        id: focusScope
        anchors.fill: parent
        focus: true

        Keys.onEscapePressed: {
            if (root.searchQuery.length > 0) {
                root.searchQuery = ""
                searchField.text = ""
                focusScope.forceActiveFocus()
            } else {
                Svc.UI.closeSettings()
            }
        }

        Keys.onPressed: event => {
            const plain = (event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)) === 0
            if (event.key === Qt.Key_Slash && plain) {
                searchField.forceActiveFocus()
                event.accepted = true
            }
        }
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

        width:  Math.min(1080, parent.width  - 72)
        height: Math.min(800, parent.height - 72)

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
                width:  248
                height: parent.height
                color:  Colors.bgAlt

                Column {
                    id: nav
                    anchors {
                        top:   parent.top
                        left:  parent.left
                        right: parent.right
                        margins: 24
                    }
                    spacing: 7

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

                    Item { width: 1; height: 12 }

                    Rectangle {
                        width: nav.width
                        height: 38
                        radius: Colors.radiusSm
                        color: searchField.activeFocus ? Colors.surface : Colors.overlay
                        border.width: 1
                        border.color: searchField.activeFocus ? Colors.accent : Colors.border

                        Behavior on color { ColorAnimation { duration: Colors.animFast } }

                        Text {
                            x: 10
                            anchors.verticalCenter: parent.verticalCenter
                            text: "󰍉"
                            color: searchField.activeFocus ? Colors.accent : Colors.textMuted
                            font.family: Colors.iconFont
                            font.pixelSize: 14
                        }

                        TextField {
                            id: searchField
                            x: 32
                            width: parent.width - 60
                            height: parent.height
                            placeholderText: "Buscar ajustes…"
                            placeholderTextColor: Colors.textSubtle
                            color: Colors.text
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeSm
                            background: Item {}
                            padding: 0
                            selectByMouse: true
                            verticalAlignment: TextInput.AlignVCenter
                            onTextChanged: root.searchQuery = text
                            Keys.onEscapePressed: {
                                root.searchQuery = ""
                                text = ""
                                focusScope.forceActiveFocus()
                            }
                        }

                        Text {
                            anchors.right: parent.right
                            anchors.rightMargin: 9
                            anchors.verticalCenter: parent.verticalCenter
                            visible: searchField.text.length > 0
                            text: "󰅖"
                            color: searchClearMouse.containsMouse ? Colors.red : Colors.textMuted
                            font.family: Colors.iconFont
                            font.pixelSize: 12

                            MouseArea {
                                id: searchClearMouse
                                anchors.fill: parent
                                anchors.margins: -6
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    searchField.text = ""
                                    root.searchQuery = ""
                                    searchField.forceActiveFocus()
                                }
                            }
                        }
                    }

                    Item { width: 1; height: 6 }

                    Column {
                        width: nav.width
                        spacing: 7
                        visible: root.searchQuery.length === 0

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

                    Column {
                        id: searchResultsList
                        width: nav.width
                        spacing: 5
                        visible: root.searchQuery.length > 0

                        Text {
                            width: parent.width
                            topPadding: 6
                            text: root.searchResults.length === 0 ? "SIN RESULTADOS"
                                : root.searchResults.length
                                    + (root.searchResults.length === 1 ? " RESULTADO" : " RESULTADOS")
                            color: Colors.textSubtle
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeXs
                            font.weight: Font.DemiBold
                            font.letterSpacing: 1.1
                        }

                        Repeater {
                            model: root.searchResults

                            delegate: Rectangle {
                                required property var modelData

                                width: searchResultsList.width
                                height: 42
                                radius: Colors.radiusSm
                                color: resultMouse.containsMouse ? Colors.overlay : "transparent"

                                Behavior on color { ColorAnimation { duration: Colors.animFast } }

                                Row {
                                    anchors {
                                        fill: parent
                                        leftMargin: 10
                                        rightMargin: 10
                                    }
                                    spacing: 9

                                    Text {
                                        text: root.pageIcon(modelData.page)
                                        color: Colors.accent
                                        font.family: Colors.iconFont
                                        font.pixelSize: 14
                                        anchors.verticalCenter: parent.verticalCenter
                                    }

                                    Column {
                                        width: parent.width - 32
                                        anchors.verticalCenter: parent.verticalCenter
                                        spacing: 1

                                        Text {
                                            width: parent.width
                                            text: modelData.label
                                            color: Colors.text
                                            font.family: Colors.fontUi
                                            font.pixelSize: Colors.fontSizeSm
                                            elide: Text.ElideRight
                                        }

                                        Text {
                                            text: root.pageLabel(modelData.page)
                                            color: Colors.textSubtle
                                            font.family: Colors.fontUi
                                            font.pixelSize: Colors.fontSizeXs
                                        }
                                    }
                                }

                                MouseArea {
                                    id: resultMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.openSearchResult(modelData)
                                }
                            }
                        }

                        Text {
                            visible: root.searchResults.length === 0
                            width: parent.width
                            text: "Prueba con otra palabra."
                            color: Colors.textSubtle
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeXs
                            wrapMode: Text.WordWrap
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
                        margins: 34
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
                        topMargin:    26
                        leftMargin:   38
                        rightMargin:  48
                        bottomMargin: 30
                    }
                    contentWidth: width
                    contentHeight: pageLoader.implicitHeight + 4
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    ScrollBar.vertical: ScrollBar {
                        id: verticalBar
                        policy: ScrollBar.AsNeeded
                        width: 9
                        rightPadding: 3

                        contentItem: Rectangle {
                            implicitWidth: 4
                            radius: 2
                            color: Colors.textSubtle
                            opacity: verticalBar.pressed ? 0.95 : 0.65

                            Behavior on opacity { NumberAnimation { duration: Colors.animFast } }
                        }

                        background: Rectangle { color: "transparent" }
                    }

                    Loader {
                        id: pageLoader
                        width: flick.width - 18
                        source: root.pageSource
                    }

                }

            }
        }
    }
}
