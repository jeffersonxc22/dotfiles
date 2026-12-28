# Conferências do Cinnamon (sourced por common/verify.sh; usa check).
echo "## Cinnamon"
check "áreas de trabalho fixas (9 no Mint, 10 nos outros)" bash -c '[[ $(gsettings get org.cinnamon.muffin dynamic-workspaces) == false && $(gsettings get org.cinnamon.desktop.wm.preferences num-workspaces) == "$1" ]]' _ "$([[ $ID == linuxmint && ! -e $HOME/.local/state/gmerry/areas.json ]] && echo 9 || echo 10)" # a 10ª do Mint é o palco das áreas por monitor do GMerry
check "Meta+1 vai para a área 1" bash -c '[[ $(gsettings get org.cinnamon.desktop.keybindings.wm switch-to-workspace-1) == *"<Super>1"* ]]'
check "Meta+0 vai para a área 10" bash -c '[[ $(gsettings get org.cinnamon.desktop.keybindings.wm switch-to-workspace-10) == *"<Super>0"* ]]'
check "Meta+N não abre app da lista de janelas" bash -c '! grep -A4 "\"super-num-hotkeys\": {" "$HOME"/.config/cinnamon/spices/grouped-window-list@cinnamon.org/*.json | grep -q "\"value\": true"'
[[ $ID == linuxmint ]] || check "a lista de janelas mostra os apps de todas as áreas" bash -c 'grep -A4 "\"show-all-workspaces\": {" "$HOME"/.config/cinnamon/spices/grouped-window-list@cinnamon.org/*.json | grep -q "\"value\": true"'
[[ $ID == linuxmint ]] || check "áreas em grade 2×5: applet do repo no painel" bash -c '[[ -f $HOME/.local/share/cinnamon/applets/workspace-grid@dotfiles/applet.js && $(gsettings get org.cinnamon enabled-applets) == *":right:0:workspace-grid@dotfiles:"* ]]'
[[ $ID == linuxmint ]] || check "uso de CPU, memória, GPU e disco: applet do repo à esquerda" bash -c '[[ -f $HOME/.local/share/cinnamon/applets/usage@dotfiles/applet.js && $(gsettings get org.cinnamon enabled-applets) == *":left:"[01]":usage@dotfiles:"* ]]'
[[ $ID == linuxmint ]] || check "inibir suspensão (o Caffeine do Cinnamon) no painel" bash -c '[[ $(gsettings get org.cinnamon enabled-applets) == *":right:1:inhibit@cinnamon.org:"* ]]'
term=kitty; [[ $ID != linuxmint ]] || term=velocitty
check "Meta+Enter abre o terminal, que é o $term" bash -c '[[ $(gsettings get org.cinnamon.desktop.keybindings.media-keys terminal) == *"<Super>Return"* && $(gsettings get org.cinnamon.desktop.default-applications.terminal exec) == *"$1"* ]]' _ "$term"
# O Claude Desktop é opcional no Linux Mint.
[[ $ID == linuxmint ]] && ! command -v claude-desktop >/dev/null || check "Meta+C abre o Claude" bash -c '[[ $(gsettings get org.cinnamon.desktop.keybindings custom-list) == *dotfiles-claude* ]]'
check "Meta+L bloqueia (sem o Melange na mesma tecla)" bash -c '[[ $(gsettings get org.cinnamon.desktop.keybindings.media-keys screensaver) == *"<Super>l"* && $(gsettings get org.cinnamon.desktop.keybindings looking-glass-keybinding) != *"<Super>l"* ]]'
[[ $ID == linuxmint ]] || check "ícones Hatter-Tela" bash -c '[[ $(gsettings get org.cinnamon.desktop.interface icon-theme) == *Hatter-Tela* ]]'
[[ $ID == linuxmint ]] || check "cursor Future" bash -c '[[ $(gsettings get org.cinnamon.desktop.interface cursor-theme) == *Future-cursors* ]]'
[[ $ID == linuxmint ]] || check "fonte Inter (interface, barra de título e área de trabalho)" bash -c 'for k in "org.cinnamon.desktop.interface font-name" "org.cinnamon.desktop.wm.preferences titlebar-font" "org.nemo.desktop font"; do [[ $(gsettings get $k) == *Inter* ]] || { echo "$k"; exit 1; }; done'
[[ $ID == linuxmint ]] || check "papel de parede dos dotfiles" bash -c '[[ $(gsettings get org.cinnamon.desktop.background picture-uri; gsettings get org.cinnamon.desktop.background picture-uri-list 2>/dev/null) == *backgrounds/dotfiles.jpg* ]]'
[[ $ID == linuxmint ]] || check "tema Colloid-Dark-Catppuccin (GTK, Cinnamon e bordas)" bash -c 'for k in "org.cinnamon.desktop.interface gtk-theme" "org.cinnamon.theme name" "org.cinnamon.desktop.wm.preferences theme"; do [[ $(gsettings get $k) == *Colloid-Dark-Catppuccin* ]] || { echo "$k"; exit 1; }; done'
check "apps recebem a preferência de tema escuro (portal xapp)" bash -c '[[ $(gsettings get org.x.apps.portal color-scheme) == *prefer-dark* ]]'
check "cantos arredondados: extensão instalada e habilitada" bash -c '[[ -d $HOME/.local/share/cinnamon/extensions/RoundedCorners@klangman && $(gsettings get org.cinnamon enabled-extensions) == *RoundedCorners@klangman* ]]'
[[ $ID == linuxmint ]] || check "painel: janelas no centro, sem o Cinnamenu; menu padrão só sem o Vicinae" bash -c 'a=$(gsettings get org.cinnamon enabled-applets); [[ $a == *":center:0:grouped-window-list@cinnamon.org:"* && $a != *Cinnamenu@json* ]] && { command -v vicinae >/dev/null && [[ $a != *menu@cinnamon.org* ]] || [[ $a == *":left:0:menu@cinnamon.org:"* ]]; }'
if [[ $ID == linuxmint ]]; then
    check "Meta+Espaço abre o Vicinae, com o servidor ativo e no tema Mocha" bash -c '[[ $(gsettings get org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/dotfiles-vicinae/ binding) == *"<Super>space"* ]] && systemctl --user is-active -q vicinae && vicinae ping >/dev/null && grep -q catppuccin-mocha-sapphire "$HOME/.config/vicinae/settings.json"'
