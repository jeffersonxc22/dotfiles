#!/usr/bin/env bash
# Detecta distro, desktop e shell. Só define variáveis e funções (sem set -e):
# é sourced por install.sh, deploy.sh, verify.sh e lib.sh.
#
#   $ID                 distro, de /etc/os-release (fedora, pop, linuxmint, cachyos, omarchy)
#   dotfiles_desktop    kde | cosmic | gnome | cinnamon | omarchy | none, pela sessão gráfica atual
#   dotfiles_shell      shell de uso na distro (fish no CachyOS e no Omarchy, zsh nas outras)
#   home_packages       pacotes Stow de home/ que valem para esta máquina

# shellcheck disable=SC1091
. /etc/os-release

dotfiles_desktop() {
    # O Omarchy é distro e interface de uma vez: o ~/.config/hypr dele carrega os
    # defaults do próprio Omarchy, então não serve a um Hyprland de outra distro.
    if [[ $ID == omarchy && -z ${DOTFILES_DESKTOP:-} ]]; then echo omarchy; return; fi
    case "${DOTFILES_DESKTOP:-${XDG_CURRENT_DESKTOP:-}}" in
        *KDE* | kde) echo kde ;;
        *COSMIC* | cosmic) echo cosmic ;;
        *GNOME* | gnome) echo gnome ;;
        *Cinnamon* | cinnamon) echo cinnamon ;;
        omarchy) echo omarchy ;;
        *) echo none ;;
    esac
}

dotfiles_shell() {
    # O CachyOS já vem com fish configurado pela distro; mantemos.
    # No Omarchy o fish é o shell que o kitty abre; o shell de login continua o
    # bash da distro (a sessão e os scripts dela dependem dele).
    case $ID in
        cachyos | omarchy) echo fish ;;
        *) echo zsh ;;
    esac
}

home_packages() {
    # No Omarchy, nvim, kitty e starship ficam com a distro: ela gera as cores
    # deles a partir do tema ativo e os pacotes daqui fixariam o Catppuccin.
    if [[ $ID == omarchy ]]; then printf '%s\n' git mise fontconfig bash fish; return; fi
    echo nvim starship git mise "$(dotfiles_shell)" | tr " " "\n"
    # O fontconfig troca a fonte padrão pela Inter; no Linux Mint fica a da distro.
    [[ $ID == linuxmint ]] || echo fontconfig
    # No COSMIC e no Linux Mint o terminal é o que já vem; nos outros é o kitty.
    [[ $(dotfiles_desktop) == cosmic || $ID == linuxmint ]] || echo kitty
}
