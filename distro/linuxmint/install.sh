#!/usr/bin/env bash
# Parte de distro do Linux Mint (base Ubuntu). O Mint já entrega driver NVIDIA,
# Firefox, Flatpak com Flathub e o terminal Velocitty: nada disso é tocado. O
# navegador padrão, as pastas da home (em português) e o Claude Code (instalação
# nativa em ~/.local/bin, que se atualiza sozinha) também ficam como estão.
# O que é da interface (tema, atalhos) fica em desktop/<desktop>/install.sh e
# roda depois, chamado pelo ./install.sh.
#
# Uso: ./install.sh   (escolhe este script no Linux Mint)
#      EXTRAS="claude-desktop cursor orca" ./install.sh   (programas opcionais)
#
# Roda como usuário normal (pede sudo quando precisa) e é idempotente.
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
# shellcheck source=../../common/ui.sh
source "$repo/common/ui.sh"
# shellcheck source=../../common/common.sh
source "$repo/common/common.sh"
[[ $EUID -ne 0 ]] || { echo "Rode como usuário normal (sem sudo)." >&2; exit 1; }
[[ $ID == linuxmint && -n ${UBUNTU_CODENAME:-} ]] || { echo "ERRO: este script é para Linux Mint (base Ubuntu)." >&2; exit 1; }
for extra in ${EXTRAS:-}; do
    case $extra in
        claude-desktop | cursor | orca) ;;
        *) echo "ERRO: EXTRAS não conhece '$extra' (existem: claude-desktop cursor orca)." >&2; exit 1 ;;
    esac
done
ui_banner 12
sudo -v
trap 'ui_fail $?' ERR
mkdir -p "$HOME/.local/bin"
export PATH="$HOME/.local/bin:$PATH"
have_pkg() { [[ $(dpkg-query -W -f='${db:Status-Status}' "$1" 2>/dev/null) == installed ]]; }
extra() { [[ " ${EXTRAS:-} " == *" $1 "* ]]; }
# apt_repo <nome> <url da chave> <linha deb sem o signed-by>
apt_repo() {
    [[ -f /etc/apt/sources.list.d/$1.list ]] && return 0
    local key; key="$(mktemp)"
    curl -fsSL -o "$key" "$2"
    sudo install -Dm644 "$key" "/etc/apt/keyrings/$1.asc"
    rm -f "$key"
    echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/$1.asc] $3" | sudo tee "/etc/apt/sources.list.d/$1.list" >/dev/null
    sudo apt-get update
}
deb_from() { # deb_from <url>: baixa e instala um .deb (o apt resolve as dependências)
    local f; f="$(mktemp --suffix=.deb)"
    curl -fsSL -o "$f" "$1"; chmod 644 "$f"
    sudo apt-get install -y "$f"; rm -f "$f"
}

step 1 "Atualizando o sistema"
sudo apt-get update
sudo apt-get full-upgrade -y

step 2 "Pacotes (common/packages.txt + distro/linuxmint/packages.txt)"
mapfile -t packages < <(package_list linuxmint)
pkg_install "${packages[@]}"
# No Debian os binários se chamam batcat e fdfind; os dotfiles usam bat e fd.
for pair in batcat:bat fdfind:fd; do
    if command -v "${pair%:*}" >/dev/null; then ln -sfn "$(command -v "${pair%:*}")" "$HOME/.local/bin/${pair#*:}"; fi
done

step 3 "Docker Engine com CUDA (repositório oficial e NVIDIA Container Toolkit)"
apt_repo docker https://download.docker.com/linux/ubuntu/gpg \
    "https://download.docker.com/linux/ubuntu $UBUNTU_CODENAME stable"
have_pkg docker-ce || sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo systemctl enable --now docker
# Grupo docker = docker sem sudo (equivale a acesso root na máquina); vale após novo login.
id -nG "$USER" | grep -qw docker || sudo usermod -aG docker "$USER"
"$repo/common/nvidia-container-toolkit.sh"

step 4 "Docker Sandboxes: microVMs para agentes de IA (sbx)"
# Produto separado do Docker Engine: cada sandbox é uma microVM (KVM) com kernel
# e Docker próprios. Sem GPU: ver "Docker" em distro/linuxmint/README.md.
have_pkg docker-sbx || sudo apt-get install -y docker-sbx
id -nG "$USER" | grep -qw kvm || sudo usermod -aG kvm "$USER"
[[ -e /dev/kvm ]] || ui_warn "/dev/kvm não existe: ative a virtualização (VT-x/AMD-V) na BIOS para usar o sbx."

step 5 "mise (repositório apt oficial) e starship (instalador oficial)"
apt_repo mise https://mise.jdx.dev/gpg-key.pub "https://mise.jdx.dev/deb stable main"
have_pkg mise || sudo apt-get install -y mise
install_starship

step 6 "zsh como shell padrão, plugins, tema do bat e JetBrainsMono Nerd Font"
set_default_shell
setup_zsh_plugins
setup_bat_theme
install_mono_font

