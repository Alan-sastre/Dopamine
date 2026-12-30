import QtQuick
import "../../Config"
import "../../Services" as Svc
import ".."
import "../controls"

// Reproductor. En el popover (`compact`) ofrece abrir la isla.
Column {
    id: root

    property bool compact: false

    function clock(seconds) {
        const total = Math.max(0, Math.floor(seconds))
        const rest = total % 60
        return Math.floor(total / 60) + ":" + (rest < 10 ? "0" : "") + rest
    }

    width: parent ? parent.width : 0
    spacing: 14

    EmptyState {
        visible: !Svc.Media.available
        icon: "󰝚"
        title: "Sin reproducción"
        hint: "Abre algo en tu reproductor y aparecerá aquí."
    }

    Item {
        visible: Svc.Media.available
        width: parent.width
        height: art.height

        MediaArt {
            id: art
            width: root.compact ? 84 : 104
            height: width
            radius: Colors.shapeCard
            background: Colors.card
            iconSize: 32
        }

        Column {
            anchors.left: art.right
            anchors.leftMargin: 16
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 3

            Text {
                width: parent.width
                text: Svc.Media.title || "Sin título"
                color: Colors.textStrong
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeLg
                font.weight: Font.DemiBold
                textFormat: Text.PlainText
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }

            Text {
                width: parent.width
                text: Svc.Media.artist || Svc.Media.identity || "Reproductor"
                color: Colors.textOnCard
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                textFormat: Text.PlainText
                elide: Text.ElideRight
            }

            Text {
                width: parent.width
                visible: text !== ""
                text: Svc.Media.album
                color: Colors.textOnCard
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                textFormat: Text.PlainText
                elide: Text.ElideRight
            }

            SoundWave {
                visible: Settings.mediaVisual === "wave"
                width: 46
                height: 14
                bars: 5
                level: Svc.Audio.volume / 100
                seed: Svc.Media.songSeed
                active: Svc.Media.playing
                barColor: Colors.accentAlt
            }
        }
    }

    Column {
        visible: Svc.Media.available && Svc.Media.length > 0
        width: parent.width
        spacing: 5

        ThickSlider {
            width: parent.width
            implicitHeight: 16
            fill: Colors.accentAlt
            value: Svc.Media.progress
            accessibleName: "Posición"
            onMoved: value => Svc.Media.seek(value)
        }

        Item {
            width: parent.width
            height: elapsed.height

            Text {
                id: elapsed
                text: root.clock(Svc.Media.position)
                color: Colors.textOnCard
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                font.features: { "tnum": 1 }
            }

            Text {
                anchors.right: parent.right
                text: root.clock(Svc.Media.length)
                color: Colors.textOnCard
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                font.features: { "tnum": 1 }
            }
        }
    }

    Item {
        visible: Svc.Media.available
        width: parent.width
        height: 48

        Row {
            anchors.verticalCenter: parent.verticalCenter
            anchors.horizontalCenter: root.compact ? undefined : parent.horizontalCenter
            spacing: 8

            ExpressiveButton {
                implicitHeight: 42
                anchors.verticalCenter: parent.verticalCenter
                icon: "󰒮"
                iconPixelSize: 18
                accessibleName: "Anterior"
                enabled: Svc.Media.player !== null && Svc.Media.player.canGoPrevious === true
                onClicked: Svc.Media.previous()
            }

            ExpressiveButton {
                width: 72
                implicitHeight: 48
                tone: "alt"
                checked: Svc.Media.playing
                icon: Svc.Media.playing ? "󰏤" : "󰐊"
                iconPixelSize: 22
                accessibleName: Svc.Media.playing ? "Pausar" : "Reproducir"
                enabled: Svc.Media.player !== null && Svc.Media.player.canTogglePlaying === true
                onClicked: Svc.Media.toggle()
            }

            ExpressiveButton {
                implicitHeight: 42
                anchors.verticalCenter: parent.verticalCenter
                icon: "󰒭"
                iconPixelSize: 18
                accessibleName: "Siguiente"
                enabled: Svc.Media.player !== null && Svc.Media.player.canGoNext === true
                onClicked: Svc.Media.next()
            }
        }

        ExpressiveButton {
            visible: root.compact
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            implicitHeight: 42
            icon: "󰏌"
            accessibleName: "Abrir en la isla"
            onClicked: Svc.UI.openIsland("media")
        }
    }

    PlayerList {}

    SoundList { minimum: 2 }
}
