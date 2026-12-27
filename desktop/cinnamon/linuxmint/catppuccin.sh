#!/usr/bin/env bash
# Visual Catppuccin Mocha com destaque Sapphire: menus, aplicativos, pastas, terminal, papel de
# parede e a barra dividida em duas. Mantém formas, cantos, fonte e cursor; não instala programa. Guarda o visual anterior para o `voltar`.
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
    "org.cinnamon enabled-applets"
    "org.cinnamon panels-enabled"
    "org.cinnamon panels-height"
    "org.cinnamon panels-autohide"
    "org.cinnamon panel-zone-icon-sizes"
    "org.cinnamon panel-zone-symbolic-icon-sizes"
    "org.cinnamon panel-zone-text-sizes"
)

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
    /usr/bin/python3 "$here/catppuccin.py" "$dest" "$wall" "$data/icons/$icons"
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
    echo "Visual anterior de volta."
    ;;
*)
    echo "Uso: $0 aplicar | voltar" >&2
    exit 1
    ;;
esac
