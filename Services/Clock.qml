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
    readonly property string timeShort: locale.toString(clock.date, "hh:mm")
    readonly property string timeFull:  locale.toString(clock.date, "hh:mm:ss")
    readonly property string timeAmPm:  locale.toString(clock.date, "hh:mm AP")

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
