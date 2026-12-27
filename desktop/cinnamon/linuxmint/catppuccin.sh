#!/usr/bin/env bash
# Visual Catppuccin Mocha com destaque Sapphire: menus, aplicativos, pastas, terminal, papel de
# parede, botões da janela e a barra dividida em duas. Mantém fonte e cursor; não instala programa. Guarda o visual anterior para o `voltar`.
#
# Uso: ./desktop/cinnamon/linuxmint/catppuccin.sh aplicar | voltar   (dentro da sessão Cinnamon)
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
theme=Mint-Y-Dark-Mocha
icons=Mint-Y-Mocha
data="${XDG_DATA_HOME:-$HOME/.local/share}"
dest="$data/themes/$theme"
wall="$data/backgrounds/catppuccin-ondas.png"
saved="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/antes-catppuccin"
# Na volta, os itens da barra saem da de cima antes de ela ser removida.
keys=(
    "org.cinnamon.theme name"
    "org.cinnamon.desktop.interface gtk-theme"
    "org.gnome.desktop.interface gtk-theme"
    "org.cinnamon.desktop.background picture-uri-list"
    "org.cinnamon.desktop.background picture-uri"
    "org.cinnamon.desktop.interface icon-theme"
    "org.gnome.desktop.interface icon-theme"
    "org.x.velocitty palette"
    "org.x.velocitty highlight-running"
    "org.cinnamon.desktop.wm.preferences button-layout"
    "org.gnome.desktop.wm.preferences button-layout"
    "org.cinnamon enabled-applets"
    "org.cinnamon panels-enabled"
    "org.cinnamon panels-height"
    "org.cinnamon panels-autohide"
    "org.cinnamon panel-zone-icon-sizes"
    "org.cinnamon panel-zone-symbolic-icon-sizes"
    "org.cinnamon panel-zone-text-sizes"
)

# Tema GTK oficial (catppuccin/gtk, arquivado em 2024: não muda mais), conferido pelo sha256.
name=catppuccin-mocha-sapphire-standard+default
src="${XDG_CACHE_HOME:-$HOME/.cache}/dotfiles/catppuccin-gtk-1.0.3/$name"
official() {
    [[ -f $src/gtk-4.0/gtk.css ]] && return
    local tmp; tmp="$(mktemp -d)"
    curl -fsSL -o "$tmp/t.zip" "https://github.com/catppuccin/gtk/releases/download/v1.0.3/${name/+/%2B}.zip"
    echo "67fab5df50b833dc2cfa5283038cfbe2f3eafbb6a533ac123d4d556dfe02820b  $tmp/t.zip" | sha256sum -c --quiet
    mkdir -p "$(dirname "$src")"
    python3 -m zipfile -e "$tmp/t.zip" "$(dirname "$src")"
    rm -r "$tmp"
}

case ${1:-} in
aplicar)
    # Guarda o visual de antes. Já aplicado, só completa com o que este script passou a mudar depois.
    mkdir -p "$(dirname "$saved")"
    [[ $(gsettings get org.cinnamon.desktop.interface gtk-theme) == *Mint-Y-Dark-M[ao]c* ]] || : >"$saved"
    for k in "${keys[@]}"; do
        read -r schema key <<<"$k"
        grep -q "^$schema"$'\t'"$key"$'\t' "$saved" ||
            printf '%s\t%s\t%s\n' "$schema" "$key" "$(gsettings get "$schema" "$key")" >>"$saved"
    done
    official
    /usr/bin/python3 "$here/catppuccin.py" "$dest" "$wall" "$data/icons/$icons" "$src"
    old="$(gsettings get org.cinnamon.desktop.background picture-uri-list)"
    new="$(python3 -c 'import re,sys; print(re.sub(r"file://[^\x27\"]+", "file://" + sys.argv[2], sys.argv[1]))' "$old" "$wall")"
    if [[ $new == *"$wall"* ]]; then
        gsettings set org.cinnamon.desktop.background picture-uri-list "$new"
    else
        gsettings set org.cinnamon.desktop.background picture-uri "file://$wall"
    fi
    # O menu por último: a extensão de destaque lê a cor do tema dos aplicativos.
    # Reaplicar com o mesmo nome não recarrega nada: passa antes pelo tema de origem.
    if [[ $(gsettings get org.cinnamon.desktop.interface gtk-theme) == "'$theme'" ]]; then
        gsettings set org.cinnamon.desktop.interface gtk-theme Mint-Y-Dark-Blue
        gsettings set org.cinnamon.theme name cinnamon
        sleep 1
    fi
    gsettings set org.cinnamon.desktop.interface gtk-theme "$theme"
    gsettings set org.gnome.desktop.interface gtk-theme "$theme"
    gsettings set org.cinnamon.theme name "$theme"
    gsettings set org.cinnamon.desktop.interface icon-theme "$icons"
    gsettings set org.gnome.desktop.interface icon-theme "$icons"
    # Terminal com o botão de nova aba à direita. ~/.local/bin vem antes de /usr/bin na sessão.
    ln -sfn "$here/velocitty" "$HOME/.local/bin/velocitty"
    # Botões à esquerda: fechar, minimizar e maximizar. O desenho está no tema.
    gsettings set org.cinnamon.desktop.wm.preferences button-layout close,minimize,maximize:
    gsettings set org.gnome.desktop.wm.preferences button-layout close,minimize,maximize:
    # A paleta Mocha do Velocitty com o título no tom das outras janelas; a da home vale primeiro.
    mkdir -p "$data/velocitty/palettes"
    sed 's/^Titlebar=.*/Titlebar=#181825/; s/^Name=.*/Name=Catppuccin Mocha/' "/usr/share/velocitty/palettes/Catppuccin Mocha.palette" >"$data/velocitty/palettes/Catppuccin Mocha.palette"
    gsettings set org.x.velocitty highlight-running false # clareava o título com um programa rodando
    gsettings set org.x.velocitty palette Mint
    gsettings set org.x.velocitty palette "Catppuccin Mocha"
    /usr/bin/python3 "$here/barras.py"
    echo "Catppuccin aplicado. Programas abertos podem precisar ser reabertos. Para desfazer: $0 voltar"
    ;;
voltar)
    [[ -r $saved ]] || { echo "ERRO: não há visual anterior guardado em $saved." >&2; exit 1; }
    while IFS=$'\t' read -r schema key value; do
        gsettings set "$schema" "$key" "$value"
        [[ $key != enabled-applets ]] || sleep 1
    done <"$saved"
    [[ ! -L $HOME/.local/bin/velocitty ]] || rm "$HOME/.local/bin/velocitty"
    echo "Visual anterior de volta."
    ;;
*)
    echo "Uso: $0 aplicar | voltar" >&2
    exit 1
    ;;
esac
