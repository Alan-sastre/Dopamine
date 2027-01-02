pragma Singleton
import QtQuick

// Dopamine — colores, fuentes y geometría reactivos.
// La paleta viene de Config/Themes.qml y los ajustes de Config/Settings.qml.
QtObject {
    id: root

    readonly property var palette: Themes.get(Settings.theme)

    // Cuando la sincronización está activa y hay una paleta válida,
    // las superficies y el acento salen del wallpaper activo.
    readonly property bool wallpaperActive: Settings.wallpaperSync && Wallpaper.ready
    // Un fondo sin colores vivos no da acento: se usa el del tema.
    readonly property bool wallpaperAccent: wallpaperActive && Wallpaper.hasAccent

    // ── Colores base ────────────────────────────────────────────
    readonly property color bg:          wallpaperActive ? Wallpaper.bg : palette.bg
    readonly property color bgAlt:       wallpaperActive ? Wallpaper.bgAlt : palette.bgAlt
    readonly property color bgFloat:     wallpaperActive ? Wallpaper.bgFloat : palette.bgFloat
    readonly property color surface:     wallpaperActive ? Wallpaper.surface : palette.surface
    readonly property color overlay:     wallpaperActive ? Wallpaper.overlay : palette.overlay

    readonly property color border:      wallpaperActive ? Wallpaper.border : palette.border
    readonly property color borderFocus: Settings.accent !== ""
        ? Settings.accent
        : wallpaperAccent ? Wallpaper.accent : palette.borderFocus

    // ── Texto ────────────────────────────────────────────────────
    readonly property color text:        wallpaperActive ? Wallpaper.text : palette.text
    readonly property color textMuted:   wallpaperActive ? Wallpaper.textMuted : palette.textMuted
    readonly property color textSubtle:  wallpaperActive
        ? Qt.rgba(Wallpaper.textMuted.r, Wallpaper.textMuted.g, Wallpaper.textMuted.b, 0.62)
        : palette.textSubtle

    // ── Acentos ─────────────────────────────────────────────────
    readonly property color automaticAccent: wallpaperAccent ? Wallpaper.accent : palette.accent
    readonly property color accent:      Settings.accent !== "" ? Settings.accent : automaticAccent
    readonly property color accentAlt:   wallpaperAccent ? Wallpaper.accentAlt : palette.accentAlt
    readonly property color green:       palette.green
    readonly property color yellow:      palette.yellow
    readonly property color orange:      palette.orange
    readonly property color red:         palette.red
    readonly property color cyan:        palette.cyan
    readonly property color teal:        palette.teal

    // ── Contraste ────────────────────────────────────────────────
    // Niveles expresivos: panel < tarjeta < control. En los temas donde casi
    // coinciden se aclaran lo justo para que se distingan.
    readonly property color card:    raised(surface, bgAlt, 1.28)
    readonly property color control: raised(overlay, card, 1.22)

    // Texto principal y secundario ajustados para leerse sobre tarjetas y controles.
    readonly property color textStrong:    readable(text, control)
    readonly property color textOnCard:    readable(textMuted, card)
    readonly property color textOnControl: readable(textMuted, control)

    function _luminance(c) {
        const linear = v => v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4)
        return 0.2126 * linear(c.r) + 0.7152 * linear(c.g) + 0.0722 * linear(c.b)
    }

    function contrast(a, b) {
        const first = _luminance(a)
        const second = _luminance(b)
        return (Math.max(first, second) + 0.05) / (Math.min(first, second) + 0.05)
    }

    // Color de texto legible sobre un fondo lleno (acento, rojo…).
    function inkOn(fill) {
        if (contrast(root.bgAlt, fill) >= 4.5)
            return root.bgAlt
        const light = Qt.rgba(1, 1, 1, 1)
        return contrast(light, fill) >= 4.5 ? light : Qt.rgba(0, 0, 0, 1)
    }

    function raised(base, under, ratio) {
        for (let step = 0; step < 20; step++) {
            const mixed = _mix(base, 1, step / 40)
            if (_luminance(mixed) > _luminance(under) && contrast(mixed, under) >= ratio)
                return mixed
        }
        return base
    }

    // Mezcla `c` con blanco (end = 1) o negro (end = 0).
    function _mix(c, end, t) {
        return Qt.rgba(c.r + (end - c.r) * t, c.g + (end - c.g) * t,
            c.b + (end - c.b) * t, 1)
    }

    // Aclara u oscurece `base` lo justo para llegar a 4,5:1 sobre `fill`.
    function readable(base, fill) {
        const end = _luminance(fill) < 0.18 ? 1 : 0
        for (let step = 0; step < 10; step++) {
            const mixed = _mix(base, end, step / 10)
            if (contrast(mixed, fill) >= 4.5)
                return mixed
        }
        return Qt.rgba(end, end, end, 1)
    }

    // ── Transparencias ───────────────────────────────────────────
    readonly property color bgTransparent: Qt.rgba(barBase.r, barBase.g, barBase.b,
        Math.max(0, Math.min(1, Settings.barOpacity)))

    // ── Barra ────────────────────────────────────────────────────
    // Cada color puede fijarse en los ajustes; si no, sale del tema.
    readonly property bool customBar:  _isHex(Settings.barColor)
    readonly property bool customChip: _isHex(Settings.chipColor)
    readonly property bool customInk:  _isHex(Settings.barInk)
    readonly property color barBase:   customBar ? Settings.barColor : bg
    readonly property color chipBase:  customChip ? Settings.chipColor : card
    readonly property color barAccent: _isHex(Settings.barAccent) ? Settings.barAccent : accent
    // Detalles: el segundo color del tema, salvo que el destacado se haya elegido
    // a mano; entonces lo siguen, para que no quede un color suelto.
    readonly property color _barDetail: _isHex(Settings.barAccent) || Settings.accent !== ""
        ? barAccent : accentAlt
    readonly property bool customDots: _isHex(Settings.barDots)
    readonly property color barDots: customDots ? Settings.barDots : _barDetail
    readonly property color barWave: _isHex(Settings.barWave) ? Settings.barWave : _barDetail
    // Un tono más, para el puntero encima y las pistas de los indicadores.
    readonly property color barControl: customChip
        ? _mix(chipBase, _luminance(chipBase) < 0.18 ? 1 : 0, 0.14) : control

    // Con un fondo elegido a mano, el texto automático se ajusta para leerse.
    readonly property bool inkOnChip: Settings.chipOpacity >= 0.5
    readonly property bool fitInk: inkOnChip ? customChip : customBar && Settings.barOpacity >= 0.5
    readonly property color _inkFill: inkOnChip ? chipBase : barBase
    readonly property color barInk: customInk ? Settings.barInk
        : fitInk ? readable(text, _inkFill) : textStrong
    // Texto secundario de la barra: sin fondo detrás, el gris no se lee.
    readonly property color chipSoftInk: customInk || !inkOnChip
        ? Qt.rgba(barInk.r, barInk.g, barInk.b, 0.8)
        : fitInk ? readable(textMuted, _inkFill) : textOnCard
    readonly property color chipHoverInk: customInk ? barInk
        : customChip ? readable(textMuted, barControl) : textOnControl

    // Fondo de los widgets de la barra. Al pasar el puntero siempre queda algo
    // de fondo, para que se note qué se va a pulsar.
    readonly property color chipRest:  Qt.rgba(chipBase.r, chipBase.g, chipBase.b, Math.max(0, Math.min(1, Settings.chipOpacity)))
    readonly property color chipHover: Qt.rgba(barControl.r, barControl.g, barControl.b, Math.max(0.5, Math.min(1, Settings.chipOpacity)))

    function _isHex(value) {
        return /^#[0-9a-f]{6}$/i.test(value)
    }

    readonly property color overlayDim:    Qt.rgba(0, 0, 0, 0.45)

    // Fondo de los paneles expresivos: más profundo que las tarjetas.
    readonly property color sheet: Qt.rgba(bgAlt.r, bgAlt.g, bgAlt.b,
        Math.max(0.3, Math.min(1, Settings.menuOpacity)))
    readonly property color shadow: Qt.rgba(0, 0, 0, 0.36)

    // ── Fuentes ──────────────────────────────────────────────────
    readonly property string fontFamily: Settings.fontFamily
    readonly property string fontUi:     Settings.fontUi
    readonly property string iconFont:   "JetBrainsMono Nerd Font"

    readonly property int fontSizeXs:  Math.max(9,  Math.round(10 * Settings.fontScale))
    readonly property int fontSizeSm:  Math.max(9,  Math.round(11 * Settings.fontScale))
    readonly property int fontSizeMd:  Math.max(10, Math.round(12 * Settings.fontScale))
    readonly property int fontSizeLg:  Math.max(11, Math.round(13 * Settings.fontScale))
    readonly property int fontSizeXl:  Math.max(12, Math.round(15 * Settings.fontScale))
    readonly property int fontSizeXxl: Math.max(16, Math.round(20 * Settings.fontScale))

    // ── Geometría ────────────────────────────────────────────────
    readonly property int barHeight:      Settings.barHeight
    readonly property int barMargin:      Settings.effectiveBarMarginX
    readonly property int barMarginX:     Settings.effectiveBarMarginX
    readonly property int barMarginY:     Settings.effectiveBarMarginY
    readonly property int barPadding:     Math.max(0, Settings.barPadding)
    readonly property int barBorderWidth: Math.max(0, Settings.barBorderWidth)
    readonly property int barRadius:      Math.max(0, Settings.barRadius)
    readonly property int radius:         Settings.radius

    // Formas expresivas: todas dependen del radio elegido en ajustes.
    readonly property int shapeSheet:   Math.round(Settings.radius * 1.86)
    readonly property int shapeCard:    Math.round(Settings.radius * 1.43)
    readonly property int shapeActive:  Math.round(Settings.radius * 0.93)
    readonly property int shapePressed: Math.round(Settings.radius * 0.7)
    readonly property int shapeInner:   Math.round(Settings.radius * 0.4)

    function pill(height) {
        return Settings.radius <= 0 ? 0 : height / 2
    }

    readonly property int spacingXs: 4
    readonly property int spacingSm: 8
    readonly property int spacingMd: 12
    readonly property int spacingLg: 16
    readonly property int spacingXl: 24

    readonly property int iconSize: 16

    // ── Animaciones ──────────────────────────────────────────────
    readonly property bool animations: Settings.animationsEnabled
    readonly property int animFast:   animations ? 100 : 0
    readonly property int animNormal: animations ? 200 : 0
    readonly property int animSlow:   animations ? 350 : 0
    // Rebote corto para forma, tamaño y posición.
    readonly property int animShape:  animations ? 230 : 0
    readonly property real overshoot: 1.6
}
