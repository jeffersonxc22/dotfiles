#!/usr/bin/env bash
# Instala e configura o Pop!_OS (COSMIC) do zero. O driver NVIDIA já vem na
# ISO; o terminal é o do COSMIC. Sempre pela forma oficial: pacote da distro,
# repositório apt do fabricante ou, sem .deb, o instalador do projeto.
#
# Uso: ./bootstrap/install.sh   (escolhe este script no Pop!_OS)
#
# Roda como usuário normal (pede sudo quando precisa) e é idempotente.
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=ui.sh
source "$repo/bootstrap/ui.sh"
# shellcheck source=common.sh
source "$repo/bootstrap/common.sh"
# shellcheck source=lib.sh
source "$repo/bootstrap/lib.sh"
[[ $EUID -ne 0 ]] || { echo "Rode como usuário normal (sem sudo)." >&2; exit 1; }
[[ $(. /etc/os-release; echo "$ID") == pop ]] || { echo "ERRO: este script é para Pop!_OS." >&2; exit 1; }
ui_banner 14
sudo -v
trap 'ui_fail $?' ERR
mkdir -p "$HOME/.local/bin"
export PATH="$HOME/.local/bin:$PATH"
have_pkg() { dpkg -s "$1" >/dev/null 2>&1; }
# apt_repo <nome> <url da chave> <linha deb sem o signed-by>
apt_repo() {
    [[ -f /etc/apt/sources.list.d/$1.list ]] && return 0
    sudo install -dm 755 /etc/apt/keyrings
    curl -fsSL "$2" | sudo tee "/etc/apt/keyrings/$1.asc" >/dev/null
    echo "deb [signed-by=/etc/apt/keyrings/$1.asc] $3" | sudo tee "/etc/apt/sources.list.d/$1.list" >/dev/null
    sudo apt-get update
}

step 1 "Atualizando o sistema"
sudo apt-get update
sudo apt-get full-upgrade -y

step 2 "Pacotes (bootstrap/packages.txt + packages.pop.txt)"
mapfile -t packages < <(package_list pop)
sudo apt-get install -y "${packages[@]}"
# No Debian os binários se chamam batcat e fdfind; os dotfiles usam bat e fd.
for pair in batcat:bat fdfind:fd; do
    if command -v "${pair%:*}" >/dev/null; then ln -sfn "$(command -v "${pair%:*}")" "$HOME/.local/bin/${pair#*:}"; fi
done

step 3 "Docker (repositório oficial) e NVIDIA Container Toolkit"
# shellcheck disable=SC1091
apt_repo docker https://download.docker.com/linux/ubuntu/gpg \
    "https://download.docker.com/linux/ubuntu $(. /etc/os-release; echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}") stable"
have_pkg docker-ce || sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo systemctl enable --now docker
# Grupo docker = docker sem sudo (equivale a acesso root na máquina); vale após novo login.
id -nG "$USER" | grep -qw docker || sudo usermod -aG docker "$USER"
"$repo/bootstrap/nvidia-container-toolkit.sh"

step 4 "mise (repositório apt oficial) e starship (instalador oficial)"
apt_repo mise https://mise.jdx.dev/gpg-key.pub "https://mise.jdx.dev/deb stable main"
have_pkg mise || sudo apt-get install -y mise
install_starship

step 5 "zsh como shell padrão, plugins e tema do bat"
set_default_shell
setup_zsh_plugins

step 6 "Fonte JetBrainsMono Nerd Font (release oficial das Nerd Fonts)"
install_mono_font

step 7 "Stow dos dotfiles"
"$repo/deploy.sh"

step 8 "Ferramentas do mise (mise/.config/mise/config.toml)"
mise install

step 9 "Tema: ícones Slot, cursor e Catppuccin oficial para o COSMIC"
"$repo/theme/assets.sh"
catppuccin="$(fetch_repo https://github.com/catppuccin/cosmic-desktop 95e81098042dd2102f0b258f6990f886c5759692 catppuccin-cosmic)"
# Aplicativos GTK leem ícones e cursor do gsettings.
gsettings set org.gnome.desktop.interface cursor-theme catppuccin-mocha-sapphire-cursors 2>/dev/null || true
gsettings set org.gnome.desktop.interface icon-theme Slot-Dark-Tray 2>/dev/null || true

