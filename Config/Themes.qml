pragma Singleton
import QtQuick

// Paletas incluidas con Dopamine. Cada tema expone las mismas claves que
// Colors.qml, así que se pueden agregar más sin tocar los componentes.
QtObject {
    id: root

    property var list: [
        {
            id: "tokyonight",
            name: "Tokyo Night",
            palette: {
                bg: "#1a1b26", bgAlt: "#16161e", bgFloat: "#1f2335",
                surface: "#24283b", overlay: "#292e42",
                border: "#3b4261", borderFocus: "#7aa2f7",
                text: "#c0caf5", textMuted: "#7f8bb5", textSubtle: "#565f89",
                accent: "#7aa2f7", accentAlt: "#bb9af7",
                green: "#9ece6a", yellow: "#e0af68", orange: "#ff9e64",
                red: "#f7768e", cyan: "#7dcfff", teal: "#73daca"
            }
        },
        {
            id: "catppuccin-mocha",
            name: "Catppuccin Mocha",
            palette: {
                bg: "#1e1e2e", bgAlt: "#181825", bgFloat: "#24243a",
                surface: "#313244", overlay: "#45475a",
                border: "#45475a", borderFocus: "#89b4fa",
                text: "#cdd6f4", textMuted: "#a6adc8", textSubtle: "#7f849c",
                accent: "#89b4fa", accentAlt: "#cba6f7",
                green: "#a6e3a1", yellow: "#f9e2af", orange: "#fab387",
                red: "#f38ba8", cyan: "#89dceb", teal: "#94e2d5"
            }
        },
        {
            id: "catppuccin-macchiato",
            name: "Catppuccin Macchiato",
            palette: {
                bg: "#24273a", bgAlt: "#1e2030", bgFloat: "#2a2e46",
                surface: "#363a4f", overlay: "#494d64",
                border: "#494d64", borderFocus: "#8aadf4",
                text: "#cad3f5", textMuted: "#a5adcb", textSubtle: "#8087a2",
                accent: "#8aadf4", accentAlt: "#c6a0f6",
                green: "#a6da95", yellow: "#eed49f", orange: "#f5a97f",
                red: "#ed8796", cyan: "#91d7e3", teal: "#8bd5ca"
            }
        },
        {
            id: "nord",
            name: "Nord",
            palette: {
                bg: "#2e3440", bgAlt: "#272c36", bgFloat: "#3b4252",
                surface: "#434c5e", overlay: "#4c566a",
                border: "#4c566a", borderFocus: "#88c0d0",
                text: "#eceff4", textMuted: "#aeb8c8", textSubtle: "#7b869a",
                accent: "#88c0d0", accentAlt: "#b48ead",
                green: "#a3be8c", yellow: "#ebcb8b", orange: "#d08770",
                red: "#bf616a", cyan: "#8fbcbb", teal: "#8fbcbb"
            }
        },
        {
            id: "gruvbox",
            name: "Gruvbox Dark",
            palette: {
                bg: "#282828", bgAlt: "#1d2021", bgFloat: "#32302f",
                surface: "#3c3836", overlay: "#504945",
                border: "#504945", borderFocus: "#83a598",
                text: "#ebdbb2", textMuted: "#bdae93", textSubtle: "#928374",
                accent: "#83a598", accentAlt: "#d3869b",
                green: "#b8bb26", yellow: "#fabd2f", orange: "#fe8019",
                red: "#fb4934", cyan: "#8ec07c", teal: "#8ec07c"
            }
        },
        {
            id: "dracula",
            name: "Dracula",
            palette: {
                bg: "#282a36", bgAlt: "#21222c", bgFloat: "#30323f",
                surface: "#44475a", overlay: "#4d5066",
                border: "#6272a4", borderFocus: "#bd93f9",
                text: "#f8f8f2", textMuted: "#a8a9b8", textSubtle: "#6272a4",
                accent: "#bd93f9", accentAlt: "#ff79c6",
                green: "#50fa7b", yellow: "#f1fa8c", orange: "#ffb86c",
                red: "#ff5555", cyan: "#8be9fd", teal: "#8be9fd"
            }
        },
        {
            id: "rose-pine",
            name: "Rosé Pine",
            palette: {
                bg: "#191724", bgAlt: "#1f1d2e", bgFloat: "#26233a",
                surface: "#26233a", overlay: "#403d52",
                border: "#403d52", borderFocus: "#c4a7e7",
                text: "#e0def4", textMuted: "#908caa", textSubtle: "#6e6a86",
                accent: "#c4a7e7", accentAlt: "#ebbcba",
                green: "#9ccfd8", yellow: "#f6c177", orange: "#ebbcba",
                red: "#eb6f92", cyan: "#9ccfd8", teal: "#31748f"
            }
        },
        {
            id: "onedark",
            name: "One Dark",
            palette: {
                bg: "#282c34", bgAlt: "#21252b", bgFloat: "#2c313a",
                surface: "#3a3f4b", overlay: "#3e4451",
                border: "#4b5263", borderFocus: "#61afef",
                text: "#abb2bf", textMuted: "#828997", textSubtle: "#5c6370",
                accent: "#61afef", accentAlt: "#c678dd",
                green: "#98c379", yellow: "#e5c07b", orange: "#d19a66",
                red: "#e06c75", cyan: "#56b6c2", teal: "#56b6c2"
            }
        },
        {
            id: "kanagawa",
            name: "Kanagawa",
            palette: {
                bg: "#1f1f28", bgAlt: "#16161d", bgFloat: "#2a2a37",
                surface: "#2a2a37", overlay: "#363646",
                border: "#54546d", borderFocus: "#7e9cd8",
                text: "#dcd7ba", textMuted: "#a6a69c", textSubtle: "#727169",
                accent: "#7e9cd8", accentAlt: "#957fb8",
                green: "#98bb6c", yellow: "#e6c384", orange: "#ffa066",
                red: "#e46876", cyan: "#7fb4ca", teal: "#7aa89f"
            }
        },
        {
            id: "everforest",
            name: "Everforest",
            palette: {
                bg: "#2d353b", bgAlt: "#232a2e", bgFloat: "#343f44",
                surface: "#3d484d", overlay: "#475258",
                border: "#475258", borderFocus: "#a7c080",
                text: "#d3c6aa", textMuted: "#9da9a0", textSubtle: "#7a8478",
                accent: "#a7c080", accentAlt: "#d699b6",
                green: "#a7c080", yellow: "#dbbc7f", orange: "#e69875",
                red: "#e67e80", cyan: "#83c092", teal: "#83c092"
            }
        }
    ]

    property var accentPresets: [
        { name: "Azul",    value: "#7aa2f7" },
        { name: "Violeta", value: "#bb9af7" },
        { name: "Rosa",    value: "#f7768e" },
        { name: "Verde",   value: "#9ece6a" },
        { name: "Amarillo", value: "#e0af68" },
        { name: "Naranja", value: "#ff9e64" },
        { name: "Cian",    value: "#7dcfff" },
        { name: "Turquesa", value: "#73daca" }
    ]

    function get(id) {
        for (const theme of root.list)
            if (theme.id === id) return theme.palette
        return root.list[0].palette
    }

    function name(id) {
        for (const theme of root.list)
            if (theme.id === id) return theme.name
        return root.list[0].name
    }
}
