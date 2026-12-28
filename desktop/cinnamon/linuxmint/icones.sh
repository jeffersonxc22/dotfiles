#!/usr/bin/env bash
# Monta o tema de ícones do Linux Mint, Reversal-Slot: os ícones do Reversal
# (yeyushengfan258/Reversal-icon-theme, GPL-3.0) com as pastas do Slot Beauty Dark
# (gnome-look.org/p/2371169, GPL-3.0), e o Slot Beauty cobrindo o que o Reversal não tem.
#
# Como: o Reversal-Slot é uma camada fina cujos diretórios places/ são links para os do
# Slot Beauty, e que herda o Reversal-dark e depois o Slot Beauty. O terminal do Mint
# (velocitty) não existe em nenhum dos dois: ganha o ícone de terminal do Reversal.
#
# Uso: ./desktop/cinnamon/linuxmint/icones.sh   (idempotente; só instala, quem aplica é o catppuccin.sh)
set -euo pipefail

icons="${XDG_DATA_HOME:-$HOME/.local/share}/icons"
slot_name=Slot-Beauty-Dark-Icons-V-3
slot="$icons/$slot_name"
reversal="$icons/Reversal"
dst="$icons/Reversal-Slot"
for cmd in curl tar xz rsync sha256sum git python3; do
    command -v "$cmd" >/dev/null || { echo "ERRO: comando '$cmd' não encontrado." >&2; exit 1; }
done
mkdir -p "$icons"

# --- Slot Beauty ------------------------------------------------------------
# O gnome-look só entrega links assinados e temporários, então o link vem da API a cada
# instalação e o arquivo é conferido pelo sha256 fixado aqui. Quando o autor publicar outra
# versão, o sha256 deixa de bater: confira o arquivo novo e atualize slot_name, slot_file e slot_sha.
slot_id=2371169
slot_file=Slot-Beauty-Dark-Icons-V-3.tar.xz
slot_sha=da3713216283c319ad9d3ec20028db533e9e87f3189e3254e922126fb6b0d998
if [[ ! -f $slot/index.theme || $(cat "$slot/.version" 2>/dev/null) != "$slot_sha" ]]; then
    echo "== Ícones Slot Beauty Dark (gnome-look.org/p/$slot_id)"
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT
    url="$(curl -fsSL "https://api.opendesktop.org/ocs/v1/content/data/$slot_id?format=json" |
        python3 -c 'import json, sys
d = json.load(sys.stdin)["data"][0]
print(next((d["downloadlink" + k[12:]] for k in d if k.startswith("downloadname") and d[k] == sys.argv[1]), ""))' "$slot_file")"
    [[ $url == https://*.pling.com/* ]] || { echo "ERRO: a API do gnome-look não devolveu o link de $slot_file." >&2; exit 1; }
    curl -fsSL -o "$tmp/$slot_file" "$url"
    echo "$slot_sha  $tmp/$slot_file" | sha256sum -c --quiet ||
        { echo "ERRO: o $slot_file mudou (versão nova?); atualize slot_name, slot_file e slot_sha em $0." >&2; exit 1; }
    mkdir "$tmp/x"
    tar --warning=no-unknown-keyword --no-same-owner -xJf "$tmp/$slot_file" -C "$tmp/x" "$slot_name"
    rsync -a --delete --exclude='icon-theme.cache' "$tmp/x/$slot_name/" "$slot/"
    echo "$slot_sha" >"$slot/.version"
    gtk-update-icon-cache -f -t "$slot" >/dev/null 2>&1 || true
fi

# --- Reversal ---------------------------------------------------------------
# Fetch raso do commit fixado. O install.sh do tema só copia para Reversal e Reversal-dark.
reversal_commit=2c8122287e3bad5a6bf860ddd8c7e3b78cf4d451
if [[ ! -f $reversal/index.theme || ! -f $icons/Reversal-dark/index.theme || $(cat "$reversal/.dotfiles-commit" 2>/dev/null) != "$reversal_commit" ]]; then
    echo "== Ícones Reversal (yeyushengfan258/Reversal-icon-theme)"
    src="${XDG_CACHE_HOME:-$HOME/.cache}/dotfiles/src/reversal-icon-theme"
    [[ -d $src/.git ]] || { git init --quiet "$src"; git -C "$src" remote add origin https://github.com/yeyushengfan258/Reversal-icon-theme; }
    git -C "$src" fetch --quiet --depth 1 origin "$reversal_commit"
    git -C "$src" checkout --quiet --force FETCH_HEAD
    "$src/install.sh" -d "$icons" >/dev/null
    echo "$reversal_commit" >"$reversal/.dotfiles-commit"
fi

# --- Reversal-Slot: pastas do Slot Beauty por cima do Reversal ----------------
for f in "$slot/places/scalable/folder.svg" "$slot/places/16/folder.svg" "$reversal/apps/scalable/utilities-terminal.svg"; do
    [[ -e $f ]] || { echo "ERRO: $f não existe." >&2; exit 1; }
done
build="$(mktemp -d "$icons/.Reversal-Slot.XXXXXX")"
mkdir -p "$build/places" "$build/apps/scalable"
ln -s "../../$slot_name/places/16" "$build/places/16"
ln -s "../../$slot_name/places/scalable" "$build/places/scalable"
ln -s ../../../Reversal/apps/scalable/utilities-terminal.svg "$build/apps/scalable/velocitty.svg"
ln -s velocitty.svg "$build/apps/scalable/org.x.velocitty.svg"
cat >"$build/index.theme" <<EOF
[Icon Theme]
Name=Reversal-Slot
Comment=Reversal com as pastas do Slot Beauty
Inherits=Reversal-dark,$slot_name,Adwaita,hicolor
Example=folder
Directories=places/16,places/scalable,apps/scalable

[places/16]
Context=Places
Size=16
Type=Fixed

[places/scalable]
Context=Places
Size=512
MinSize=16
MaxSize=512
Type=Scalable

[apps/scalable]
Context=Applications
Size=64
MinSize=16
MaxSize=512
Type=Scalable
EOF
rm -rf "$dst"
mv "$build" "$dst"
chmod 755 "$dst"
echo "Reversal-Slot montado em $dst (pastas do Slot Beauty; o resto vem do Reversal e, na falta, do Slot Beauty)."
