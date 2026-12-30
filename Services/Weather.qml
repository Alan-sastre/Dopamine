pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../Config"

// Clima de Open-Meteo. No se conecta hasta que se activa en Ajustes y se
// elige una ciudad; scripts/weather.py hace las consultas.
Singleton {
    id: root

    readonly property string scriptPath: Quickshell.shellPath("scripts/weather.py")
    readonly property string statePath: (Quickshell.env("XDG_STATE_HOME")
        || (Quickshell.env("HOME") + "/.local/state")) + "/dopamine/weather.json"
    readonly property int refreshAge: 30 * 60
    readonly property int expiryAge: 6 * 3600

    readonly property bool enabled: Settings.weatherEnabled && Settings.weatherCity !== ""
    // Identifica el lugar: una respuesta de otro ya no sirve.
    readonly property string place: root.enabled
        ? Settings.weatherLatitude.toFixed(1) + "," + Settings.weatherLongitude.toFixed(1) : ""
    readonly property bool inBar: root.enabled && ["left", "center", "right"].some(
        side => Settings.modulesFor(side).includes("weather"))

    property var report: null
    property bool loading: false
    property string reason: ""

    // ── Datos que se enseñan ─────────────────────────────────────
    readonly property real clockTime: clock.date.getTime() / 1000
    readonly property int age: root.report
        ? Math.max(0, Math.floor(root.clockTime - root.report.readAt)) : -1
    readonly property bool available: root.enabled && root.report !== null
        && root.age < root.expiryAge

    // Fecha y hora de la ciudad con el formato del servicio: se comparan
    // como texto, sin pasar por la zona horaria del equipo.
    readonly property string localTime: root.report
        ? new Date((root.clockTime + root.report.offset) * 1000).toISOString().slice(0, 16) : ""
    readonly property var hours: root.available
        ? root.report.hours.filter(hour => hour.time > root.localTime).slice(0, 6) : []
    readonly property var days: root.available
        ? root.report.days.filter(day => day.time >= root.localTime.slice(0, 10)) : []

    readonly property string icon: root.available
        ? root.iconFor(root.report.now.code, root.report.now.day) : "󰖐"
    readonly property string temperature: root.available
        ? root.degrees(root.report.now.temperature) : ""
    readonly property string condition: root.available
        ? root.conditionFor(root.report.now.code) : ""
    readonly property string range: root.days.length > 0
        ? root.degrees(root.days[0].max) + " / " + root.degrees(root.days[0].min) : ""
    readonly property string summary: root.available
        ? root.temperature + " · " + root.condition
        : root.loading ? "Consultando el clima…" : "Clima sin datos recientes"
    readonly property string ageText: root.age < 0 ? ""
        : root.age < 60 ? "ahora"
        : root.age < 3600 ? "hace " + Math.floor(root.age / 60) + " min"
        : "hace " + Math.floor(root.age / 3600) + " h"
    // A partir de una hora, lo que importa es que el dato es viejo.
    readonly property string detail: !root.available ? ""
        : root.age >= 3600 ? root.ageText : root.range
    readonly property string problem: root.reason === "limit"
        ? "Open-Meteo ha recibido demasiadas consultas. Prueba más tarde."
        : root.reason === "service" ? "Open-Meteo no ha respondido bien. Prueba más tarde."
        : root.reason === "network" ? "No se pudo conectar con Open-Meteo." : ""

    function degrees(celsius): string {
        const value = Math.round(Settings.weatherFahrenheit ? celsius * 9 / 5 + 32 : celsius)
        // Sin «-0».
        return (value === 0 ? 0 : value) + "°"
    }

    function hourText(time): string {
        const hour = Number(time.slice(11, 13))
        return Settings.clock24h ? hour + " h"
            : (hour % 12 || 12) + (hour < 12 ? " AM" : " PM")
    }

    function dayText(time): string {
        // Puede faltar un día en la respuesta: cuenta la fecha, no el orden.
        const distance = Math.round(
            (Date.parse(time) - Date.parse(root.localTime.slice(0, 10))) / 86400000)
        if (distance === 0) return "Hoy"
        if (distance === 1) return "Mañana"
        const parts = time.split("-").map(Number)
        return Clock.capitalize(Clock.locale.toString(
            new Date(parts[0], parts[1] - 1, parts[2]), "dddd"))
    }

    // Códigos WMO del servicio.
    function conditionFor(code): string {
        switch (code) {
        case 0: return "Despejado"
        case 1: return "Casi despejado"
        case 2: return "Parcialmente nublado"
        case 3: return "Nublado"
        case 45: case 48: return "Niebla"
        case 51: case 53: case 55: return "Llovizna"
        case 56: case 57: return "Llovizna helada"
        case 61: return "Lluvia débil"
        case 63: return "Lluvia"
        case 65: return "Lluvia fuerte"
        case 66: case 67: return "Lluvia helada"
        case 71: return "Nevada débil"
        case 73: case 77: return "Nieve"
        case 75: return "Nevada fuerte"
        case 80: case 81: return "Chubascos"
        case 82: return "Chubascos fuertes"
        case 85: case 86: return "Chubascos de nieve"
        case 95: return "Tormenta"
        case 96: case 99: return "Tormenta con granizo"
        default: return "Sin descripción"
        }
    }

    function iconFor(code, day): string {
        if (code <= 1) return day ? "󰖙" : "󰖔"
        if (code === 2) return day ? "󰖕" : "󰼱"
        if (code === 45 || code === 48) return "󰖑"
        if ([56, 57, 66, 67].includes(code)) return "󰙿"
        if ([65, 82].includes(code)) return "󰖖"
        if (code >= 71 && code <= 77 || code === 85 || code === 86) return "󰖘"
        if (code >= 51 && code <= 82) return "󰖗"
        if (code >= 95 && code <= 99) return "󰙾"
        return "󰖐"
    }

    // ── Consulta ─────────────────────────────────────────────────
    function refresh(): void {
        if (!root.enabled || query.running)
            return
        query.place = root.place
        query.command = ["python3", root.scriptPath, "forecast"].concat(root.place.split(","))
        root.loading = true
        query.running = true
    }

    // Solo si lo que hay está anticuado.
    function ensure(): void {
        const now = Date.now() / 1000
        if (!root.report || now - root.report.readAt >= root.refreshAge
                || now < root.report.readAt)
            root.refresh()
    }

    function clear(): void {
        root.report = null
        root.reason = ""
        store.setText("")
    }

    // Latitud y longitud cambian por separado: se espera a tener las dos.
    onPlaceChanged: Qt.callLater(root.follow)

    function follow(): void {
        if (!store.settled)
            return
        if (root.report && root.report.place !== root.place)
            root.clear()
        // La consulta en marcha es de otro sitio: al terminar se descarta.
        if (query.running)
            query.running = false
        else if (root.enabled)
            root.ensure()
    }

    Process {
        id: query
        property string place: ""

        stdout: StdioCollector { id: answer }
        onExited: {
            root.loading = false
            if (query.place !== root.place) {
                root.refresh()
                return
            }
            let report = null
            try {
                report = JSON.parse(answer.text)
            } catch (error) {
                // Cortado por tiempo: no llegó a escribir nada.
                report = { ok: false, reason: "network" }
            }
            root.reason = report.ok ? "" : report.reason
            if (!report.ok)
                return
            report.place = query.place
            root.report = report
            store.setText(JSON.stringify(report))
        }
    }

    Connections {
        target: UI
        function onIslandOpenChanged() { if (UI.islandOpen) root.ensure() }
    }

    // Con el módulo en la barra se mira a menudo si toca, por si el equipo
    // ha estado suspendido; la consulta sigue siendo cada media hora.
    Timer {
        interval: 5 * 60 * 1000
        repeat: true
        triggeredOnStart: true
        running: root.inBar && store.settled
        onTriggered: root.ensure()
    }

    SystemClock {
        id: clock
        enabled: root.enabled
        precision: SystemClock.Minutes
    }

    // Último resultado, para no empezar en blanco tras reiniciar.
    FileView {
        id: store
        property bool settled: false

        path: root.statePath
        printErrors: false
        onLoaded: {
            if (store.settled)
                return
            try {
                const saved = JSON.parse(store.text())
                if (saved.ok === true && saved.now && Array.isArray(saved.hours)
                        && Array.isArray(saved.days))
                    root.report = saved
            } catch (error) {
                root.report = null
            }
            store.settle()
        }
        onLoadFailed: store.settle()

        // Los ajustes se leen aparte: se espera a tenerlos para comparar.
        function settle() { settleTimer.start() }
    }

    Timer {
        id: settleTimer
        interval: 1000
        onTriggered: {
            store.settled = true
            if (root.report && root.report.place !== root.place)
                root.clear()
        }
    }

    // ── Búsqueda de ciudad ───────────────────────────────────────
    property var places: []
    property bool searching: false
    property string searchMessage: ""

    function search(name): void {
        const query = name.trim()
        if (!Settings.weatherEnabled || query.length < 2)
            return
        root.places = []
        root.searchMessage = ""
        root.searching = true
        finder.command = ["python3", root.scriptPath, "search", query]
        finder.running = true
    }

    function choose(item): void {
        Settings.weatherLatitude = item.latitude
        Settings.weatherLongitude = item.longitude
        Settings.weatherCity = item.name
        root.forgetSearch()
    }

    function forgetSearch(): void {
        root.places = []
        root.searchMessage = ""
    }

    Process {
        id: finder
        stdout: StdioCollector { id: matches }
        onExited: {
            root.searching = false
            try {
                const result = JSON.parse(matches.text)
                root.places = result.places ?? []
                root.searchMessage = !result.ok ? "No se pudo buscar. Comprueba la conexión."
                    : root.places.length === 0 ? "No hay ciudades con ese nombre." : ""
            } catch (error) {
                root.searchMessage = "No se pudo buscar. Comprueba la conexión."
            }
        }
    }

    IpcHandler {
        target: "weather"

        function refresh(): void { root.refresh() }
        function status(): string { return root.enabled ? root.summary : "desactivado" }
    }
}
