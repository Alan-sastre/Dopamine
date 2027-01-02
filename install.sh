#!/usr/bin/env bash
# Instala Dopamine en Arch, CachyOS y derivadas: paquetes, arranque, atajos y
# desenfoque. Se puede ejecutar varias veces sin duplicar nada.
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
hypr_dir="${XDG_CONFIG_HOME:-$HOME/.config}/hypr"
main="$hypr_dir/hyprland.lua"
module="$hypr_dir/dopamine.lua"
stamp="$(date +%Y%m%d-%H%M%S)"

# Hyprland solo lee la configuración en Lua desde las versiones recientes.
required=(
    'quickshell>=0.3.2' 'hyprland>=0.57' python qt6-svg qt6-imageformats
    pipewire wireplumber libpulse upower
    ttf-jetbrains-mono-nerd adwaita-fonts noto-fonts-emoji
    imagemagick awww grim wl-clipboard libnotify xdg-utils zenity
)
# Cada uno activa una función; sin él, el resto sigue funcionando.
extras=(
    gpu-screen-recorder ffmpeg                    # grabar la pantalla
    mpvpaper                                      # fondos de vídeo (con ffmpeg)
    tesseract tesseract-data-spa tesseract-data-eng  # copiar texto de la pantalla
    hyprsunset hyprlock                           # luz nocturna y bloqueo
    networkmanager bluez bluez-utils power-profiles-daemon  # centro de control
    brightnessctl fd gtk4                         # brillo, buscar archivos y emojis
    pacman-contrib                                # aviso de actualizaciones
    sound-theme-freedesktop                       # sonido de las notificaciones
)

say() { printf '\n\033[1m%s\033[0m\n' "$*"; }
warn() { printf '\033[33mAviso:\033[0m %s\n' "$*"; }
die() { printf '\033[31mError:\033[0m %s\n' "$*" >&2; exit 1; }

# Sin respuesta (por ejemplo, sin terminal) cuenta como «no».
confirm() {
    local answer=n
    read -r -p "$1 [S/n] " answer || answer=n
    [[ -z "$answer" || "$answer" =~ ^[sSyY] ]]
}