elif command -v vicinae >/dev/null; then
    check "Meta e Meta+Espaço abrem o Vicinae, com o servidor ativo e sem layer-shell" bash -c '[[ $(gsettings get org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/dotfiles-vicinae/ binding) == *Super_L*"<Super>space"* ]] && systemctl --user is-active -q vicinae && vicinae ping >/dev/null && grep -q layer_shell "$HOME/.config/vicinae/settings.json"'
else
    check "Meta+Espaço abre o menu" bash -c 'f=$(ls "$HOME"/.config/cinnamon/spices/menu@cinnamon.org/*.json | tail -1); python3 -c "import json,sys; d=json.load(open(sys.argv[1])); sys.exit(not (d[\"overlay-key\"][\"value\"] == \"Super_L::<Super>space\"))" "$f"'
fi
if [[ $ID == linuxmint ]]; then
    check "Catppuccin Mocha com Sapphire (menus, aplicativos, terminal), ícones Reversal-Slot e papel de parede dos dotfiles" bash -c '
        d=$HOME/.local/share
        [[ -f $d/themes/Mint-Y-Dark-Mocha/cinnamon/cinnamon.css && -f $d/icons/Reversal-Slot/index.theme && -f $d/icons/Reversal-Slot/places/scalable/folder.svg && -f $d/icons/Reversal-dark/index.theme ]] || exit 1
        for k in "org.cinnamon.theme name=Mint-Y-Dark-Mocha" "org.cinnamon.desktop.interface gtk-theme=Mint-Y-Dark-Mocha" "org.gnome.desktop.interface gtk-theme=Mint-Y-Dark-Mocha" "org.cinnamon.desktop.interface icon-theme=Reversal-Slot" "org.x.velocitty palette=Catppuccin Mocha"; do
            [[ $(gsettings get ${k%=*}) == *"${k#*=}"* ]] || { echo "$k"; exit 1; }
        done
        [[ $(gsettings get org.cinnamon.desktop.background picture-uri; gsettings get org.cinnamon.desktop.background picture-uri-list) == *backgrounds/dotfiles.jpg* ]]'
    check "barra única em cima: menu e janelas à esquerda, áreas no centro" bash -c 'a=$(gsettings get org.cinnamon enabled-applets); p=$(gsettings get org.cinnamon panels-enabled); [[ $p == *:top* && $p != *:bottom* && $a == *":left:1:grouped-window-list@cinnamon.org:"* && $a == *":center:0:workspace-switcher@cinnamon.org:"* ]]'
    check "cor de destaque no bloqueio (extensão destaque@kode-d-xeno)" bash -c '[[ -f $HOME/.local/share/cinnamon/extensions/destaque@kode-d-xeno/extension.js && $(gsettings get org.cinnamon enabled-extensions) == *destaque@kode-d-xeno* ]]'
    check "cursor Future em tamanho 20 (Cinnamon e GNOME), sem nomes faltando" bash -c 'for s in org.cinnamon.desktop.interface org.gnome.desktop.interface; do [[ $(gsettings get $s cursor-theme) == *Future-cursors* && $(gsettings get $s cursor-size) == 20 ]] || { echo "$s"; exit 1; }; done; for n in default pointer text wait progress grab grabbing move ew-resize ns-resize nesw-resize nwse-resize all-resize left_ptr hand2 xterm watch; do [[ -e $HOME/.icons/Future-cursors/cursors/$n ]] || { echo "falta $n"; exit 1; }; done'
    check "fonte Inter (interface, título, área de trabalho e bloqueio)" bash -c 'for k in "org.cinnamon.desktop.interface font-name" "org.gnome.desktop.interface font-name" "org.cinnamon.desktop.wm.preferences titlebar-font" "org.nemo.desktop font" "org.cinnamon.desktop.screensaver font-time"; do [[ $(gsettings get $k) == *Inter* ]] || { echo "$k"; exit 1; }; done'
    check "XCURSOR_THEME no login da sessão (~/.xsessionrc)" bash -c '[[ $(unset XCURSOR_THEME; . "$HOME/.xsessionrc"; printenv XCURSOR_THEME) == Future-cursors ]]'
    check "cursor Future no login e no sistema (desktop/cinnamon/linuxmint/login.sh)" bash -c '[[ -r /usr/share/icons/Future-cursors/cursors/default && $(readlink -f /usr/share/icons/default/index.theme) == */Future-cursors/cursor.theme ]] && grep -qx "cursor-theme-name=Future-cursors" /etc/lightdm/slick-greeter.conf && grep -qx "cursor-theme-size=20" /etc/lightdm/slick-greeter.conf'
    check "símbolo na pasta dos dotfiles" bash -c '[[ -f $HOME/.local/share/icons/Mint-Y-Blue/places/48/folder-script.png && $(gio info -a metadata::custom-icon-name "$1") == *folder-script* ]]' _ "$repo"
    check "tela de login: papel de parede e escala normal (desktop/cinnamon/linuxmint/login.sh)" bash -c '[[ -r /usr/share/backgrounds/dotfiles-login ]] && grep -qx "enable-hidpi=off" /etc/lightdm/slick-greeter.conf'
