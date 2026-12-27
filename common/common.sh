#!/usr/bin/env bash
# Etapas iguais em todas as distros (sourced pelos install.sh de distro/ e desktop/).
# Espera $repo definido e ~/.local/bin no PATH.
# shellcheck source=env.sh
source "$repo/common/env.sh"

_strip() { grep -hvE '^[[:space:]]*(#|$)' "$@" 2>/dev/null || true; }

# Pacotes da distro: common/packages.txt (mesmo nome em todas) + distro/<distro>/packages.txt.
package_list() { # package_list <distro>
    _strip "$repo/common/packages.txt" "$repo/distro/$1/packages.txt"
}

# Pacotes de um desktop nesta distro: desktop/<desktop>/packages.<distro>.txt (pode não existir).
desktop_package_list() { # desktop_package_list <desktop>
    _strip "$repo/desktop/$1/packages.$ID.txt"
}

pkg_install() { # pkg_install <pacote>...: instala pelo gerenciador da distro
    (($#)) || return 0
    case $ID in
        fedora) sudo dnf install -y --skip-unavailable "$@" ;;
        pop | linuxmint) sudo apt-get install -y "$@" ;;
        cachyos | omarchy) sudo pacman -S --needed --noconfirm "$@" ;;
        *) echo "ERRO: pkg_install não conhece a distro '$ID'." >&2; return 1 ;;
    esac
}

install_starship() { # instalador oficial onde não há pacote (Fedora, Pop!_OS)
    command -v starship >/dev/null 2>&1 || curl -fsSL https://starship.rs/install.sh | sh -s -- -y -b "$HOME/.local/bin"
}

install_mono_font() { # JetBrainsMono Nerd Font: release oficial das Nerd Fonts (sem pacote nas distros)
    [[ -n $(fc-list 'JetBrainsMono Nerd Font' family) ]] && return 0 # sem pipe: grep -q + pipefail dá falso negativo
    local tmp; tmp="$(mktemp -d)"
    curl -fsSL -o "$tmp/f.tar.xz" https://github.com/ryanoasis/nerd-fonts/releases/download/v3.5.1/JetBrainsMono.tar.xz
    echo "04d5e8f903693f9dd13e16f867e994834e681eb3c72c0d337a770dcda09010cf  $tmp/f.tar.xz" | sha256sum -c --quiet
    mkdir -p "$HOME/.local/share/fonts"
    # Só a família principal; o arquivo traz também as variantes Mono, Propo e NL.
    tar -xf "$tmp/f.tar.xz" -C "$HOME/.local/share/fonts" --wildcards 'JetBrainsMonoNerdFont-*.ttf'
    rm -rf "$tmp"
    fc-cache -f
}

install_antigravity_ide() { # Antigravity IDE, padrão para texto (menos no Linux Mint, que usa o Zed)
    local ide_ver ide tmp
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
MimeType=text/plain;text/markdown;application/json;application/x-shellscript;inode/directory;
DESKTOP
        rm -rf "$tmp"
    fi
    # Texto puro, Markdown, JSON e scripts de shell abrem no Antigravity.
    xdg-mime default antigravity-ide.desktop text/plain text/markdown application/json application/x-shellscript
}

install_zed() { # Zed pelo instalador oficial (~/.local/zed.app; atualiza sozinho), padrão para texto
    [[ -x $HOME/.local/bin/zed ]] || curl -fsSL https://zed.dev/install.sh | sh
    xdg-mime default dev.zed.Zed.desktop text/plain text/markdown application/json application/x-shellscript
}

install_editors() { # Antigravity IDE e CLI + Cursor CLI: iguais em qualquer distro (o pacote do Cursor é por distro)
    # SKIP_ANTIGRAVITY_IDE=1: sem a IDE (Linux Mint, que usa o Antigravity App e o Zed).
    if [[ -z ${SKIP_ANTIGRAVITY_IDE:-} ]]; then install_antigravity_ide; fi
    # CLIs pelos instaladores oficiais (conferem checksum e instalam em ~/.local/bin).
    command -v agy >/dev/null || curl -fsSL https://antigravity.google/cli/install.sh | bash
    # SKIP_CURSOR_CLI=1: sem o Cursor (Linux Mint, onde ele é opcional).
    [[ -n ${SKIP_CURSOR_CLI:-} ]] || command -v cursor-agent >/dev/null || curl -fsSL https://cursor.com/install | bash
}

install_obsidian() { # Flatpak do Flathub, verificado pela obsidian.md: igual nas duas distros e atualiza sozinho
    flatpak info md.obsidian.Obsidian >/dev/null 2>&1 && return 0
    # Remoto do usuário: o flathub de sistema do Fedora vem filtrado.
    flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    flatpak install --user -y --noninteractive flathub md.obsidian.Obsidian
}

# orca_url <sufixo regex>: link do pacote do Orca (stablyai/orca) na release mais recente do GitHub.
# shortcut: sai release quase todo dia, sem repositório apt/dnf nem checksum fixo; atualize pelo próprio app ou reinstalando.
orca_url() {
    curl -fsSL https://api.github.com/repos/stablyai/orca/releases/latest \
        | grep -oE "https://[^\"]+/orca-ide[-_][^\"]*$1" | head -1
}

default_browser_firefox() { # o nome do .desktop muda entre distros
    local d
    for d in firefox.desktop org.mozilla.firefox.desktop; do
        [[ -e /usr/share/applications/$d ]] || continue
        [[ $(xdg-settings get default-web-browser 2>/dev/null) == "$d" ]] || xdg-settings set default-web-browser "$d"
        return 0
    done
    echo "aviso: Firefox não encontrado; navegador padrão não alterado." >&2
}

set_default_shell() { # set_default_shell [shell]: padrão é o de dotfiles_shell
    local sh; sh="$(command -v "${1:-$(dotfiles_shell)}")"
    [[ $(getent passwd "$USER" | cut -d: -f7) == "$sh" ]] || chsh -s "$sh"
}

setup_zsh_plugins() { "$repo/common/zsh-plugins.sh"; }

setup_bat_theme() { # tema do bat (BAT_THEME dos shells)
    local themes
    themes="$(bat --config-dir)/themes"
    if [[ ! -f $themes/Catppuccin\ Mocha.tmTheme ]]; then
        mkdir -p "$themes"
        curl -fsSL -o "$themes/Catppuccin Mocha.tmTheme" \
            "https://raw.githubusercontent.com/catppuccin/bat/main/themes/Catppuccin%20Mocha.tmTheme"
        bat cache --build >/dev/null
    fi
}
