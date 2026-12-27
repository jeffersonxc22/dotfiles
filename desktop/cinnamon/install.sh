#!/usr/bin/env bash
# Parte de interface do Cinnamon, independente da distro: ícones Hatter-Tela e
# cursor Future (os mesmos do GNOME), 10 áreas de trabalho, atalhos, fontes,
# papel de parede e kitty como terminal padrão. Roda depois de
# distro/<distro>/install.sh; o ./install.sh chama os dois nessa ordem.
#
# Uso: ./install.sh desktop   (dentro da sessão Cinnamon; idempotente)
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
# shellcheck source=../../common/ui.sh
source "$repo/common/ui.sh"
# shellcheck source=../../common/common.sh
source "$repo/common/common.sh"
[[ $EUID -ne 0 ]] || { echo "Rode como usuário normal (sem sudo)." >&2; exit 1; }
[[ ${XDG_CURRENT_DESKTOP:-} == *Cinnamon* ]] \
    || { echo "ERRO: rode dentro de uma sessão Cinnamon (o gsettings grava no dconf da sessão)." >&2; exit 1; }
UI_COMPACT=1 ui_banner 3 "Cinnamon: tema, atalhos e áreas de trabalho"
sudo -v
trap 'ui_fail $?' ERR

step 1 "Pacotes do Cinnamon nesta distro (desktop/cinnamon/packages.$ID.txt)"
mapfile -t packages < <(desktop_package_list cinnamon)
pkg_install "${packages[@]}"
# Vicinae (launcher no lugar do menu) só existe no AUR; nas outras distros o menu fica.
[[ $ID != cachyos ]] || paru -S --needed --noconfirm vicinae-bin

step 2 "Ícones, cursor e tema (scripts de desktop/gnome), extensões Rounded Corners e GMerry"
if [[ $ID != linuxmint ]]; then # no Linux Mint, tema e ícones são os da distro; o cursor vem no apply.sh
    "$repo/common/theme-assets.sh"
    "$repo/desktop/gnome/icons.sh"
    "$repo/common/cursor.sh"
    "$repo/desktop/gnome/gtk-theme.sh"
fi
"$repo/desktop/cinnamon/spices.sh"
"$repo/desktop/cinnamon/gmerry.sh"

step 3 "Cinnamon: áreas de trabalho, atalhos, fontes, papel de parede e terminal padrão"
"$repo/desktop/cinnamon/apply.sh" --apply
# Tela de login com o mesmo papel de parede, cor e cursor, na escala normal.
[[ $ID != linuxmint ]] || "$repo/desktop/cinnamon/linuxmint/login.sh"

ui_done "Atalhos aplicados; veja as diferenças em desktop/cinnamon/README.md."
