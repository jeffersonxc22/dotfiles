#!/usr/bin/env bash
# Tela de login do Linux Mint (slick-greeter) com a cara da sessão: o papel de parede e a cor
# de destaque de agora, a foto de perfil (~/.face) e a escala normal. Rode de novo depois de
# trocar o papel de parede ou a cor: o login não lê nada da home.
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

# Copia a foto para onde o login consegue ler.
if [[ -r $HOME/.face ]]; then
    busctl call org.freedesktop.Accounts "/org/freedesktop/Accounts/User$UID" \
        org.freedesktop.Accounts.User SetIconFile s "$HOME/.face"
fi

sudo install -Dm644 "$wall" /usr/share/backgrounds/dotfiles-login
# enable-hidpi=off: o automático olha só a tela do notebook (densa) e dobra a escala de todos os
# monitores. Mantém as outras chaves do arquivo, que é o mesmo do programa "Janela de login".
sudo python3 - "$theme" "$icons" "$cursor" <<'PY'
import configparser, sys
path = "/etc/lightdm/slick-greeter.conf"
conf = configparser.ConfigParser(interpolation=None)
conf.optionxform = str
conf.read(path)
if "Greeter" not in conf:
    conf["Greeter"] = {}
theme, icons, cursor = sys.argv[1:]
conf["Greeter"].update({
    "background": "/usr/share/backgrounds/dotfiles-login",
    "draw-user-backgrounds": "false",
    "enable-hidpi": "off",
    "theme-name": theme,
    "icon-theme-name": icons,
    "cursor-theme-name": cursor,
})
with open(path, "w") as f:
    conf.write(f, space_around_delimiters=False)
PY
sudo chmod 644 /etc/lightdm/slick-greeter.conf
echo "Pronto: vale na próxima tela de login."
