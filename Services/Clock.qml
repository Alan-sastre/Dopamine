pragma Singleton
import QtQuick
import Quickshell
import "../Config"

// Servicio de reloj — hora y fecha en el idioma configurado.
QtObject {
    id: root

    property var clock: SystemClock {
        precision: SystemClock.Seconds
    }

    readonly property var locale: Qt.locale(Settings.locale)
    readonly property bool isSpanish: Settings.locale.startsWith("es")

    // ── Hora ────────────────────────────────────────────────────
    function pad(value) {
        return value < 10 ? "0" + value : "" + value
    }

    function format12(withSeconds) {
        let hour = clock.date.getHours() % 12
        if (hour === 0) hour = 12
        const suffix = clock.date.getHours() < 12 ? "AM" : "PM"
        let text = pad(hour) + ":" + pad(clock.date.getMinutes())
        if (withSeconds) text += ":" + pad(clock.date.getSeconds())
        return text + " " + suffix
    }

    readonly property string timeShort: Settings.clock24h
        ? locale.toString(clock.date, "HH:mm")
        : format12(false)
    readonly property string timeFull: Settings.clock24h
        ? locale.toString(clock.date, "HH:mm:ss")
        : format12(true)
    readonly property string timeAmPm:  format12(false)

    // ── Fecha ────────────────────────────────────────────────────
    readonly property string dateShort: capitalize(locale.toString(clock.date, "ddd d MMM"))
    readonly property string dateFull: capitalize(locale.toString(clock.date,
        isSpanish ? "dddd, d 'de' MMMM 'de' yyyy" : "dddd, d MMMM yyyy"))
    readonly property string dateIso:  Qt.formatDate(clock.date, "yyyy-MM-dd")

    // ── Día de la semana ─────────────────────────────────────────
    readonly property int dayOfWeek:    clock.date.getDay()   // 0=Dom … 6=Sáb
    readonly property bool isWeekend:  dayOfWeek === 0 || dayOfWeek === 6

    function capitalize(value) {
        return value.length > 0
            ? value.charAt(0).toUpperCase() + value.slice(1)
            : value
    }
}