install_packages() {
    local missing
    # pacman -T acepta equivalentes, como quickshell-git, y sale con error si falta algo.
    mapfile -t missing < <(pacman -T "$@" || true)
    if ((${#missing[@]} == 0)); then
        echo "Ya está todo instalado."
        return
    fi
    echo "Faltan: ${missing[*]}"
    # pacman -S no entiende «>=»: se le pasa solo el nombre.
    sudo pacman -S --needed "${missing[@]%%[<>=]*}"
}

# Con un solo nombre desconocido, pacman no instala ninguno: se apartan antes.
install_extras() {
    local package available=()
    for package in "${extras[@]}"; do
        if pacman -T "$package" > /dev/null || pacman -Si "$package" &> /dev/null; then
            available+=("$package")
        else
            warn "$package no está en tus repositorios; búscalo en AUR si lo quieres."
        fi
    done
    install_packages "${available[@]}"
}

# hyprland.lua sin las líneas comentadas.
active_config() { sed '/^[[:space:]]*--/d' "$main"; }

write_module() {
    local wallpaper=""
    if ! grep -qE 'awww|swww|hyprpaper|swaybg|mpvpaper' <<< "$config"; then
        wallpaper='
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd("sleep 1 && awww restore")'
    fi
    cat <<EOF
-- Generado por install.sh de Dopamine. Al repetir la instalación se reescribe.
local shell = "qs -p '$repo'"

hl.on("hyprland.start", function()$wallpaper
    hl.exec_cmd(shell)
end)

-- Se suelta antes cada tecla: si ya tenía otra acción, se ejecutarían las dos.
local function bind(keys, call, options)
    hl.unbind(keys)
    hl.bind(keys, hl.dsp.exec_cmd(shell .. " ipc call " .. call), options)
end

bind("SUPER + A", "launcher toggle")
bind("SUPER + period", "launcher section emojis")
bind("SUPER + Tab", "overview toggle")
bind("SUPER + N", "island openPanel notifications")
bind("SUPER + P", "capture select")
bind("Print", "capture screen")
bind("SUPER + SHIFT + P", "capture record")
bind("SUPER + SHIFT + T", "capture text")
bind("XF86AudioNext", "media next", { locked = true })
bind("XF86AudioPause", "media toggle", { locked = true })
bind("XF86AudioPlay", "media toggle", { locked = true })
bind("XF86AudioPrev", "media previous", { locked = true })

for _, name in ipairs({ "bar", "island", "launcher", "notification-popup", "popover" }) do
    hl.layer_rule({
        name = "dopamine-" .. name .. "-blur",
        match = { namespace = "^dopamine-" .. name .. "\$" },
        blur = true,
        ignore_alpha = 0.4,
    })
end
EOF
}

configure_hyprland() {
    if [[ ! -e "$main" ]]; then
        [[ -r /usr/share/hypr/hyprland.lua ]] || die "No encuentro la configuración de ejemplo de Hyprland."
        mkdir -p "$hypr_dir"
        cp /usr/share/hypr/hyprland.lua "$main"
        echo "No tenías configuración: he copiado la de ejemplo de Hyprland."
        warn "Esa configuración usa kitty como terminal; instálalo o cambia «terminal» en $main."
    fi

    local config
    config="$(active_config)"
    if grep -qiE 'qs +-[pc] .*dopamine' <<< "$config"; then
        echo "Tu hyprland.lua ya arranca Dopamine: no toco nada."
        return
    fi

    echo "Atajos: SUPER + A lanzador, SUPER + . emojis, SUPER + Tab escritorios,"
    echo "SUPER + N notificaciones, SUPER + P captura, Impr Pant pantalla entera,"
    echo "SUPER + Mayús + P grabar, SUPER + Mayús + T copiar texto y teclas multimedia."
    if ! confirm "¿Añadir arranque, atajos y desenfoque? Sustituyen a los que uses en esas teclas."; then
        echo "Sin cambios en Hyprland."
        return
    fi

    local content
    content="$(write_module)"
    if [[ -e "$module" && "$(<"$module")" != "$content" ]]; then
        cp "$module" "$module.$stamp.bak"
        echo "Copia de seguridad: $module.$stamp.bak"
    fi
    printf '%s\n' "$content" > "$module"

    if ! grep -qE "require\(?[[:space:]]*[\"']dopamine[\"']" <<< "$config"; then
        cp "$main" "$main.$stamp.bak"
        echo "Copia de seguridad: $main.$stamp.bak"
        printf '\n-- Dopamine\nrequire("dopamine")\n' >> "$main"
    fi

    local other
    other="$(grep -oE '\b(swaync|mako|dunst|waybar|hyprpanel)\b' <<< "$config" | sort -u | tr '\n' ' ' || true)"
    if [[ -n "$other" ]]; then
        warn "Tu configuración también arranca: ${other% }. Quítalo para no tener dos barras ni dos gestores de notificaciones."
    fi
}

create_wallpaper_dir() {
    local pictures="$HOME/Pictures"
    [[ -d "$HOME/Imágenes" ]] && pictures="$HOME/Imágenes"
    mkdir -p "$pictures/Wallpapers"
    echo "Pon tus fondos en $pictures/Wallpapers"
}

((EUID != 0)) || die "Ejecútalo con tu usuario, sin sudo."
command -v pacman > /dev/null || die "Este instalador es para Arch, CachyOS y derivadas."
# La ruta acaba dentro de una orden y de una cadena de Lua.
[[ "$repo" != *[\'\"\\\`\$]* ]] || die "Mueve el proyecto a una ruta sin comillas, barras invertidas ni «\$»."

say "Paquetes necesarios"
install_packages "${required[@]}"

say "Paquetes opcionales"
echo "Grabar, copiar texto, luz nocturna, bloqueo, Wi-Fi, Bluetooth, energía, brillo y archivos."
if confirm "¿Instalar los que falten?"; then
    install_extras || warn "No se han instalado los opcionales; el resto continúa."
fi

say "Hyprland"
configure_hyprland

say "Fondos de pantalla"
create_wallpaper_dir

say "Listo"
echo "Cierra la sesión y vuelve a entrar en Hyprland, o arráncalo ahora con:"
echo "qs -p '$repo'"
