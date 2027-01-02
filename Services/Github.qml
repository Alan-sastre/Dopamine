pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../Config"

// Actividad pública de GitHub. El trabajo pesado (descargar y leer el HTML)
// lo hace scripts/github.py; aquí solo se guarda el último resultado bueno.
Singleton {
    id: root

    readonly property string user: Settings.githubUser.trim()
    readonly property string scriptPath: Quickshell.shellPath("scripts/github.py")

    property bool available: false
    property bool loading: false
    property bool userUnknown: false
    property string reason: ""

    property int total: 0
    property int today: 0
    property int streak: 0
    property int busiest: 0
    property string busiestDate: ""

    // Semanas de domingo a sábado; cada celda es un nivel 0-4 o null
    // cuando el día queda fuera del año publicado.
    property var weeks: []

    property double readAt: 0

    // Usuario de la consulta en curso: si cambia a mitad, su respuesta no vale.
    property string _asked: ""

    readonly property string totalLabel: root.grouped(root.total)

    function grouped(count) {
        return String(count).replace(/\B(?=(\d{3})+(?!\d))/g, ",")
    }

    function refresh() {
        if (root.user === "" || query.running) return
        root.loading = true
        root._asked = root.user
        // Aquí y no en el proceso: al cambiar de usuario aún tendría el anterior.
        query.command = ["python3", root.scriptPath, root.user]
        query.running = true
    }

    // El nombre de usuario se puede cambiar desde Ajustes; recargamos al
    // instante en vez de esperar media hora.
    onUserChanged: {
        root.available = false
        root.userUnknown = false
        root.reason = ""
        root.weeks = []
        root.total = root.today = root.streak = root.busiest = 0
        root.refresh()
    }

    // Acepta también «@usuario» o la dirección del perfil. Devuelve si es válido.
    function setUser(value) {
        const name = value.trim().replace(/^(https?:\/\/)?(www\.)?github\.com\//i, "")
            .replace(/^@/, "").replace(/\/$/, "")
        if (name !== "" && !/^[a-z\d](-?[a-z\d]){0,38}$/i.test(name)) return false
        Settings.githubUser = name
        return true
    }

    Component.onCompleted: refresh()

    Timer {
        interval: 1800000
        repeat: true
        running: root.user !== ""
        onTriggered: root.refresh()
    }

    Process {
        id: query
        stdout: StdioCollector {
            onStreamFinished: {
                root.loading = false
                if (root._asked !== root.user) return
                let report = null
                try {
                    report = JSON.parse(text)
                } catch (error) {
                    root.reason = "script"
                    return
                }
                root.reason = report.reason ?? ""
                root.userUnknown = report.reason === "user"
                if (report.available !== true) {
                    // Conservamos la última cuadrícula buena si fue un fallo
                    // de red; solo la vaciamos cuando el usuario no existe.
                    if (root.userUnknown || report.reason === "no-user") {
                        root.available = false
                        root.weeks = []
                    }
                    return
                }
                root.total = report.total ?? 0
                root.today = report.today ?? 0
                root.streak = report.streak ?? 0
                root.busiest = report.busiest ?? 0
                root.busiestDate = report.busiestDate ?? ""
                root.weeks = report.weeks ?? []
                root.readAt = Date.now()
                root.available = true
            }
        }
        onExited: if (root._asked !== root.user) root.refresh()
    }

    IpcHandler {
        target: "github"
        function refresh(): void { root.refresh() }
    }
}
