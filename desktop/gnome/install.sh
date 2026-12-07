#!/usr/bin/env bash
# Parte de interface do GNOME, independente da distro: ícones Hatter-Tela, cursor
# Future, 10 áreas de trabalho, atalhos, fontes, papel de parede, kitty
# como terminal padrão, extensões do Shell e GSConnect. Roda depois de distro/<distro>/install.sh (precisa de
# kitty, fontes e dos dotfiles já no lugar); o ./install.sh chama os dois nessa ordem.
#
# Uso: ./install.sh desktop   (dentro da sessão GNOME; idempotente)
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
# shellcheck source=../../common/ui.sh
source "$repo/common/ui.sh"
# shellcheck source=../../common/common.sh
source "$repo/common/common.sh"
[[ $EUID -ne 0 ]] || { echo "Rode como usuário normal (sem sudo)." >&2; exit 1; }
[[ ${XDG_CURRENT_DESKTOP:-} == *GNOME* ]] \
    || { echo "ERRO: rode dentro de uma sessão GNOME (o gsettings grava no dconf da sessão)." >&2; exit 1; }
UI_COMPACT=1 ui_banner 5 "GNOME: tema, atalhos, áreas de trabalho e GSConnect"
sudo -v
trap 'ui_fail $?' ERR
export PATH="$HOME/.local/bin:$PATH"

step 1 "Pacotes do GNOME nesta distro (desktop/gnome/packages.$ID.txt)"
mapfile -t packages < <(desktop_package_list gnome)
pkg_install "${packages[@]}"
# Vicinae (launcher em Meta+Espaço) só existe no AUR; nas outras distros fica a visão geral.
[[ $ID != cachyos ]] || paru -S --needed --noconfirm vicinae-bin

step 2 "Ícones Hatter com as pastas do Tela e cursor Future"
"$repo/common/theme-assets.sh"
"$repo/desktop/gnome/icons.sh"
"$repo/desktop/gnome/cursor.sh"

step 3 "GNOME: áreas de trabalho, atalhos, fontes, papel de parede e terminal padrão"
"$repo/desktop/gnome/apply.sh" --apply

step 4 "Extensões do GNOME Shell, texto preto na barra superior e GMerry (gaps e tiling)"
"$repo/desktop/gnome/extensions.sh"
"$repo/desktop/gnome/panel-text.sh"
"$repo/desktop/gnome/gmerry.sh"

step 5 "GSConnect (KDE Connect): extensão, firewall e área de transferência"
"$repo/desktop/gnome/gsconnect.sh"

ui_done "O GMerry (tiling) carrega no próximo login; Meta+T ou o ícone do barco na barra o desligam (ver ~/Áreas/gmerry/README.md)."
