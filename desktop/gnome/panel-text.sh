#!/usr/bin/env bash
# Texto e ícones pretos na barra superior do GNOME. O Blur my Shell só troca o
# fundo da barra, não a cor do texto; isso é feito por uma extensão local
# mínima (só CSS) em extensions/panel-black-text@dotfiles, ligada por symlink.
#
# Uso: ./desktop/gnome/panel-text.sh   (dentro da sessão GNOME; idempotente)
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
uuid=panel-black-text@dotfiles
dest="$HOME/.local/share/gnome-shell/extensions/$uuid"

mkdir -p "$(dirname "$dest")"
ln -sfn "$here/extensions/$uuid" "$dest"

# Já carregada: desliga e liga para reler o stylesheet.css.
if gnome-extensions info "$uuid" 2>/dev/null | grep -q ACTIVE; then
    gnome-extensions disable "$uuid"
fi
# `gnome-extensions enable` falha enquanto o Shell não carregou a extensão
# (recém-instalada no Wayland): nesse caso grava direto na lista de habilitadas.
if ! gnome-extensions enable "$uuid" 2>/dev/null; then
    python3 - "$uuid" <<'PY'
import ast, subprocess, sys

args = ["org.gnome.shell", "enabled-extensions"]
raw = subprocess.check_output(["gsettings", "get", *args], text=True).strip()
enabled = ast.literal_eval(raw.removeprefix("@as "))
if sys.argv[1] not in enabled:
    subprocess.run(["gsettings", "set", *args, str(enabled + [sys.argv[1]])], check=True)
PY
    echo "  habilitada; o GNOME só a carrega no próximo login."
fi
