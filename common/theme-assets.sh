#!/usr/bin/env bash
# Baixa os ícones e o cursor em ~/.local/share/icons, iguais em qualquer
# desktop: Slot-Dark-Icons, Slot-Dark-Tray (Slot com a bandeja do Papirus-Dark)
# e o cursor Catppuccin Mocha Sapphire. Só instala; quem aplica é o desktop
# (desktop/kde/theme.sh no KDE, Configurações no COSMIC).
#
# Uso: ./common/theme-assets.sh   (BACKUP=<dir> guarda o Slot anterior antes de trocar)
set -euo pipefail

icons="$HOME/.local/share/icons"

echo "== Ícones Slot-Dark-Icons (L4ki/Slot-Plasma-Themes)"
icons_commit=ac0382d7bf096d4e061934691cd5f4543b02aac4
slot_src="${XDG_CACHE_HOME:-$HOME/.cache}/dotfiles/src/Slot-Plasma-Themes"
if [[ ! -d $slot_src/.git ]]; then
    git clone --quiet --filter=blob:none --no-checkout https://github.com/L4ki/Slot-Plasma-Themes "$slot_src"
fi
git -C "$slot_src" sparse-checkout set "Slot Icons Themes/Slot-Dark-Icons"
git -C "$slot_src" fetch --quiet origin "$icons_commit" 2>/dev/null || true
git -C "$slot_src" checkout --quiet "$icons_commit"
icons_dst="$icons/Slot-Dark-Icons"
if [[ -e $icons_dst ]]; then
    if [[ -n ${BACKUP:-} ]]; then mkdir -p "$BACKUP/.local/share/icons"; cp -a "$icons_dst" "$BACKUP/.local/share/icons/"; fi
    rm -rf "$icons_dst"
fi
mkdir -p "$icons"
cp -a "$slot_src/Slot Icons Themes/Slot-Dark-Icons" "$icons_dst"
gtk-update-icon-cache -f -t "$icons_dst" >/dev/null 2>&1 || true

# Bandeja com os ícones de painel do Papirus-Dark (arredondados); o resto
# herda do Slot-Dark-Icons. Os diretórios são links para o Papirus do sistema.
tray="$icons/Slot-Dark-Tray"
papirus=/usr/share/icons/Papirus-Dark
if [[ -d $papirus/22x22/panel ]]; then
    mkdir -p "$tray"
    dirs=()
    for size in 16 22 24; do
        [[ -d $papirus/${size}x${size}/panel ]] || continue
        mkdir -p "$tray/${size}x${size}"
        ln -sfn "$papirus/${size}x${size}/panel" "$tray/${size}x${size}/panel"
        dirs+=("${size}x${size}/panel")
    done
    {
        printf '[Icon Theme]\nName=Slot-Dark-Tray\nComment=Slot-Dark-Icons com bandeja Papirus-Dark\n'
        # Temas ausentes na herança são ignorados: breeze só existe no KDE, Cosmic só no COSMIC.
        printf 'Inherits=Slot-Dark-Icons,Papirus-Dark,breeze-dark,breeze,Cosmic,Adwaita,hicolor\n'
        printf 'Directories=%s\n' "$(IFS=,; echo "${dirs[*]}")"
        for d in "${dirs[@]}"; do
            printf '\n[%s]\nContext=Status\nSize=%s\nType=Fixed\n' "$d" "${d%%x*}"
        done
    } > "$tray/index.theme"
else
    echo "aviso: Papirus-Dark não instalado; sem Slot-Dark-Tray (use Slot-Dark-Icons)." >&2
    rm -rf "$tray"
fi

echo "== Cursor Catppuccin Mocha Sapphire (catppuccin/cursors v2.0.0)"
cursor=catppuccin-mocha-sapphire-cursors
cursor_sha=33f47ba605bde24b5f5369bfa9575e06d507cc09db77bdefb06f873519cd011a
if [[ ! -f $icons/$cursor/index.theme ]]; then
    tmpc="$(mktemp -d)"
    curl -fsSL -o "$tmpc/c.zip" "https://github.com/catppuccin/cursors/releases/download/v2.0.0/$cursor.zip"
    echo "$cursor_sha  $tmpc/c.zip" | sha256sum -c --quiet
    unzip -q "$tmpc/c.zip" -d "$icons/"
    rm -rf "$tmpc"
fi
