#!/usr/bin/env bash
# Detecta distro, desktop e shell. Só define variáveis e funções (sem set -e):
# é sourced por install.sh, deploy.sh, verify.sh e lib.sh.
#
#   $ID                 distro, de /etc/os-release (fedora, pop, cachyos)
#   dotfiles_desktop    kde | cosmic | gnome | cinnamon | none, pela sessão gráfica atual
#   dotfiles_shell      shell de login usado na distro (fish no CachyOS, zsh nas outras)
#   home_packages       pacotes Stow de home/ que valem para esta máquina

# shellcheck disable=SC1091
. /etc/os-release

dotfiles_desktop() {
    case "${DOTFILES_DESKTOP:-${XDG_CURRENT_DESKTOP:-}}" in
        *KDE* | kde) echo kde ;;
        *COSMIC* | cosmic) echo cosmic ;;
        *GNOME* | gnome) echo gnome ;;
        *Cinnamon* | cinnamon) echo cinnamon ;;
        *) echo none ;;
    esac
}

dotfiles_shell() {
    # O CachyOS já vem com fish configurado pela distro; mantemos.
    if [[ $ID == cachyos ]]; then echo fish; else echo zsh; fi
}

home_packages() {
    echo nvim starship git mise fontconfig "$(dotfiles_shell)" | tr " " "\n"
    # No COSMIC o terminal é o do próprio desktop; nos outros é o kitty.
    [[ $(dotfiles_desktop) == cosmic ]] || echo kitty
}
