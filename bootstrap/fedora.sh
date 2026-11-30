#!/usr/bin/env bash
# Instala e configura o Fedora KDE do zero, na ordem: dnf → sistema/drivers →
# pacotes → NVIDIA/Podman (CDI) → TUI → shell → dotfiles → ferramentas →
# terminal → tema → login → programas → teclado, áreas de trabalho, tiling,
# atalhos e efeitos do Plasma → PARA.
# Sempre de forma oficial: pacote do Fedora, repositório do fabricante ou,
# sem rpm, o instalador oficial do projeto.
#
# Uso: ./bootstrap/install.sh   (escolhe este script no Fedora; dentro da sessão Plasma)
#
# Roda como usuário normal (pede sudo quando precisa) e é idempotente: rodar
# de novo só completa o que faltou.
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=ui.sh
source "$repo/bootstrap/ui.sh"
# shellcheck source=common.sh
source "$repo/bootstrap/common.sh"
[[ $EUID -ne 0 ]] || { echo "Rode como usuário normal (sem sudo)." >&2; exit 1; }
[[ -r /etc/fedora-release ]] || { echo "ERRO: este script é para Fedora (não encontrei /etc/fedora-release)." >&2; exit 1; }
busctl --user introspect org.kde.plasmashell /PlasmaShell >/dev/null 2>&1 \
    || { echo "ERRO: rode dentro de uma sessão Plasma (as etapas de tema usam o plasmashell)." >&2; exit 1; }
ui_banner 17
sudo -v
trap 'ui_fail $?' ERR

step 1 "dnf: 20 downloads paralelos (máximo aceito)"
sudo dnf config-manager setopt max_parallel_downloads=20

step 2 "Atualizando o sistema"
sudo dnf upgrade -y --refresh

step 3 "Sistema: RPM Fusion, openh264, codecs e drivers"
v="$(rpm -E %fedora)"
# dnf5 invalida a transação se os dois releases adicionam repositórios de uma
# vez; instale cada um separadamente.
for flavor in free nonfree; do
    rpm -q "rpmfusion-$flavor-release" >/dev/null 2>&1 || sudo dnf install -y \
        "https://mirrors.rpmfusion.org/$flavor/fedora/rpmfusion-$flavor-release-$v.noarch.rpm"
done
sudo dnf config-manager setopt fedora-cisco-openh264.enabled=1
sudo dnf install -y pciutils # lspci, usado pelo drivers.sh
"$repo/bootstrap/drivers.sh"

step 4 "Pacotes do Fedora (TUI, base e tema)"
mapfile -t packages < <(package_list fedora)
sudo dnf install -y --skip-unavailable "${packages[@]}"
install_mono_font

step 5 "NVIDIA Container Toolkit + CDI para Podman (se houver GPU NVIDIA)"
"$repo/bootstrap/nvidia-container-toolkit.sh"

step 6 "mise (COPR oficial do autor) e starship (instalador oficial; sem rpm)"
mkdir -p "$HOME/.local/bin"
export PATH="$HOME/.local/bin:$PATH"
rpm -q mise >/dev/null 2>&1 || { sudo dnf copr enable -y jdxcode/mise && sudo dnf install -y mise; }
install_starship

step 7 "zsh como shell padrão"
set_default_shell

step 8 "Plugins de zsh"
setup_zsh_plugins

step 9 "Stow dos dotfiles"
"$repo/deploy.sh"

step 10 "Ferramentas do mise (mise/.config/mise/config.toml)"
mise install

step 11 "kitty oficial como terminal padrão, com cores seguindo o KDE"
"$repo/bootstrap/kitty-official.sh"
"$repo/theme/install-watch.sh"

step 12 "Plasma: Layan, Krohnkite, Geometry Change e tema Catppuccin"
"$repo/plasma/prereqs.sh"
"$repo/plasma/theme.sh"

step 13 "Tela de login"
sudo "$repo/theme/greeter.sh"

step 14 "Programas: Firefox (padrão), Chrome, Slack, Claude Code, Antigravity, Cursor, Obsidian e Orca"
default_browser_firefox
# O .rpm oficial do Chrome já configura o repositório dnf do Google para atualizações.
rpm -q google-chrome-stable >/dev/null 2>&1 \
    || sudo dnf install -y https://dl.google.com/linux/direct/google-chrome-stable_current_x86_64.rpm
if ! rpm -q slack >/dev/null 2>&1; then
    # shortcut: a Slack não publica URL "latest" nem repositório; o link vem do HTML da página de download. Atualize rodando de novo.
    slack_rpm="$(curl -fsSL 'https://slack.com/downloads/instructions/linux?ddl=1&build=rpm' \
        | grep -oE 'https://downloads\.slack-edge\.com/desktop-releases/linux/x64/[^"]+\.rpm' | head -1 || true)"
    if [[ -n $slack_rpm ]]; then sudo dnf install -y "$slack_rpm"
    else ui_warn "link do .rpm do Slack não encontrado; instale por https://slack.com/downloads/linux"; fi
fi
install_editors
install_obsidian
if ! rpm -q orca-ide >/dev/null 2>&1; then # .rpm oficial das releases do GitHub
    orca_rpm="$(orca_url '\.x86_64\.rpm')"
    if [[ -n $orca_rpm ]]; then sudo dnf install -y "$orca_rpm"
    else ui_warn "pacote do Orca não encontrado; baixe em https://orca.dev/download"; fi
fi
if ! rpm -q cursor >/dev/null 2>&1; then # repositório dnf oficial da Anysphere
    sudo tee /etc/yum.repos.d/cursor.repo >/dev/null <<'EOF2'
[cursor]
name=Cursor
baseurl=https://downloads.cursor.com/yumrepo
enabled=1
gpgcheck=1
repo_gpgcheck=1
gpgkey=https://downloads.cursor.com/keys/anysphere.asc
EOF2
    sudo dnf install -y cursor
fi
if ! rpm -q claude-code >/dev/null 2>&1; then # repositório dnf oficial (code.claude.com/docs/en/setup)
    sudo tee /etc/yum.repos.d/claude-code.repo >/dev/null <<'EOF'
[claude-code]
name=Claude Code
baseurl=https://downloads.claude.ai/claude-code/rpm/stable
enabled=1
gpgcheck=1
gpgkey=https://downloads.claude.ai/keys/claude-code.asc
EOF
    sudo dnf install -y claude-code
fi

step 15 "Plasma: teclado (keyd), áreas de trabalho, tiling Krohnkite, atalhos do KWin e efeitos"
"$repo/bootstrap/keyd.sh"
# 10 áreas de trabalho, Krohnkite (BTree, gaps, Monocle), Geometry Change e
# wobbly windows, atalhos (Meta+1..0, Meta+Enter kitty, Meta+B Firefox...) e painel.
"$repo/plasma/apply.sh" --apply
"$repo/plasma/install-monitors.sh"

step 16 "Home no método PARA"
"$repo/bootstrap/para.sh"

step 17 "Conferência"
"$repo/bootstrap/verify.sh" || true

ui_done
