#!/usr/bin/env bash
# Parte de distro do CachyOS. A distro já entrega kernel, driver NVIDIA,
# mirrors, snapper e o fish configurado (cachyos-fish-config): nada disso é
# tocado. Aqui só entra o que falta, sempre pelo pacman (repositórios do
# CachyOS/Arch) e, sem pacote oficial, pelo Flatpak ou pelo instalador do projeto.
# O que é da interface (tema, atalhos) fica em desktop/<desktop>/install.sh e
# roda depois, chamado pelo ./install.sh.
#
# Uso: ./install.sh   (escolhe este script no CachyOS)
#
# Roda como usuário normal (pede sudo quando precisa) e é idempotente.
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
# shellcheck source=../../common/ui.sh
source "$repo/common/ui.sh"
# shellcheck source=../../common/common.sh
source "$repo/common/common.sh"
[[ $EUID -ne 0 ]] || { echo "Rode como usuário normal (sem sudo)." >&2; exit 1; }
[[ $ID == cachyos ]] || { echo "ERRO: este script é para CachyOS." >&2; exit 1; }
ui_banner 10
sudo -v
trap 'ui_fail $?' ERR
mkdir -p "$HOME/.local/bin"
export PATH="$HOME/.local/bin:$PATH"

step 1 "Atualizando o sistema"
sudo pacman -Syu --noconfirm

step 2 "Pacotes (common/packages.txt + distro/cachyos/packages.txt)"
mapfile -t packages < <(package_list cachyos)
pkg_install "${packages[@]}"
# kitty é o único terminal. O GLib abre apps Terminal=true (bandeja do Cachy-Update)
# pelo xdg-terminal-exec, que lê esta lista; sem ele o GLib não conhece o kitty.
echo kitty.desktop > "$HOME/.config/xdg-terminals.list"
gsettings set org.cinnamon.desktop.default-applications.terminal exec kitty 2>/dev/null || true
for p in alacritty ptyxis; do
    if pacman -Qq "$p" >/dev/null 2>&1; then sudo pacman -Rns --noconfirm "$p"; fi
done

step 3 "NVIDIA Container Toolkit + CDI para Podman (se houver GPU NVIDIA)"
# O driver já vem da distro; o toolkit tem pacote oficial e o script comum só configura o CDI.
if lspci -nn | grep -qE '\[03(00|02)\]: .*\[10de:'; then pkg_install nvidia-container-toolkit; fi
"$repo/common/nvidia-container-toolkit.sh"

step 4 "fish (da distro) como shell e tema do bat"
# Não troca o shell: só confere. O config.fish da distro fica como está;
# os dotfiles entram por conf.d/ e functions/ (home/fish).
[[ $(getent passwd "$USER" | cut -d: -f7) == */fish ]] \
    || ui_warn "o shell de login não é o fish; para trocar: chsh -s $(command -v fish)"
setup_bat_theme

step 5 "Stow dos dotfiles"
"$repo/deploy.sh"

step 6 "Ferramentas do mise (home/mise/.config/mise/config.toml)"
mise install

step 7 "Programas: Firefox (padrão), Slack, Claude Code, Claude Desktop, Cursor, Antigravity e Obsidian"
default_browser_firefox
# Repositório do CachyOS.
pkg_install claude-code claude-desktop cursor-bin
# Slack: Flatpak do Flathub (não há pacote nos repositórios).
if ! flatpak info com.slack.Slack >/dev/null 2>&1; then
    flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    flatpak install --user -y --noninteractive flathub com.slack.Slack
fi
install_editors
install_obsidian
# shortcut: o Orca só publica .deb/.rpm; sem pacote para Arch, fica de fora até haver um.
ui_warn "Orca não é instalado no CachyOS (sem pacote oficial); veja https://orca.dev/download"

step 8 "Teclado (keyd, pacote da distro)"
KEYD_FROM_DISTRO=1 "$repo/common/keyd.sh"

step 9 "Pastas padrão da home"
"$repo/common/home.sh"

step 10 "Tailscale"
sudo systemctl enable --now tailscaled
# O ufw do CachyOS bloqueia a entrada: libera só o que chega pela interface do Tailscale.
if command -v ufw >/dev/null; then sudo ufw allow in on tailscale0 >/dev/null; fi
# O login abre um link no navegador; fica para você.
tailscale status >/dev/null 2>&1 || ui_warn "Tailscale sem login: rode 'sudo tailscale up' e abra o link."

ui_done "Abra um terminal novo para valer o fish com os dotfiles."
