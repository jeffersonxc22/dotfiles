#!/usr/bin/env bash
# Baixa do cinnamon-spices.linuxmint.com (repositório oficial de extras do
# Cinnamon) a extensão Rounded Corners. Só instala; quem habilita e configura é o apply.sh.
#
# Uso: ./desktop/cinnamon/spices.sh   (idempotente; para atualizar um, apague a pasta dele)
set -euo pipefail
for cmd in curl unzip; do
    command -v "$cmd" >/dev/null || { echo "ERRO: comando '$cmd' não encontrado." >&2; exit 1; }
done
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

for spice in extensions/RoundedCorners@klangman; do
    dir="$HOME/.local/share/cinnamon/${spice%/*}"
    if [[ -d $dir/${spice#*/} ]]; then
        echo "  já instalado: ${spice#*/}"
        continue
    fi
    # shortcut: o site entrega sempre a versão atual, sem checksum fixo (mesma
    # escolha do desktop/gnome/extensions.sh); pinar se um dia quebrar.
    curl -fsSL -o "$tmp/spice.zip" "https://cinnamon-spices.linuxmint.com/files/$spice.zip"
    mkdir -p "$dir"
    unzip -q "$tmp/spice.zip" -d "$dir"
    echo "  instalado:    ${spice#*/}"
done