fi
[[ $ID != linuxmint ]] || check "cantos de 8 px iguais em todas as janelas (CSS do GTK e Rounded Corners)" bash -c 'for v in 3 4; do cmp "$1/desktop/cinnamon/linuxmint/gtk-$v.0.css" "$HOME/.config/gtk-$v.0/gtk.css" || exit 1; done; python3 -c "import json,sys; sys.exit(json.load(open(sys.argv[1]))[\"corner-radius\"][\"value\"] != 8)" "$HOME/.config/cinnamon/spices/RoundedCorners@klangman/RoundedCorners@klangman.json"' _ "$repo"
check "o foco segue o mouse" bash -c '[[ $(gsettings get org.cinnamon.desktop.wm.preferences focus-mode) == *sloppy* ]]'
check "GMerry instalado e habilitado" bash -c '[[ -L $HOME/.local/share/cinnamon/extensions/gmerry@jeffersonxc22 && $(gsettings get org.cinnamon enabled-extensions) == *gmerry@jeffersonxc22* ]]'
# Elemento exato '<Super>t' (\x27 é a aspa), para não casar <Super>Tab; inclui os atalhos personalizados.
check "Meta+T livre" python3 -c '
import ast, re, subprocess
g = lambda *a: subprocess.check_output(["gsettings", *a], text=True)
k = "org.cinnamon.desktop.keybindings"
lines = g("list-recursively", k).splitlines()
for i in ast.literal_eval(g("get", k, "custom-list").strip().removeprefix("@as ")):
    lines.append(i + " " + g("get", f"{k}.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/{i}/", "binding").strip())
hits = [l for l in lines if re.search(r"\x27<super>t\x27", l, re.I)]
print(*hits, sep="\n")
raise SystemExit(bool(hits))'
