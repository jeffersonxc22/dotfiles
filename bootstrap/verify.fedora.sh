# Conferências do Fedora KDE (sourced por verify.sh; usa check e link_to).
dm="$(basename "$(readlink -f /etc/systemd/system/display-manager.service)" .service)"
dm_home="$(getent passwd "$dm" | cut -d: -f6)"
for c in podman kitty kpackagetool6 kwriteconfig6 kvantummanager; do check "cmd $c" command -v "$c"; done
check "função podman-gpu" zsh -ic '(( $+functions[podman-gpu] ))'
check "link ~/.config/kitty/kitty.conf" link_to "$HOME/.config/kitty/kitty.conf"
check "atalhos do Dolphin apontam para pastas que existem" bash -c 'grep -oP "bookmark href=\"file://\K[^\"]+" "$HOME/.local/share/user-places.xbel" | while read -r p; do [[ -d $p ]] || { echo "$p"; exit 1; }; done'
echo "## Plasma / tema"
check "Krohnkite" test -f "$HOME/.local/share/kwin/scripts/krohnkite/metadata.json"
check "Geometry Change" test -f "$HOME/.local/share/kwin/effects/kwin4_effect_geometry_change/metadata.json"
check "scripts KWin dos dotfiles" test -f "$HOME/.local/share/kwin/scripts/workspace-move-follow/metadata.json"
check "ColorScheme=CatppuccinMochaSapphire" bash -c '[[ $(kreadconfig6 --group General --key ColorScheme) == CatppuccinMochaSapphire ]]'
check "sem AccentColor personalizado" bash -c '[[ -z $(kreadconfig6 --group General --key AccentColor) ]]'
check "seleção = Sapphire" bash -c '[[ $(kreadconfig6 --group Colors:Selection --key BackgroundNormal | tr -d " ") == 116,199,236 ]]'
check "widgetStyle=kvantum" bash -c '[[ $(kreadconfig6 --group KDE --key widgetStyle) == kvantum ]]'
check "Kvantum LayanDark" bash -c 'grep -q LayanDark "$HOME/.config/Kvantum/kvantum.kvconfig"'
check "decoração Aurorae Layan" bash -c '[[ $(kreadconfig6 --file kwinrc --group org.kde.kdecoration2 --key theme) == __aurorae__svg__Layan ]]'
check "cursor Catppuccin Mocha Sapphire" bash -c '[[ $(kreadconfig6 --file kcminputrc --group Mouse --key cursorTheme) == catppuccin-mocha-sapphire-cursors ]]'
check "ícones Slot-Dark-Tray (KDE)" bash -c '[[ $(kreadconfig6 --group Icons --key Theme) == Slot-Dark-Tray ]]'
check "ícones Slot-Dark-Tray (GTK)" grep -qx gtk-icon-theme-name=Slot-Dark-Tray "$HOME/.config/gtk-3.0/settings.ini"
check "bandeja Papirus-Dark" test -e "$HOME/.local/share/icons/Slot-Dark-Tray/22x22/panel/network-wireless-signal-excellent.svg"
check "painel opaco" bash -c 'grep -q "^panelOpacity=1" "$HOME/.config/plasmashellrc"'
check "Kvantum sem blur/transparência" bash -c 'f=$HOME/.config/Kvantum/Layan/LayanDark.kvconfig; grep -qx blurring=false "$f" && grep -qx translucent_windows=false "$f" && grep -qx highlight.color=#74c7ec "$f"'
check "KWin blur desligado" bash -c '[[ $(kreadconfig6 --file kwinrc --group Plugins --key blurEnabled) == false ]]'
check "pager antes da bandeja" python3 -c '
import re,os
t=open(os.path.expanduser("~/.config/plasma-org.kde.plasma.desktop-appletsrc")).read()
pl={(c,a):p for c,a,p in re.findall(r"^\[Containments\]\[(\d+)\]\[Applets\]\[(\d+)\]\n(?:[^\[\n].*\n)*?plugin=(\S+)",t,re.M)}
for c,o in re.findall(r"^\[Containments\]\[(\d+)\]\[General\]\nAppletOrder=(\S+)",t,re.M):
    k=[pl.get((c,a)) for a in o.split(";")]
    if "org.kde.plasma.pager" in k and "org.kde.plasma.systemtray" in k:
        assert k.index("org.kde.plasma.systemtray")-k.index("org.kde.plasma.pager")==1; break
