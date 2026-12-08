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
# Atalhos pessoais (home/.config/hypr/bindings.lua): confere a tecla e a ação carregadas no Hyprland.
bound() { # bound <modmask> <tecla> <descrição>
    hyprctl binds -j | jq -e --argjson m "$1" --arg k "$2" --arg d "$3" \
        'any(.[]; .modmask == $m and (.key | ascii_downcase) == ($k | ascii_downcase) and .description == $d)' >/dev/null
}
# modmask: 64 = Meta, 65 = Meta+Shift, 72 = Meta+Alt, 73 = Meta+Shift+Alt
check "Meta+B abre o navegador" bound 64 B "Navegador"
check "Meta+E abre os arquivos" bound 64 E "Arquivos"
check "Meta+D mostra a área de trabalho" bound 64 D "Mostrar a área de trabalho"
check "script do Meta+D instalado" test -x "$HOME/.local/bin/dotfiles-show-desktop"
check "Meta+F maximiza" bound 64 F "Maximizar"
check "Meta+Alt+F é a tela cheia" bound 72 F "Tela cheia"
check "Meta+S captura a tela" bound 64 S "Captura de tela"
check "Meta+Shift+Alt+S alterna o scratchpad" bound 73 S "Alternar scratchpad"
check "Meta+Shift+S abre as configurações" bound 65 S "Configurações"
check "Meta+I abre o Herdr" bound 64 I "Herdr"
check "cmd herdr" command -v herdr
check "cursor Future instalado" test -d "$HOME/.local/share/icons/Future-cursors/cursors"
check "cursor Future nos apps GTK" bash -c '[[ $(gsettings get org.gnome.desktop.interface cursor-theme) == *Future-cursors* ]]'
check "cursor Future na sessão (XCURSOR_THEME; vale no próximo login)" bash -c '[[ $(systemctl --user show-environment | grep "^XCURSOR_THEME=") == *Future-cursors* ]]'
