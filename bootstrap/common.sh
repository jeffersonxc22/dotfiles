#!/usr/bin/env bash
# Etapas iguais em todas as distros (sourced por fedora.sh e pop.sh).
# Espera $repo definido e ~/.local/bin no PATH.

# Lê packages.txt (comum) + packages.<distro>.txt, sem comentários nem vazias.
package_list() { # package_list <distro>
    grep -hvE '^[[:space:]]*(#|$)' "$repo/bootstrap/packages.txt" "$repo/bootstrap/packages.$1.txt"
}

install_starship() { # instalador oficial; não há pacote nas distros
    command -v starship >/dev/null 2>&1 || curl -fsSL https://starship.rs/install.sh | sh -s -- -y -b "$HOME/.local/bin"
}

install_mono_font() { # JetBrainsMono Nerd Font: release oficial das Nerd Fonts (sem pacote nas distros)
    fc-list | grep -q 'JetBrainsMono Nerd Font' && return 0
    local tmp; tmp="$(mktemp -d)"
    curl -fsSL -o "$tmp/f.tar.xz" https://github.com/ryanoasis/nerd-fonts/releases/download/v3.5.1/JetBrainsMono.tar.xz
    echo "04d5e8f903693f9dd13e16f867e994834e681eb3c72c0d337a770dcda09010cf  $tmp/f.tar.xz" | sha256sum -c --quiet
    mkdir -p "$HOME/.local/share/fonts"
    # Só a família principal; o arquivo traz também as variantes Mono, Propo e NL.
    tar -xf "$tmp/f.tar.xz" -C "$HOME/.local/share/fonts" --wildcards 'JetBrainsMonoNerdFont-*.ttf'
    rm -rf "$tmp"
    fc-cache -f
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

set_default_shell() {
    [[ $(getent passwd "$USER" | cut -d: -f7) == "$(command -v zsh)" ]] || chsh -s "$(command -v zsh)"
}

setup_zsh_plugins() { # plugins e tema do bat (BAT_THEME do .zshrc)
    "$repo/bootstrap/zsh-plugins.sh"
    local themes
    themes="$(bat --config-dir)/themes"
    if [[ ! -f $themes/Catppuccin\ Mocha.tmTheme ]]; then
        mkdir -p "$themes"
        curl -fsSL -o "$themes/Catppuccin Mocha.tmTheme" \
            "https://raw.githubusercontent.com/catppuccin/bat/main/themes/Catppuccin%20Mocha.tmTheme"
        bat cache --build >/dev/null
    fi
}
