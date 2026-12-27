#!/usr/bin/env bash
# Cursor Future na sessão do Linux Mint: instala o tema (common/cursor.sh), completa os nomes
# que faltam nele, aplica nas chaves do Cinnamon e do GNOME e exporta XCURSOR_THEME no login.
# O apply.sh chama este script; o tamanho (20) fica lá. A tela de login é o login.sh.
#
# Uso: ./desktop/cinnamon/linuxmint/cursor.sh   (dentro da sessão; idempotente; sem sudo)
set -euo pipefail
repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
theme=Future-cursors
cursors="$HOME/.local/share/icons/$theme/cursors"

"$repo/common/cursor.sh"

# O tema não traz estes nomes, que o Muffin, o GTK, o Qt e o Electron pedem; sem eles aparece o
# cursor de outro tema ao redimensionar.
while read -r name target; do
    [[ -e $cursors/$name ]] || ln -s "$target" "$cursors/$name"
done <<'LINKS'
ew-resize size_hor
size-hor size_hor
ns-resize size_ver
size-ver size_ver
double_arrow size_ver
all-resize size_all
bd_double_arrow size_fdiag
fd_double_arrow size_bdiag
top_left_arrow default
sb_left_arrow left-arrow
sb_right_arrow right-arrow
sb_up_arrow up-arrow
sb_down_arrow down-arrow
X_cursor x-cursor
tcross color-picker
dnd-link alias
dnd-ask dnd-copy
dnd_no_drop no-drop
LINKS

# A libXcursor do Mint (Muffin, XWayland, programas X11) procura em ~/.icons, não em ~/.local/share/icons.
mkdir -p "$HOME/.icons"
[[ -e $HOME/.icons/$theme ]] || ln -s "../.local/share/icons/$theme" "$HOME/.icons/$theme"

# O portal, o GTK e o libadwaita (também em Flatpak e na sessão GNOME) leem o schema do GNOME.
for schema in org.cinnamon.desktop.interface org.gnome.desktop.interface; do
    gsettings set "$schema" cursor-theme "$theme"
done

# A sessão do lightdm não lê ~/.config/environment.d; lê ~/.xsessionrc, também em Wayland, e
# repassa ao systemd e ao D-Bus. Sem XCURSOR_SIZE de propósito: o XWayland desenha no dobro e
# usa 40 (Xresources); a variável em 20 deixaria o cursor pela metade nos programas X11.
rc="$HOME/.xsessionrc" mark='# dotfiles: cursor (desktop/cinnamon/linuxmint/cursor.sh)'
if ! grep -qsxF "$mark" "$rc"; then
    [[ ! -e $rc ]] || cp "$rc" "$rc.antes-dotfiles-$(date +%s)"
    cat >>"$rc" <<EOF
$mark
XCURSOR_THEME="\$(gsettings get org.cinnamon.desktop.interface cursor-theme 2>/dev/null | tr -d "'")"
if [ -n "\$XCURSOR_THEME" ]; then export XCURSOR_THEME; else unset XCURSOR_THEME; fi
EOF
fi