step 10 "Programas: Firefox (padrão), Chrome, JoPDF (PDF padrão), Slack, Claude Code e Claude Desktop"
default_browser_firefox
deb_from() { # deb_from <url>: baixa e instala um .deb (o apt resolve as dependências)
    local f; f="$(mktemp --suffix=.deb)"
    curl -fsSL -o "$f" "$1"; chmod 644 "$f"
    sudo apt-get install -y "$f"; rm -f "$f"
}
# O .deb oficial do Chrome já configura o repositório apt do Google para atualizações.
have_pkg google-chrome-stable || deb_from https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
# shortcut: o JoPDF só publica um .deb "latest", sem repositório apt nem checksum; para atualizar, remova o pacote e rode de novo.
have_pkg jopdf || deb_from https://cdn.jopdf.com/download/jopdf/jopdf-linux-amd64_setup.deb
[[ $(xdg-mime query default application/pdf) == jopdf.desktop ]] || xdg-mime default jopdf.desktop application/pdf
if ! have_pkg slack-desktop; then
    # shortcut: a Slack não publica URL "latest" nem repositório; o link vem do HTML da página de download. Atualize rodando de novo.
    slack_deb="$(curl -fsSL 'https://slack.com/downloads/instructions/linux?ddl=1&build=deb' \
        | grep -oE 'https://downloads\.slack-edge\.com/desktop-releases/linux/x64/[^"]+\.deb' | head -1 || true)"
    if [[ -n $slack_deb ]]; then deb_from "$slack_deb"
    else ui_warn "link do .deb do Slack não encontrado; instale por https://slack.com/downloads/linux"; fi
fi
apt_repo claude-code https://downloads.claude.ai/keys/claude-code.asc "https://downloads.claude.ai/claude-code/apt/stable stable main"
have_pkg claude-code || sudo apt-get install -y claude-code
# Claude Desktop: repositório apt oficial da Anthropic, assinado pela mesma chave do Claude Code.
apt_repo claude-desktop https://downloads.claude.ai/keys/claude-code.asc "https://downloads.claude.ai/claude-desktop/apt/stable stable main"
have_pkg claude-desktop || sudo apt-get install -y claude-desktop

step 11 "Editores: Antigravity IDE e CLI, Cursor e Cursor CLI"
# Antigravity IDE 2.x: no Linux o Google só publica o .tar.gz (o repositório apt parou na 1.x).
# shortcut: a URL é versionada e não existe "latest"; para atualizar, troque ide_ver e o sha256 (antigravity.google/download).
ide_ver=2.8.0-6733682917113856
ide=/opt/antigravity-ide
if [[ $(cat "$ide/.dotfiles-version" 2>/dev/null) != "$ide_ver" ]]; then
    tmp="$(mktemp -d)"
    curl -fsSL -o "$tmp/ide.tgz" "https://edgedl.me.gvt1.com/edgedl/release2/j0qc3/antigravity/stable/$ide_ver/linux-x64/Antigravity%20IDE.tar.gz"
    echo "7baa36baab285cb46101af958b8f7be6305458db9a44d8b3d0938d61f38597d7  $tmp/ide.tgz" | sha256sum -c --quiet
    tar -xzf "$tmp/ide.tgz" -C "$tmp"
    sudo rm -rf "$ide"
    sudo mv "$tmp/Antigravity IDE" "$ide"
    sudo chown -R root:root "$ide"
    sudo chmod 4755 "$ide/chrome-sandbox" # sandbox do Electron: precisa de setuid root fora de um .deb
    echo "$ide_ver" | sudo tee "$ide/.dotfiles-version" >/dev/null
    sudo ln -sfn "$ide/bin/antigravity-ide" /usr/local/bin/antigravity-ide
    sudo install -Dm644 "$ide/resources/app/resources/linux/code.png" /usr/share/pixmaps/antigravity-ide.png
    sudo tee /usr/share/applications/antigravity-ide.desktop >/dev/null <<DESKTOP
[Desktop Entry]
Name=Antigravity IDE
Comment=Editor de código do Google
Exec=$ide/antigravity-ide %F
Icon=antigravity-ide
Type=Application
StartupWMClass=antigravity-ide
Categories=Development;IDE;TextEditor;
MimeType=text/plain;inode/directory;
DESKTOP
    rm -rf "$tmp"
fi
[[ $(xdg-mime query default text/plain) == antigravity-ide.desktop ]] || xdg-mime default antigravity-ide.desktop text/plain
# CLIs pelos instaladores oficiais (conferem checksum e instalam em ~/.local/bin).
command -v agy >/dev/null || curl -fsSL https://antigravity.google/cli/install.sh | bash
command -v cursor-agent >/dev/null || curl -fsSL https://cursor.com/install | bash
# Cursor: repositório apt oficial da Anysphere.
apt_repo cursor https://downloads.cursor.com/keys/anysphere.asc "https://downloads.cursor.com/aptrepo stable main"
have_pkg cursor || sudo apt-get install -y cursor

step 12 "Teclado (keyd)"
"$repo/bootstrap/keyd.sh"

step 13 "Home no método PARA"
"$repo/bootstrap/para.sh"

step 14 "Conferência"
"$repo/bootstrap/verify.sh" || true

ui_done
cat <<EOF

  Falta aplicar no COSMIC, uma vez, pela tela de Configurações (ver cosmic/README.md):
    Aparência → Importar:  $catppuccin/themes/cosmic-settings/catppuccin-mocha-sapphire+round.ron
    Aparência → Ícones:    Slot-Dark-Tray
    Terminal → Esquemas de cor → Importar:  $catppuccin/themes/cosmic-term/catppuccin-mocha.ron
    Terminal → Fonte:      JetBrainsMono Nerd Font, tamanho 16
    Papel de parede:       $repo/plasma/appearance/wallpaper.jpg
EOF