else: raise SystemExit(1)'
check "Flatpak override global" bash -c 'flatpak override --user --show | grep -q ICON_THEME=Slot-Dark-Tray'
check "kitty oficial" bash -c '[[ $(readlink -f "$(command -v kitty)") == "$HOME/.local/kitty.app/"* ]]'
check "terminal padrão KDE = kitty" bash -c '[[ $(kreadconfig6 --group General --key TerminalService) == kitty.desktop ]]'
check "krohnkite habilitado" bash -c '[[ $(kreadconfig6 --file kwinrc --group Plugins --key krohnkiteEnabled) == true ]]'
check "krohnkite carregado" bash -c '[[ $(busctl --user call org.kde.KWin /Scripting org.kde.kwin.Scripting isScriptLoaded s krohnkite) == "b true" ]]'
check "10 áreas de trabalho" bash -c '(( $(busctl --user get-property org.kde.KWin /VirtualDesktopManager org.kde.KWin.VirtualDesktopManager count | cut -d" " -f2) >= 10 ))'
check "unit de monitores ativa" systemctl --user is-enabled -q dotfiles-monitors.service
check "layout DP-1 primária / notebook off" python3 -c 'import json,subprocess; o={x["name"]:x for x in json.loads(subprocess.check_output(["kscreen-doctor","--json"],text=True))["outputs"]}; assert o["DP-1"]["enabled"] and o["DP-1"]["priority"]==1; assert o.get("DP-3",{}).get("enabled"); assert not o["eDP-1"]["enabled"]'
check "Kvantum SVG em Catppuccin" grep -q 74c7ec "$HOME/.config/Kvantum/Layan/LayanDark.svg"
check "diálogos opacos (Layan)" bash -c 'for f in "$HOME/.local/share/plasma/desktoptheme/Layan/dialogs/background.svg" "$HOME/.local/share/plasma/desktoptheme/Layan/translucent/dialogs/background.svg"; do grep -q "dotfiles-opaque-background" "$f" || exit 1; done'
check "transparência adaptativa do Layan desligada" python3 -c 'import configparser,os; c=configparser.ConfigParser(); c.read(os.path.expanduser("~/.local/share/plasma/desktoptheme/Layan/metadata.desktop")); assert c["AdaptiveTransparency"]["enabled"].lower()=="false"'
check "greeter ($dm) com esquema Catppuccin" bash -c 'f="$1/.config/kdeglobals"; grep -q "ColorScheme=CatppuccinMochaSapphire" "$f" 2>/dev/null || sudo -n grep -q "ColorScheme=CatppuccinMochaSapphire" "$f"' _ "$dm_home"
check "greeter ($dm) com cursor Catppuccin" bash -c 'f="$1/.config/kcminputrc"; grep -q "cursorTheme=catppuccin-mocha-sapphire-cursors" "$f" 2>/dev/null || sudo -n grep -q "cursorTheme=catppuccin-mocha-sapphire-cursors" "$f"' _ "$dm_home"
check "kitty-colors.path ativo" systemctl --user is-active kitty-colors.path
check "kitty-theme.conf" test -s "$HOME/.cache/dotfiles/kitty-theme.conf"
check "papel de parede na área de trabalho" grep -q "^Image=file://$HOME/.local/share/wallpapers/dotfiles.jpg" "$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc"
check "papel de parede no bloqueio" bash -c '[[ $(kreadconfig6 --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General --key Image) == */wallpapers/dotfiles.jpg ]]'
check "papel de parede no login" bash -c '[[ $(kreadconfig6 --file /etc/plasmalogin.conf --group Greeter --group Wallpaper --group org.kde.image --group General --key Image) == file:///usr/share/wallpapers/dotfiles.jpg ]]'
