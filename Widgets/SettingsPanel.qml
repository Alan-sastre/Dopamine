import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import "../Config"
import "../Services" as Svc
import "controls"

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
        { id: "island",     label: "Isla",       icon: "󰋜" },
        { id: "dock",       label: "Dock",       icon: "󱂩" },
        { id: "launcher",   label: "Launcher",   icon: "󰀻" },
        { id: "terminal",   label: "Terminal",   icon: "󰆍" },
        { id: "advanced",   label: "Avanzado",   icon: "󰒓" }
    ]

    readonly property string pageSource: root.page === "appearance" ? "settings/AppearancePage.qml"
        : root.page === "bar" ? "settings/BarPage.qml"
        : root.page === "modules" ? "settings/ModulesPage.qml"
        : root.page === "island" ? "settings/IslandPage.qml"
        : root.page === "dock" ? "settings/DockPage.qml"
        : root.page === "launcher" ? "settings/LauncherPage.qml"
        : root.page === "terminal" ? "settings/TerminalPage.qml"
        : "settings/AdvancedPage.qml"

    readonly property string pageTitle: root.page === "appearance" ? "Apariencia"
        : root.page === "bar" ? "Barra"
        : root.page === "modules" ? "Módulos"
        : root.page === "island" ? "Isla"
        : root.page === "dock" ? "Dock"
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
        : root.page === "dock"
            ? "Posición, forma, contenido y aplicaciones fijadas."
        : root.page === "launcher"
            ? "Tamaño, opacidad y comportamiento de la búsqueda de aplicaciones."
        : root.page === "terminal"
            ? "Fuente, tamaño, opacidad y relleno de tu terminal Ghostty."
        : "Apagado de pantalla, archivo de configuración y versión."

    // ── Búsqueda de ajustes ─────────────────────────────────────
    property string searchQuery: ""
    readonly property int maxSearchResults: 8

    readonly property var searchIndex: [
        { page: "appearance", label: "Tema", keys: "colores paleta theme colores" },
        { page: "appearance", label: "Sincronizar con el wallpaper", keys: "fondo paleta colores wallpaper" },
        { page: "appearance", label: "Carpetas de fondos", keys: "wallpapers directorios imagenes galeria" },
        { page: "appearance", label: "Color de acento", keys: "accent color principal selector paleta" },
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
        { page: "bar", label: "Opacidad de los widgets", keys: "transparencia fondo modulos chips isla" },
        { page: "bar", label: "Colores de la barra", keys: "color fijo fondo widgets texto iconos destacado acento selector puntos escritorios ocupados música ondas animación" },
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
        { page: "modules", label: "Estilo de GPU", keys: "grafica barras pulso anillo" },
        { page: "modules", label: "Widgets de escritorio", keys: "reloj sistema desktop escala" },
        { page: "island", label: "Activar isla", keys: "isla capsula centro" },
        { page: "island", label: "Reproductor en la isla", keys: "media musica mpris" },
        { page: "island", label: "Notificaciones en la isla", keys: "notificaciones nativo dnd no molestar" },
        { page: "island", label: "GitHub en la isla", keys: "contribuciones actividad" },
        { page: "island", label: "Usuario de GitHub", keys: "github perfil cuenta nombre contribuciones" },
        { page: "island", label: "Portapapeles en la isla", keys: "clipboard historial" },
        { page: "island", label: "Acciones rápidas", keys: "notificaciones nativo no molestar abrir isla" },
        { page: "island", label: "Clima en la isla", keys: "tiempo temperatura ciudad lluvia weather open-meteo" },
        { page: "dock", label: "Mostrar el dock", keys: "aplicaciones fijadas abiertas mac barra inferior" },
        { page: "dock", label: "Esconder el dock", keys: "autoocultar visible siempre" },
        { page: "dock", label: "Posición del dock", keys: "abajo izquierda derecha lado" },
        { page: "dock", label: "Tamaño de los iconos del dock", keys: "grande pequeño aumentar zoom separación margen" },
        { page: "dock", label: "Fondo del dock", keys: "opacidad transparencia borde esquinas redondeo" },
        { page: "dock", label: "Contenido del dock", keys: "abiertas lanzador separadores indicador puntos línea nombre" },
        { page: "dock", label: "Aplicaciones fijadas en el dock", keys: "añadir quitar ordenar anclar" },
        { page: "launcher", label: "Tamaño del launcher", keys: "ancho alto width height" },
        { page: "launcher", label: "Opacidad del launcher", keys: "transparencia fondo" },
        { page: "launcher", label: "Descripciones del launcher", keys: "detalles aplicaciones" },
        { page: "launcher", label: "Búsqueda difusa", keys: "fuzzy buscar aplicaciones" },
        { page: "launcher", label: "Vista de escritorios", keys: "miniaturas ventanas workspaces overview" },
        { page: "launcher", label: "Atajo del launcher", keys: "super a teclado atajo" },
        { page: "terminal", label: "Emulador de terminal", keys: "ghostty alacritty terminal" },
        { page: "terminal", label: "Fuente de la terminal", keys: "tipografia font terminal" },
        { page: "terminal", label: "Tamaño de la terminal", keys: "font size tamano" },
        { page: "terminal", label: "Opacidad de la terminal", keys: "transparencia fondo" },
        { page: "terminal", label: "Padding de la terminal", keys: "relleno espaciado" },
        { page: "terminal", label: "Aplicar configuración de terminal", keys: "guardar aplicar ghostty" },
        { page: "advanced", label: "Apagar la pantalla sin uso", keys: "inactividad minutos monitor dpms idle" },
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
            searchField.text = ""
            openAnimation.restart()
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
                searchField.text = ""
                focusScope.forceActiveFocus()
            } else {
                Svc.UI.closeSettings()
            }
        }

        Keys.onPressed: event => {
            const plain = (event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)) === 0
            if (event.key === Qt.Key_Slash && plain) {
                searchField.focusInput()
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
        radius: Colors.shapeSheet
        color: Qt.rgba(Colors.bgAlt.r, Colors.bgAlt.g, Colors.bgAlt.b,
            Math.max(0.3, Math.min(1, Settings.panelOpacity)))
        clip: true

        Keys.onEscapePressed: Svc.UI.closeSettings()

        ParallelAnimation {
            id: openAnimation
            NumberAnimation {
                target: panel; property: "opacity"
                from: 0; to: 1; duration: Colors.animFast
            }
            NumberAnimation {
                target: panel; property: "scale"
                from: 0.96; to: 1; duration: Colors.animShape
                easing.type: Easing.OutBack; easing.overshoot: Colors.overshoot
            }
        }

        // Absorber clicks dentro del panel
        MouseArea { anchors.fill: parent }

        // ── Barra lateral ────────────────────────────────────────
        Item {
            id: sidebar
            width: 248
            height: parent.height

            Column {
                id: nav
                x: 20
                y: 24
                width: parent.width - 28
                spacing: 4

                Text {
                    leftPadding: 6
                    text: "Dopamine"
                    color: Colors.textStrong
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXxl
                    font.weight: Font.Bold
                }

                Text {
                    leftPadding: 6
                    bottomPadding: 14
                    text: "Versión " + Settings.version
                    color: Colors.textOnCard
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                }

                TextBox {
                    id: searchField
                    width: parent.width
                    implicitHeight: 44
                    icon: "󰍉"
                    placeholder: "Buscar ajustes…"
                    onTextChanged: root.searchQuery = text
                    onAccepted: if (root.searchResults.length > 0)
                        root.openSearchResult(root.searchResults[0])
                    onEscaped: {
                        text = ""
                        focusScope.forceActiveFocus()
                    }
                }

                Item { width: 1; height: 8 }

                Repeater {
                    model: root.searchQuery.length === 0 ? root.tabs : []

                    delegate: Rectangle {
                        id: tab
                        required property var modelData
                        readonly property bool active: root.page === modelData.id
                        readonly property color ink: active
                            ? Colors.inkOn(Colors.accent) : Colors.textStrong

                        width: nav.width
                        height: 46
                        radius: active ? Colors.shapeActive : Colors.pill(height)
                        color: active ? Colors.accent
                            : tabMouse.containsMouse ? Colors.card : "transparent"

                        activeFocusOnTab: true
                        Accessible.role: Accessible.PageTab
                        Accessible.name: modelData.label
                        Accessible.selected: active
                        Keys.onSpacePressed: Svc.UI.settingsPage = modelData.id
                        Keys.onReturnPressed: Svc.UI.settingsPage = modelData.id

                        Behavior on color { ColorAnimation { duration: Colors.animFast } }
                        Behavior on radius {
                            NumberAnimation {
                                duration: Colors.animShape
                                easing.type: Easing.OutBack
                                easing.overshoot: Colors.overshoot
                            }
                        }

                        FocusRing { control: tab }

                        Text {
                            id: tabIcon
                            x: 18
                            width: 22
                            anchors.verticalCenter: parent.verticalCenter
                            text: tab.modelData.icon
                            color: tab.ink
                            font.family: Colors.iconFont
                            font.pixelSize: 17
                        }

                        Text {
                            anchors.left: tabIcon.right
                            anchors.leftMargin: 10
                            anchors.verticalCenter: parent.verticalCenter
                            text: tab.modelData.label
                            color: tab.ink
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeSm
                            font.weight: tab.active ? Font.DemiBold : Font.Medium
                        }

                        MouseArea {
                            id: tabMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Svc.UI.settingsPage = tab.modelData.id
                        }
                    }
                }

                Repeater {
                    model: root.searchResults

                    delegate: GroupRow {
                        id: result
                        required property var modelData
                        required property int index

                        implicitHeight: 52
                        first: index === 0
                        last: index === root.searchResults.length - 1
                        accessibleName: modelData.label
                        onClicked: root.openSearchResult(modelData)

                        Text {
                            id: resultIcon
                            width: 20
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.pageIcon(result.modelData.page)
                            color: Colors.accent
                            font.family: Colors.iconFont
                            font.pixelSize: 16
                        }

                        Column {
                            anchors.left: resultIcon.right
                            anchors.leftMargin: 10
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter

                            Text {
                                width: parent.width
                                text: result.modelData.label
                                color: result.ink
                                font.family: Colors.fontUi
                                font.pixelSize: Colors.fontSizeXs
                                font.weight: Font.Medium
                                elide: Text.ElideRight
                            }

                            Text {
                                width: parent.width
                                text: root.pageLabel(result.modelData.page)
                                color: result.softInk
                                font.family: Colors.fontUi
                                font.pixelSize: Colors.fontSizeXs
                                elide: Text.ElideRight
                            }
                        }
                    }
                }

                EmptyState {
                    visible: root.searchQuery.trim().length > 0
                        && root.searchResults.length === 0
                    icon: "󰍉"
                    title: "Sin resultados"
                    hint: "Prueba con otra palabra."
                }
            }
        }

        // ── Contenido ────────────────────────────────────────────
        Column {
            id: header
            anchors.top: parent.top
            anchors.topMargin: 24
            anchors.left: sidebar.right
            anchors.leftMargin: 28
            anchors.right: closeButton.left
            anchors.rightMargin: 16
            spacing: 2

            Text {
                width: parent.width
                text: root.pageTitle
                color: Colors.textStrong
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXxl
                font.weight: Font.Bold
            }

            Text {
                width: parent.width
                text: root.pageSubtitle
                color: Colors.textOnCard
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                wrapMode: Text.WordWrap
            }
        }

        ExpressiveButton {
            id: closeButton
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.margins: 22
            implicitHeight: 40
            icon: "󰅖"
            accessibleName: "Cerrar ajustes"
            onClicked: Svc.UI.closeSettings()
        }

        Flickable {
            id: flick
            anchors.top: header.bottom
            anchors.topMargin: 8
            anchors.left: sidebar.right
            anchors.leftMargin: 24
            anchors.right: parent.right
            anchors.rightMargin: 10
            anchors.bottom: parent.bottom
            contentWidth: width
            contentHeight: pageLoader.height + 28
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ScrollBar.vertical: ThinScrollBar {}

            Loader {
                id: pageLoader
                width: flick.width - 18
                source: root.pageSource
                onLoaded: flick.contentY = 0
            }
        }
    }
}
