import QtQuick
import QtQuick.Controls
import "../../Config"
import "../../Services" as Svc
import "../controls"

// Actualizaciones pendientes: qué cambia y un botón para instalarlas.
Column {
    id: root

    width: parent ? parent.width : 0
    spacing: 12

    EmptyState {
        visible: Svc.Updates.count === 0
        icon: Svc.Updates.state === "missing" || Svc.Updates.state === "failed" ? "󰀦"
            : Svc.Updates.known ? "󰄬" : "󰚰"
        title: Svc.Updates.status
        hint: Svc.Updates.state === "missing" ? "Instálalo con: sudo pacman -S pacman-contrib"
            : Svc.Updates.state === "failed" ? "Revisa la conexión. Se volverá a intentar solo."
            : ""
    }

    Text {
        width: parent.width
        visible: Svc.Updates.count > 0
        text: Svc.Updates.status
            + (Svc.Updates.state === "failed" ? " · sin conexión" : "")
        color: Colors.textOnCard
        font.family: Colors.fontUi
        font.pixelSize: Colors.fontSizeXs
        elide: Text.ElideRight
    }

    ListView {
        id: list
        width: parent.width
        height: Math.min(contentHeight, 300)
        visible: Svc.Updates.count > 0
        clip: true
        spacing: 3
        boundsBehavior: Flickable.StopAtBounds
        model: Svc.Updates.items
        ScrollBar.vertical: ThinScrollBar {}

        delegate: GroupRow {
            id: row
            required property var modelData
            required property int index

            width: list.width
            implicitHeight: 46
            interactive: false
            first: index === 0
            last: index === list.count - 1
            accessibleName: modelData.name + ", de " + modelData.from + " a " + modelData.to

            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                spacing: 1

                Text {
                    width: parent.width
                    text: row.modelData.name
                    color: row.ink
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeSm
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                }

                Text {
                    width: parent.width
                    text: row.modelData.from + "  →  " + row.modelData.to
                    color: Colors.textOnCard
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    elide: Text.ElideMiddle
                }
            }
        }
    }

    Row {
        id: buttons
        readonly property bool both: Svc.Updates.count > 0
        width: parent.width
        spacing: 8

        ExpressiveButton {
            width: buttons.both ? (buttons.width - buttons.spacing) / 2 : buttons.width
            implicitHeight: 40
            icon: "󰑐"
            text: Svc.Updates.checking ? "Comprobando…" : "Comprobar"
            busy: Svc.Updates.checking
            onClicked: Svc.Updates.refresh()
        }

        ExpressiveButton {
            width: (buttons.width - buttons.spacing) / 2
            visible: buttons.both
            implicitHeight: 40
            tone: "accent"
            icon: "󰚰"
            text: "Actualizar"
            accessibleName: "Actualizar el sistema en una terminal"
            onClicked: {
                Svc.Updates.install()
                Svc.Popover.close()
                Svc.UI.closeIsland()
            }
        }
    }

    Text {
        width: parent.width
        visible: Svc.Updates.count > 0
        text: "«Actualizar» abre una terminal con sudo pacman -Syu. Los paquetes de AUR no se cuentan."
        color: Colors.textOnCard
        font.family: Colors.fontUi
        font.pixelSize: Colors.fontSizeXs
        wrapMode: Text.WordWrap
    }
}
