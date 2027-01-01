import QtQuick
import QtQml
import Quickshell
import "../../Config"
import "../../Services" as Svc
import "../controls"

// Menú de un icono de la bandeja: lo que ofrece la propia aplicación y,
// debajo, abrirla, moverla en la barra o cerrarla.
Column {
    id: root

    readonly property var item: Svc.Tray.selected
    // Submenús abiertos, del primero al actual.
    property var trail: []
    property bool confirming: false

    width: parent ? parent.width : 0
    spacing: 12

    function restart() {
        root.trail = []
        root.confirming = false
    }

    onItemChanged: root.restart()

    Connections {
        target: Svc.Popover
        function onOpenChanged() { root.restart() }
    }

    // El menú principal sigue abierto mientras se ve un submenú: al cerrarlo,
    // desaparecen también sus entradas.
    QsMenuOpener {
        id: mainMenu
        menu: Svc.Popover.open ? root.item?.menu ?? null : null
    }
    Instantiator {
        id: submenus
        model: root.trail.length
        delegate: QsMenuOpener {
            required property int index
            menu: root.trail[index] ?? null
        }
    }

    readonly property var opener: root.trail.length === 0 ? mainMenu
        : submenus.count >= root.trail.length ? submenus.objectAt(root.trail.length - 1) : null
    readonly property var options: (root.opener?.children?.values ?? [])
        .filter(entry => !entry.isSeparator && entry.text !== "")

    MenuRow {
        visible: root.trail.length > 0
        icon: "󰁍"
        label: "Volver"
        onClicked: root.trail = root.trail.slice(0, -1)
    }

    Flickable {
        width: parent.width
        height: Math.min(contentHeight, 290)
        visible: root.options.length > 0
        contentHeight: optionRows.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Column {
            id: optionRows
            width: parent.width
            spacing: 3

            Repeater {
                model: root.options

                MenuRow {
                    required property var modelData
                    required property int index

                    first: index === 0
                    last: index === root.options.length - 1
                    interactive: modelData.enabled
                    opacity: modelData.enabled ? 1 : 0.45
                    icon: modelData.hasChildren ? "󰅂"
                        : modelData.buttonType === QsMenuButtonType.None ? ""
                        : modelData.checkState === Qt.Checked ? "󰄬" : "󰄱"
                    // Los guiones bajos sueltos marcan la tecla de acceso.
                    label: modelData.text.replace(/_(_?)/g, "$1")
                    onClicked: {
                        if (modelData.hasChildren) {
                            root.trail = root.trail.concat([modelData])
                        } else {
                            modelData.triggered()
                            Svc.Popover.close()
                        }
                    }
                }
            }
        }
    }

    Column {
        width: parent.width
        spacing: 3

        MenuRow {
            visible: !(root.item?.onlyMenu ?? true)
            last: !moveLeft.visible && !moveRight.visible
            icon: "󰏌"
            label: "Abrir"
            onClicked: {
                root.item.activate()
                Svc.Popover.close()
            }
        }
        MenuRow {
            id: moveLeft
            visible: Svc.Tray.canMove(Svc.Tray.selectedKey, -1)
            first: root.item?.onlyMenu ?? true
            last: !moveRight.visible
            icon: "󰁍"
            label: "Mover a la izquierda"
            onClicked: Svc.Tray.move(Svc.Tray.selectedKey, -1)
        }
        MenuRow {
            id: moveRight
            visible: Svc.Tray.canMove(Svc.Tray.selectedKey, 1)
            first: (root.item?.onlyMenu ?? true) && !moveLeft.visible
            icon: "󰁔"
            label: "Mover a la derecha"
            onClicked: Svc.Tray.move(Svc.Tray.selectedKey, 1)
        }
    }

    Row {
        width: parent.width
        spacing: 8

        ExpressiveButton {
            width: (parent.width - parent.spacing) / 2
            implicitHeight: 40
            enabled: Svc.Tray.closable
            busy: Svc.Tray.busy
            icon: "󰅖"
            text: "Cerrar"
            onClicked: Svc.Tray.close(false)
        }
        ExpressiveButton {
            width: (parent.width - parent.spacing) / 2
            implicitHeight: 40
            enabled: Svc.Tray.closable
            tone: root.confirming ? "danger" : "neutral"
            icon: "󰚃"
            text: root.confirming ? "Sí, forzar" : "Forzar cierre"
            onClicked: {
                if (root.confirming) Svc.Tray.close(true)
                root.confirming = !root.confirming
            }
        }
    }

    Text {
        readonly property string reason: Svc.Tray.process?.reason ?? ""
        width: parent.width
        visible: root.confirming || reason !== ""
        text: root.confirming ? "Se perderá lo que no hayas guardado."
            : reason === "ambiguous" ? "Hay varias aplicaciones con este mismo identificador: ciérrala desde su menú."
            : "No se puede saber qué programa es: ciérralo desde su menú."
        wrapMode: Text.WordWrap
        color: Colors.textMuted
        font.family: Colors.fontUi
        font.pixelSize: Colors.fontSizeXs
    }

    component MenuRow: GroupRow {
        id: row
        property string icon: ""
        property string label: ""

        implicitHeight: 36
        accessibleName: row.label

        Row {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            spacing: 10

            Text {
                id: glyph
                anchors.verticalCenter: parent.verticalCenter
                visible: row.icon !== ""
                width: 16
                horizontalAlignment: Text.AlignHCenter
                text: row.icon
                color: row.ink
                font.family: Colors.iconFont
                font.pixelSize: 14
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - (glyph.visible ? glyph.width + parent.spacing : 0)
                text: row.label
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: row.ink
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeSm
            }
        }
    }
}
