#!/usr/bin/env bash
# Tela de login do Linux Mint (slick-greeter) com a cara da sessão: o papel de parede e a cor
# de destaque de agora, a fonte, o cursor, a foto de perfil (~/.face) e a escala normal. Rode de novo depois
# de trocar o papel de parede, a cor ou o cursor: o login não lê nada da home.
#
# Uso: ./desktop/cinnamon/linuxmint/login.sh   (dentro da sessão Cinnamon; pede sudo)
set -euo pipefail
[[ $EUID -ne 0 ]] || { echo "Rode como usuário normal (o script pede sudo)." >&2; exit 1; }

iface=org.cinnamon.desktop.interface
wall="$(python3 - <<'PY'
import re, subprocess, urllib.parse
def get(key):
    return subprocess.run(["gsettings", "get", "org.cinnamon.desktop.background", key], capture_output=True, text=True, check=True).stdout
# O Cinnamon 6.8 guarda a lista por monitor; picture-uri fica vazia depois da migração.
found = re.search(r"file://[^'\"]+", get("picture-uri-list") + get("picture-uri"))
print(urllib.parse.unquote(found.group()[7:]) if found else "")
PY
)"
[[ -r $wall ]] || { echo "ERRO: papel de parede atual não encontrado." >&2; exit 1; }
theme="$(gsettings get $iface gtk-theme | tr -d "'")"
icons="$(gsettings get $iface icon-theme | tr -d "'")"
cursor="$(gsettings get $iface cursor-theme | tr -d "'")"
size="$(gsettings get $iface cursor-size)"
font="$(gsettings get $iface font-name | tr -d "'")"

# Copia a foto para onde o login consegue ler.
if [[ -r $HOME/.face ]]; then
    busctl call org.freedesktop.Accounts "/org/freedesktop/Accounts/User$UID" \
        org.freedesktop.Accounts.User SetIconFile s "$HOME/.face"
fi

# Cursor Future para o sistema inteiro: login, root e o padrão do X (alternativa x-cursor-theme;
# 120 passa a do Mint, 110, sem sair do modo automático). Os temas do Mint já estão em /usr/share.
src="$HOME/.local/share/icons/Future-cursors" dest=/usr/share/icons/Future-cursors
if [[ $cursor == Future-cursors && -d $src/cursors ]]; then
    sudo install -d -m 755 "$dest"
    sudo cp -a --no-preserve=ownership "$src/index.theme" "$src/cursors" "$dest/"
    printf '[Icon Theme]\nName=Future-cursors\nInherits=Future-cursors\n' | sudo tee "$dest/cursor.theme" >/dev/null
    sudo chmod -R a+rX,go-w "$dest"
    sudo update-alternatives --install /usr/share/icons/default/index.theme x-cursor-theme "$dest/cursor.theme" 120
fi

# Tema e ícones gerados na home (catppuccin.sh): o login só lê os do sistema.
for pair in "themes/$theme" "icons/$icons"; do
    if [[ -d $HOME/.local/share/$pair && ! -d /usr/share/$pair || -f /usr/share/$pair/.dotfiles ]]; then
        sudo rm -rf "/usr/share/${pair:?}"
        sudo cp -rT --no-preserve=ownership "$HOME/.local/share/$pair" "/usr/share/$pair"
        sudo touch "/usr/share/$pair/.dotfiles"
        sudo chmod -R a+rX,go-w "/usr/share/$pair"
    fi
done
sudo install -Dm644 "$wall" /usr/share/backgrounds/dotfiles-login
# enable-hidpi=off: o automático olha só a tela do notebook (densa) e dobra a escala de todos os
# monitores. Mantém as outras chaves do arquivo, que é o mesmo do programa "Janela de login".
sudo python3 - "$theme" "$icons" "$cursor" "$size" "$font" <<'PY'
import configparser, sys
path = "/etc/lightdm/slick-greeter.conf"
conf = configparser.ConfigParser(interpolation=None)
conf.optionxform = str
conf.read(path)
if "Greeter" not in conf:
    conf["Greeter"] = {}
theme, icons, cursor, size, font = sys.argv[1:]
conf["Greeter"].update({
    "background": "/usr/share/backgrounds/dotfiles-login",
    "draw-user-backgrounds": "false",
    "enable-hidpi": "off",
    "theme-name": theme,
    "icon-theme-name": icons,
    "cursor-theme-name": cursor,
    "cursor-theme-size": size,
    "font-name": font,
})
with open(path, "w") as f:
    conf.write(f, space_around_delimiters=False)
PY
sudo chmod 644 /etc/lightdm/slick-greeter.conf
echo "Pronto: vale na próxima tela de login."
