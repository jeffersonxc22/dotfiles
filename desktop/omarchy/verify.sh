# Conferências da interface do Omarchy (sourced por common/verify.sh; usa check).
echo "## Omarchy (Hyprland)"
check "Hyprland sem erro de configuração" bash -c 'e="$(hyprctl configerrors)"; [[ -z ${e//[[:space:]]/} ]] || { echo "$e"; exit 1; }'
check "hyprland.lua é o da distro (arquivo real)" bash -c '[[ -f $HOME/.config/hypr/hyprland.lua && ! -L $HOME/.config/hypr/hyprland.lua ]]'
check "teclado do notebook no layout do sistema (br)" bash -c 'hyprctl devices | grep -A1 "at-translated-set-2-keyboard" | grep -q "l \"br\""'
# Só confere os Logitech que estiverem conectados agora.
check "teclados Logitech conectados em US International" bash -c '
    hyprctl devices | grep -A1 -E "^\s+mx-.*keyboard$" | grep "rules:" | grep -v "l \"us\", v \"intl\"" | grep -q . && exit 1; exit 0'
check "pasta de capturas no PARA" test -d "$HOME/Recursos/Imagens/Screenshots"
check "pasta de gravações no PARA" test -d "$HOME/Recursos/Vídeos/Screencasts"
