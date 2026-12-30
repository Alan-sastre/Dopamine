pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Emojis para el lanzador, con los últimos usados. La lista se carga la
// primera vez que se abre su sección.
Singleton {
    id: root

    readonly property int recentLimit: 24
    readonly property string scriptPath: Quickshell.shellPath("scripts/emojis.py")
    readonly property string recentPath: (Quickshell.env("XDG_STATE_HOME")
        || (Quickshell.env("HOME") + "/.local/state")) + "/dopamine/emojis.json"

    // Falso si el sistema no trae la lista: la sección no se ofrece.
    property bool available: true
    readonly property bool ready: root.items.length > 0
    // Cada uno: { text, name, words, variant }.
    property var items: []
    property var recent: []

    function load() {
        if (!root.ready && root.available && !loader.running)
            loader.running = true
    }

    function fold(text) {
        return text.toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "")
    }

    // Sin texto: los últimos usados y luego todos. Con texto: cada palabra
    // debe empezar alguna del nombre o de las claves; los tonos, al final.
    function search(text) {
        const terms = root.fold(text).split(/\s+/).filter(Boolean)
        if (terms.length === 0) {
            const used = root.recent
                .map(emoji => root.items.find(item => item.text === emoji)).filter(Boolean)
            return used.concat(root.items.filter(
                item => !item.variant && !root.recent.includes(item.text)))
        }
        const phrase = terms.join(" ")
        const score = item => {
            const padded = " " + item.words
            if (!terms.every(term => padded.includes(" " + term))) return -1
            const name = root.fold(item.name)
            return (item.variant ? 0 : 10) + (name === phrase ? 4
                : name.startsWith(phrase) ? 3 : (" " + name).includes(" " + phrase) ? 2 : 0)
        }
        return root.items.map((item, index) => ({ item: item, index: index, score: score(item) }))
            .filter(entry => entry.score >= 0)
            .sort((a, b) => b.score - a.score || a.index - b.index)
            .map(entry => entry.item)
    }

    function copy(item) {
        copier.emoji = item.text
        copier.command = ["wl-copy", "--", item.text]
        copier.running = true
        root.recent = [item.text].concat(root.recent.filter(emoji => emoji !== item.text))
            .slice(0, root.recentLimit)
        store.setText(JSON.stringify(root.recent))
    }

    Process {
        id: loader
        command: ["python3", root.scriptPath, "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.items = JSON.parse(this.text).map(entry => ({
                        text: entry[0], name: entry[1], words: entry[2], variant: entry[3]
                    }))
                } catch (error) {
                    root.items = []
                }
                root.available = root.items.length > 0
            }
        }
    }

    Process {
        command: ["python3", root.scriptPath, "check"]
        running: true
        onExited: exitCode => root.available = exitCode === 0
    }

    Process {
        id: copier
        property string emoji: ""
        onExited: exitCode => {
            if (exitCode === 0) Toast.success(copier.emoji + "  copiado al portapapeles")
            else Toast.error("No se pudo copiar el emoji")
        }
    }

    FileView {
        id: store
        path: root.recentPath
        printErrors: false
        onLoaded: {
            try {
                const saved = JSON.parse(store.text())
                root.recent = Array.isArray(saved)
                    ? saved.filter(emoji => typeof emoji === "string").slice(0, root.recentLimit)
                    : []
            } catch (error) {
                root.recent = []
            }
        }
    }
}
