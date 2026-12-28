#!/usr/bin/env bash
# Visual Catppuccin Mocha com destaque Sapphire: menus, aplicativos, pastas, terminal, papel de
# parede e a barra dividida em duas. Mantém formas, cantos, fonte e cursor; não instala programa (só baixa os ícones, pelo icones.sh). Guarda o visual anterior para o `voltar`.
#
# Uso: ./desktop/cinnamon/linuxmint/catppuccin.sh aplicar | voltar   (dentro da sessão Cinnamon)
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
theme=Mint-Y-Dark-Mocha
icons=Mint-Y-Mocha  # gerado, com as pastas em Sapphire: fica de reserva
iconset=Reversal-Slot # o aplicado: Reversal com as pastas do Slot Beauty (icones.sh)
data="${XDG_DATA_HOME:-$HOME/.local/share}"
dest="$data/themes/$theme"
bin="$HOME/.local/bin"; [[ -z ${XDG_DATA_HOME:-} || $XDG_DATA_HOME == "$HOME/.local/share" ]] || bin="$data/bin" # sessão de teste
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
    "org.cinnamon.desktop.wm.preferences num-workspaces"
    "org.cinnamon number-workspaces"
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
    # O papel de parede fica o dos dotfiles (common/wallpaper.jpg), posto pelo apply.sh; o de ondas só é gerado.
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
    # Sem rede o icones.sh falha: ficam os ícones gerados acima.
    "$here/icones.sh" || echo "AVISO: ícones $iconset não instalados; ficando com $icons." >&2
    [[ -f $data/icons/$iconset/index.theme ]] || iconset="$icons"
    gsettings set org.cinnamon.desktop.interface icon-theme "$iconset"
    gsettings set org.gnome.desktop.interface icon-theme "$iconset"
    # Terminal com o botão de nova aba à direita. ~/.local/bin vem antes de /usr/bin na sessão.
    mkdir -p "$bin"
    ln -sfn "$here/velocitty" "$bin/velocitty"
    # Botões da janela à direita, na ordem padrão do Mint.
    gsettings set org.cinnamon.desktop.wm.preferences button-layout :minimize,maximize,close
    gsettings set org.gnome.desktop.wm.preferences button-layout :minimize,maximize,close
    # A paleta Mocha do Velocitty com o título no tom das outras janelas; a da home vale primeiro.
    mkdir -p "$data/velocitty/palettes"
    sed 's/^Titlebar=.*/Titlebar=#181825/; s/^Name=.*/Name=Catppuccin Mocha/' "/usr/share/velocitty/palettes/Catppuccin Mocha.palette" >"$data/velocitty/palettes/Catppuccin Mocha.palette"
    gsettings set org.x.velocitty highlight-running false # clareava o título com um programa rodando
    gsettings set org.x.velocitty palette Mint
    gsettings set org.x.velocitty palette "Catppuccin Mocha"
    gsettings set org.cinnamon.desktop.wm.preferences num-workspaces 9
    gsettings set org.cinnamon number-workspaces 9 # o que o Cinnamon recria no login
    /usr/bin/python3 "$here/barras.py"
    echo "Catppuccin aplicado. Programas abertos podem precisar ser reabertos. Para desfazer: $0 voltar"
    ;;
voltar)
    [[ -r $saved ]] || { echo "ERRO: não há visual anterior guardado em $saved." >&2; exit 1; }
    while IFS=$'\t' read -r schema key value; do
        gsettings set "$schema" "$key" "$value"
        [[ $key != enabled-applets ]] || sleep 1
    done <"$saved"
    [[ ! -L $bin/velocitty ]] || rm "$bin/velocitty"
    /usr/bin/python3 "$here/barras.py" voltar
    echo "Visual anterior de volta."
    ;;
*)
    echo "Uso: $0 aplicar | voltar" >&2
    exit 1
    ;;
esac
