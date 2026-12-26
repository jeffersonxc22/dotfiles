#!/usr/bin/env bash
# Parte de distro do Omarchy. A distro já entrega kernel, driver NVIDIA, bash
# configurado, Neovim, kitty, starship, Docker, Chrome e Obsidian: nada disso é tocado
# nem substituído. Aqui só entra o que falta, pelo pacman (repositórios do
# Omarchy/Arch) e, sem pacote, pelo instalador do projeto.
# Não usa nada de distro/cachyos: só common/ e esta pasta.
# O que é da interface (Hyprland, teclados, capturas) fica em
# desktop/omarchy/install.sh e roda depois, chamado pelo ./install.sh.
#
# Uso: ./install.sh   (escolhe este script no Omarchy)
#
# Roda como usuário normal (pede sudo quando precisa) e é idempotente.
# Não atualiza o sistema: isso é do `omarchy update`, que faz snapshot e migrações.
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
# shellcheck source=../../common/ui.sh
source "$repo/common/ui.sh"
# shellcheck source=../../common/common.sh
source "$repo/common/common.sh"
[[ $EUID -ne 0 ]] || { echo "Rode como usuário normal (sem sudo)." >&2; exit 1; }
[[ $ID == omarchy ]] || { echo "ERRO: este script é para Omarchy." >&2; exit 1; }
ui_banner 8
sudo -v
trap 'ui_fail $?' ERR
mkdir -p "$HOME/.local/bin"
export PATH="$HOME/.local/bin:$PATH"

step 1 "Pacotes (common/packages.txt + distro/omarchy/packages.txt)"
mapfile -t packages < <(package_list omarchy)
pkg_install "${packages[@]}"

step 2 "NVIDIA Container Toolkit + runtime nvidia no Docker (se houver GPU NVIDIA)"
# Contêiner aqui é o Docker da distro (docker.socket já ativo), não o Podman.
# O driver já vem da distro e o toolkit tem pacote oficial; o script comum
# registra o runtime nvidia em /etc/docker/daemon.json.
if lspci -nn | grep -qE '\[03(00|02)\]: .*\[10de:'; then pkg_install nvidia-container-toolkit; fi
"$repo/common/nvidia-container-toolkit.sh"
# Docker sem sudo: o Omarchy deixa o usuário fora do grupo docker de fábrica (o
# grupo equivale a root sem senha); aqui a escolha é entrar nele. É o mesmo que
# `omarchy setup security sudoless docker` faz, sem as perguntas. Só vale depois
# de reiniciar; para desfazer: omarchy-remove-security-sudoless-docker.
if ! id -nG "$USER" | grep -qw docker; then
    sudo usermod -aG docker "$USER"
    omarchy-state set reboot-required 2>/dev/null || true
    ui_warn "usuário adicionado ao grupo docker: o docker sem sudo vale depois de reiniciar."
fi

step 3 "bash (da distro), fish e kitty com os dotfiles por cima"
# O ~/.bashrc é o do Omarchy e fica como está; só ganha a linha que carrega home/bash.
bashrc="$HOME/.bashrc"
hook='[[ -r ~/.config/bash/dotfiles.bash ]] && source ~/.config/bash/dotfiles.bash'
grep -qxF "$hook" "$bashrc" 2>/dev/null || printf '\n# Dotfiles (home/bash)\n%s\n' "$hook" >>"$bashrc"

# O kitty vira o terminal padrão (Meta+Enter). O ~/.config/kitty/kitty.conf é o
# do Omarchy (criado aqui se faltar) e só ganha a linha que carrega o cursor
# com rastro de desktop/omarchy/home/.config/kitty/dotfiles.conf.
kittyconf="$HOME/.config/kitty/kitty.conf"
[[ -e $kittyconf ]] || { mkdir -p "$HOME/.config/kitty"; cp "${OMARCHY_PATH:-/usr/share/omarchy}/config/kitty/kitty.conf" "$kittyconf"; }
grep -qxF 'include dotfiles.conf' "$kittyconf" || printf '\n# Dotfiles (cursor com rastro)\ninclude dotfiles.conf\n' >>"$kittyconf"
[[ $(xdg-terminal-exec --print-id 2>/dev/null) == kitty.desktop ]] || omarchy default terminal kitty

step 4 "Stow dos dotfiles"
"$repo/deploy.sh"

step 5 "Ferramentas do mise (home/mise/.config/mise/config.toml)"
mise install

step 6 "Programas: Slack, Claude Code, Claude Desktop, Cursor, Antigravity, Obsidian e ZapZap"
# O navegador padrão é o Chrome que a distro instala: não é trocado.
[[ $(xdg-settings get default-web-browser 2>/dev/null) != *firefox* ]] \
    || ui_warn "o navegador padrão é o Firefox; para voltar ao Chrome: omarchy default browser chrome"
pkg_install claude-code claude-desktop cursor-bin slack-desktop obsidian
install_editors
# ZapZap (WhatsApp): Flatpak do Flathub, não há pacote nos repositórios. O
# flatpak vem de common/packages.txt; o Flathub entra como remoto do usuário.
if ! flatpak info com.rtosta.zapzap >/dev/null 2>&1; then
    flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    flatpak install --user -y --noninteractive flathub com.rtosta.zapzap
fi

step 7 "Pastas padrão da home"
"$repo/common/home.sh"

step 8 "Tailscale"
sudo systemctl enable --now tailscaled
# O ufw do Omarchy bloqueia a entrada: libera só o que chega pela interface do Tailscale.
if command -v ufw >/dev/null; then sudo ufw allow in on tailscale0 >/dev/null; fi
# O login abre um link no navegador; fica para você.
tailscale status >/dev/null 2>&1 || ui_warn "Tailscale sem login: rode 'sudo tailscale up' e abra o link."

ui_done "Abra um kitty novo para valer o fish com os dotfiles."
