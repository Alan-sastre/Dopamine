import QtQuick
import "../../Services" as Svc
import "../controls"

// Sección «Archivos» del lanzador.
Item {
    id: root

    property string query: ""
    readonly property bool shortQuery: root.query.trim().length < Svc.Files.minimumLength
    readonly property string summary: {
        if (root.shortQuery || Svc.Files.total === 0)
            return "⇥ sección  ·  esc cerrar"
        const shown = Svc.Files.items.length
        const total = Svc.Files.total
        return (total > shown ? shown + " de " + total + " archivos"
                : total + (total === 1 ? " archivo" : " archivos"))
            + "  ·  ↵ abrir  ·  ctrl ↵ carpeta  ·  ⇥ sección"
    }

    // Enter antes de que lleguen los resultados: se espera a los buenos para
    // no abrir uno de la búsqueda anterior.
    property bool pending: false
    property bool pendingFolder: false

    readonly property var icons: ({
        image: "󰋩", video: "󰕧", audio: "󰎆", archive: "󰀼", code: "󰅩", text: "󰈙", pdf: "󰈦"
    })
    readonly property var kinds: ({
        image: ["png", "jpg", "jpeg", "gif", "webp", "svg", "bmp", "avif", "heic"],
        video: ["mp4", "mkv", "webm", "mov", "avi"],
        audio: ["mp3", "flac", "ogg", "opus", "wav", "m4a"],
        archive: ["zip", "tar", "gz", "xz", "zst", "7z", "rar", "bz2"],
        code: ["py", "js", "ts", "qml", "c", "cpp", "h", "rs", "go", "java", "kt", "sh",
            "lua", "html", "css", "json", "yml", "yaml", "toml"],
        text: ["txt", "md", "doc", "docx", "odt", "rtf", "csv", "xls", "xlsx", "ods", "pptx"],
        pdf: ["pdf"]
    })

    function iconFor(item) {
        if (item.dir) return "󰉋"
        const extension = item.name.toLowerCase().split(".").pop()
        for (const kind in root.kinds)
            if (root.kinds[kind].includes(extension)) return root.icons[kind]
        return "󰈔"
    }

    function move(horizontal, vertical) { list.move(vertical) }

    function accept(folder) {
        if (Svc.Files.busy) {
            root.pending = true
            root.pendingFolder = folder
            return
        }
        const item = Svc.Files.items[list.cursor]
        if (!item) return
        if (folder) Svc.Files.openFolder(item.path)
        else Svc.Files.open(item.path)
        Svc.UI.closeLauncher()
    }

    onQueryChanged: {
        root.pending = false
        Svc.Files.search(root.query)
    }
    Component.onCompleted: Svc.Files.search(root.query)
    Component.onDestruction: Svc.Files.clear()

    Connections {
        target: Svc.Files

        function onBusyChanged() {
            if (Svc.Files.busy || !root.pending) return
            root.pending = false
            // Después: abrir cierra el lanzador y borra esta búsqueda.
            Qt.callLater(root.accept, root.pendingFolder)
        }
    }

    // «Buscando…» solo si tarda, para que no parpadee en cada tecla.
    Timer {
        id: slow
        property bool elapsed: false
        interval: 300
        running: Svc.Files.busy
        onRunningChanged: if (running) elapsed = false
        onTriggered: elapsed = true
    }

    ResultList {
        id: list
        anchors.fill: parent
        visible: !root.shortQuery
        rows: Svc.Files.items.map(item => ({
            icon: root.iconFor(item),
            title: item.name.replace(/\s+/g, " "),
            detail: item.folder,
            aside: Svc.Clipboard.ago(item.time)
        }))
        onChosen: index => {
            list.cursor = index
            root.accept(false)
        }
    }

    EmptyState {
        anchors.centerIn: parent
        width: parent.width
        visible: root.shortQuery || list.count === 0 && (!Svc.Files.busy || slow.elapsed)
        icon: Svc.Files.failed && !Svc.Files.busy ? "󰀦" : "󰱼"
        title: root.shortQuery ? "Busca en tu carpeta personal"
            : Svc.Files.busy ? "Buscando…"
            : Svc.Files.failed ? "No se pudo buscar" : "Sin resultados"
        hint: root.shortQuery ? "Escribe al menos dos letras del nombre."
            : Svc.Files.busy ? ""
            : Svc.Files.failed ? "Inténtalo otra vez."
            : "No se buscan archivos ocultos ni los que ignora Git."
    }
}
