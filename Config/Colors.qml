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

    // ── Colores base ────────────────────────────────────────────
    readonly property color bg:          wallpaperActive ? Wallpaper.bg : palette.bg
    readonly property color bgAlt:       wallpaperActive ? Wallpaper.bgAlt : palette.bgAlt
    readonly property color bgFloat:     wallpaperActive ? Wallpaper.bgFloat : palette.bgFloat
    readonly property color surface:     wallpaperActive ? Wallpaper.surface : palette.surface
    readonly property color overlay:     wallpaperActive ? Wallpaper.overlay : palette.overlay

    readonly property color border:      wallpaperActive ? Wallpaper.border : palette.border
    readonly property color borderFocus: Settings.accent !== ""
        ? Settings.accent
        : wallpaperActive ? Wallpaper.accent : palette.borderFocus

    // ── Texto ────────────────────────────────────────────────────
    readonly property color text:        wallpaperActive ? Wallpaper.text : palette.text
    readonly property color textMuted:   wallpaperActive ? Wallpaper.textMuted : palette.textMuted
    readonly property color textSubtle:  wallpaperActive
        ? Qt.rgba(Wallpaper.textMuted.r, Wallpaper.textMuted.g, Wallpaper.textMuted.b, 0.62)
        : palette.textSubtle

    // ── Acentos ─────────────────────────────────────────────────
    readonly property color accent:      Settings.accent !== ""
        ? Settings.accent
        : wallpaperActive ? Wallpaper.accent : palette.accent
    readonly property color accentAlt:   wallpaperActive ? Wallpaper.accentAlt : palette.accentAlt
    readonly property color green:       palette.green
    readonly property color yellow:      palette.yellow
    readonly property color orange:      palette.orange
    readonly property color red:         palette.red
    readonly property color cyan:        palette.cyan
    readonly property color teal:        palette.teal

    // ── Transparencias ───────────────────────────────────────────
    readonly property color bgTransparent: Qt.rgba(bg.r, bg.g, bg.b, Math.max(0, Math.min(1, Settings.barOpacity)))
    readonly property color overlayDim:    Qt.rgba(0, 0, 0, 0.45)
    readonly property color menuSurface:   Qt.rgba(bgFloat.r, bgFloat.g, bgFloat.b,
        Math.max(0.3, Math.min(1, Settings.menuOpacity)))
    readonly property color panelSurface:  Qt.rgba(bgFloat.r, bgFloat.g, bgFloat.b,
        Math.max(0.3, Math.min(1, Settings.panelOpacity)))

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
    readonly property int radiusSm:       Math.max(6, Math.round(Settings.radius * 0.6))
    readonly property int radiusLg:       Settings.radius + 8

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
}
