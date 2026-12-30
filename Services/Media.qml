pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

// Reproductor activo (MPRIS). La isla y el módulo de barra leen de aquí.
Scope {
    id: root

    property var player: null

    readonly property bool available: player !== null
    readonly property bool playing: player ? player.isPlaying : false
    readonly property string title: player ? (player.trackTitle || "") : ""
    readonly property string artist: player ? (player.trackArtist || "") : ""
    readonly property string album: player ? (player.trackAlbum || "") : ""
    readonly property string artUrl: player ? (player.trackArtUrl || "") : ""
    readonly property string trackUrl: {
        if (!player || !player.metadata) return ""
        return player.metadata["xesam:url"] || ""
    }
    readonly property string youtubeId: {
        const match = root.trackUrl.match(
            /(?:youtube\.com\/watch\?v=|youtu\.be\/|music\.youtube\.com\/watch\?v=)([A-Za-z0-9_-]{6,})/)
        return match ? match[1] : ""
    }
    readonly property string fallbackArtUrl: root.youtubeId !== ""
        ? "https://img.youtube.com/vi/" + root.youtubeId + "/hqdefault.jpg"
        : ""
    readonly property int songSeed: {
        const text = root.title + "|" + root.artist
        let hash = 0
        for (let i = 0; i < text.length; i++)
            hash = ((hash << 5) - hash + text.charCodeAt(i)) | 0
        return Math.abs(hash) % 997
    }
    readonly property string identity: player ? (player.identity || "") : ""
    readonly property real position: player ? (player.position || 0) : 0
    readonly property real length: player ? (player.length || 0) : 0
    readonly property real progress: length > 0
        ? Math.max(0, Math.min(1, position / length))
        : 0

    function refresh() {
        const list = Mpris.players.values
        root.player = list.length > 0 ? list[0] : null
    }

    function toggle() {
        if (player && player.canTogglePlaying) player.togglePlaying()
    }

    function next() {
        if (player && player.canGoNext) player.next()
    }

    function previous() {
        if (player && player.canGoPrevious) player.previous()
    }

    function seek(ratio) {
        if (!player || !player.canSeek || root.length <= 0) return
        player.position = Math.max(0, Math.min(1, ratio)) * root.length
    }

    // MPRIS no avisa del avance: se pide cada segundo mientras se ve un panel.
    Timer {
        interval: 1000
        repeat: true
        triggeredOnStart: true
        running: root.playing && (UI.islandOpen || Popover.open)
        onTriggered: if (root.player.positionChanged) root.player.positionChanged()
    }

    Timer {
        interval: 1500
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
