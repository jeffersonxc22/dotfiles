#!/usr/bin/env bash
# Parte de interface do KDE Plasma, independente da distro: tema Layan +
# Catppuccin, kitty seguindo as cores do KDE, tela de login, áreas de trabalho,
# tiling Krohnkite, atalhos do KWin, efeitos, painel e monitores.
# Roda depois de distro/<distro>/install.sh (precisa de kitty, Firefox e dos
# dotfiles já no lugar); o ./install.sh chama os dois nessa ordem.
#
# Uso: ./install.sh desktop   (dentro da sessão Plasma; idempotente)
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
# shellcheck source=../../common/ui.sh
source "$repo/common/ui.sh"
# shellcheck source=../../common/common.sh
source "$repo/common/common.sh"
[[ $EUID -ne 0 ]] || { echo "Rode como usuário normal (sem sudo)." >&2; exit 1; }
busctl --user introspect org.kde.plasmashell /PlasmaShell >/dev/null 2>&1 \
    || { echo "ERRO: rode dentro de uma sessão Plasma (as etapas de tema usam o plasmashell)." >&2; exit 1; }
UI_COMPACT=1 ui_banner 5 "KDE Plasma: tema, atalhos e áreas de trabalho"
sudo -v
trap 'ui_fail $?' ERR
export PATH="$HOME/.local/bin:$PATH"

step 1 "Pacotes do KDE nesta distro (desktop/kde/packages.$ID.txt)"
mapfile -t packages < <(desktop_package_list kde)
pkg_install "${packages[@]}"

step 2 "kitty com cores seguindo o KDE"
"$repo/desktop/kde/theme.d/install-watch.sh"

step 3 "Plasma: Layan, Krohnkite, Geometry Change e tema Catppuccin"
"$repo/desktop/kde/prereqs.sh"
"$repo/desktop/kde/theme.sh"

step 4 "Tela de login"
sudo "$repo/desktop/kde/theme.d/greeter.sh"

step 5 "Plasma: áreas de trabalho, tiling Krohnkite, atalhos do KWin, efeitos e monitores"
# 10 áreas de trabalho, Krohnkite (BTree, gaps, Monocle), Geometry Change e
# wobbly windows, atalhos (Meta+1..0, Meta+Enter kitty, Meta+B Firefox...) e painel.
"$repo/desktop/kde/apply.sh" --apply
"$repo/desktop/kde/install-monitors.sh"

ui_done "Encerre a sessão e entre de novo para valer o tema em todos os apps."