step 7 "Stow dos dotfiles"
"$repo/deploy.sh"

# Teto de memória do Claude Code (12 GB); a função claude do zsh usa este grupo.
install -Dm644 "$repo/distro/linuxmint/agentes.slice" "$HOME/.config/systemd/user/agentes.slice"
systemctl --user daemon-reload

step 8 "Ferramentas do mise (home/mise/.config/mise/config.toml)"
mise install

step 9 "Programas: Slack, JoPDF (PDF padrão), Antigravity App e CLI, Zed (editor padrão) e Obsidian"
if ! have_pkg slack-desktop; then
    # shortcut: a Slack não publica URL "latest" nem repositório; o link vem do HTML da página de download. Atualize rodando de novo.
    slack_deb="$(curl -fsSL 'https://slack.com/downloads/instructions/linux?ddl=1&build=deb' \
        | grep -oE 'https://downloads\.slack-edge\.com/desktop-releases/linux/x64/[^"]+\.deb' | head -1 || true)"
    if [[ -n $slack_deb ]]; then deb_from "$slack_deb"
    else ui_warn "link do .deb do Slack não encontrado; instale por https://slack.com/downloads/linux"; fi
fi
# shortcut: o JoPDF só publica um .deb "latest", sem repositório apt nem checksum; para atualizar, remova o pacote e rode de novo.
have_pkg jopdf || deb_from https://cdn.jopdf.com/download/jopdf/jopdf-linux-amd64_setup.deb
[[ $(xdg-mime query default application/pdf) == jopdf.desktop ]] || xdg-mime default jopdf.desktop application/pdf
if ! have_pkg antigravity-app; then
    # O pacote cadastra o repositório apt do Google; daí em diante atualiza com o sistema.
    ag_repo=https://us-central1-apt.pkg.dev/projects/antigravity-auto-updater-dev
    ag_deb="$(curl -fsSL "$ag_repo/dists/antigravity-app-debian/main/binary-amd64/Packages" \
        | sed -n 's/^Filename: \(.*\/antigravity-app_.*\.deb\)$/\1/p' | sort -V | tail -1 || true)"
    if [[ -n $ag_deb ]]; then deb_from "$ag_repo/$ag_deb"
    else ui_warn "pacote do Antigravity App não encontrado; baixe em https://antigravity.google/download"; fi
fi
install_zed
# O Cursor CLI só entra com o Cursor.
if extra cursor; then SKIP_ANTIGRAVITY_IDE=1 install_editors; else SKIP_ANTIGRAVITY_IDE=1 SKIP_CURSOR_CLI=1 install_editors; fi
install_obsidian
if extra claude-desktop; then
    apt_repo claude-desktop https://downloads.claude.ai/keys/claude-code.asc "https://downloads.claude.ai/claude-desktop/apt/stable stable main"
    have_pkg claude-desktop || sudo apt-get install -y claude-desktop
fi
if extra cursor; then
    apt_repo cursor https://downloads.cursor.com/keys/anysphere.asc "https://downloads.cursor.com/aptrepo stable main"
    have_pkg cursor || sudo apt-get install -y cursor
fi
if extra orca && ! have_pkg orca-ide; then
    orca_deb="$(orca_url '_amd64\.deb' || true)"
    if [[ -n $orca_deb ]]; then deb_from "$orca_deb"
    else ui_warn "pacote do Orca não encontrado; baixe em https://orca.dev/download"; fi
fi

step 10 "Teclado (keyd)"
"$repo/common/keyd.sh"

step 11 "Tailscale (repositório oficial)"
apt_repo tailscale "https://pkgs.tailscale.com/stable/ubuntu/$UBUNTU_CODENAME.asc" \
    "https://pkgs.tailscale.com/stable/ubuntu $UBUNTU_CODENAME main"
have_pkg tailscale || sudo apt-get install -y tailscale
sudo systemctl enable --now tailscaled
sudo ufw allow in on tailscale0 >/dev/null
# O login abre um link no navegador; fica para você.
tailscale status >/dev/null 2>&1 || ui_warn "Tailscale sem login: rode 'sudo tailscale up' e abra o link."

step 12 "Celular: KDE Connect (portas no ufw e ícone na bandeja)"
sudo ufw allow 1714:1764/udp >/dev/null
sudo ufw allow 1714:1764/tcp >/dev/null
# O pacote só inicia o serviço; fora do Plasma o ícone da bandeja é um programa à parte.
mkdir -p "$HOME/.config/autostart"
cat >"$HOME/.config/autostart/dotfiles-kdeconnect-indicator.desktop" <<'DESKTOP'
[Desktop Entry]
Type=Application
Name=KDE Connect (bandeja)
Exec=kdeconnect-indicator
Icon=kdeconnect
X-GNOME-Autostart-enabled=true
DESKTOP

ui_done "Reinicie para valer o zsh e os grupos docker e kvm. Depois: sudo systemctl enable --now keyd; sudo tailscale up; sbx login."
