#!/usr/bin/env bash
# Entrada única. Roda, nesta ordem:
#   1. distro/<distro>/install.sh    pacotes, drivers, shell, dotfiles e programas
#   2. desktop/<desktop>/install.sh  tema, atalhos e áreas de trabalho da interface
#   3. common/verify.sh              conferência
# A distro vem do ID de /etc/os-release e o desktop da sessão gráfica atual
# (XDG_CURRENT_DESKTOP), então as duas partes são independentes: o mesmo
# desktop/gnome serve a qualquer distro e a mesma distro a qualquer desktop.
#
# Uso: ./install.sh [distro|desktop|verify]   (sem argumento: tudo; dentro da sessão gráfica)
set -euo pipefail
repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common/env.sh
source "$repo/common/env.sh"
desktop="$(dotfiles_desktop)"
part="${1:-all}"

available() { find "$repo/$1" -mindepth 1 -maxdepth 1 -type d -printf '%f ' | sort; }

run_distro() {
    [[ -x $repo/distro/$ID/install.sh ]] \
        || { echo "ERRO: sem instalador para a distro '$ID' (existem: $(available distro))." >&2; exit 1; }
    "$repo/distro/$ID/install.sh"
}

run_desktop() {
    if [[ -x $repo/desktop/$desktop/install.sh ]]; then
        "$repo/desktop/$desktop/install.sh"
    else
        echo "aviso: sem configuração para o desktop '${XDG_CURRENT_DESKTOP:-desconhecido}' (existem: $(available desktop)); pulei essa parte." >&2
    fi
}

case $part in
    all)
        run_distro
        run_desktop
        "$repo/common/verify.sh" || true
        ;;
    distro) run_distro ;;
    desktop) run_desktop ;;
    verify) "$repo/common/verify.sh" ;;
    *) echo "Uso: ./install.sh [distro|desktop|verify]" >&2; exit 1 ;;
esac
