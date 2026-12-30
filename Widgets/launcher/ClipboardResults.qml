import QtQuick
import "../../Services" as Svc
import "../controls"

// Sección «Portapapeles» del lanzador: busca en la primera línea guardada.
Item {
    id: root

    property string query: ""
    readonly property var entries: {
        const terms = Svc.Emojis.fold(root.query).split(/\s+/).filter(Boolean)
        return Svc.Clipboard.items.filter(item => {
            const text = Svc.Emojis.fold(item.preview)
            return terms.every(term => text.includes(term))
        })
    }
    readonly property string summary: (root.entries.length === 0 ? ""
        : root.entries.length + (root.entries.length === 1 ? " entrada" : " entradas")
            + "  ·  ↵ copiar  ·  ") + "⇥ sección  ·  esc cerrar"

    function move(horizontal, vertical) { list.move(vertical) }

    function accept() {
        const item = root.entries[list.cursor]
        if (!item) return
        Svc.Clipboard.copy(item.id)
        Svc.Toast.success("Elemento copiado al portapapeles")
        Svc.UI.closeLauncher()
    }

    Component.onCompleted: Svc.Clipboard.refresh()

    ResultList {
        id: list
        anchors.fill: parent
        rows: root.entries.map(item => ({
            icon: "󰅍",
            title: item.preview,
            detail: "",
            aside: Svc.Clipboard.ago(item.time)
        }))
        onChosen: index => {
            list.cursor = index
            root.accept()
        }
    }

    EmptyState {
        anchors.centerIn: parent
        width: parent.width
        visible: list.count === 0
        icon: "󰅍"
        title: Svc.Clipboard.count === 0 ? "Nada copiado todavía" : "Sin resultados"
        hint: Svc.Clipboard.count === 0 ? "Lo que copies aparecerá aquí."
            : "Se busca en la primera línea de cada entrada."
    }
}
