#!/usr/bin/env bash
# Instala o cursor Future (yeyushengfan258/Future-cursors) em
# ~/.local/share/icons/Future-cursors, no commit pinado. Só instala; quem aplica
# é o apply.sh (GNOME, Cinnamon) ou o install.sh (Omarchy) de cada desktop. É o
# mesmo que o install.sh do projeto faz: copiar dist/.
#
# Uso: ./common/cursor.sh   (idempotente)
set -euo pipefail
repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=lib.sh
source "$repo/common/lib.sh"

commit=587c14d2f5bd2dc34095a4efbb1a729eb72a1d36
dest="$HOME/.local/share/icons/Future-cursors"
stamp="$dest/.dotfiles-commit"

if [[ $(cat "$stamp" 2>/dev/null) == "$commit" ]]; then
    echo "Future-cursors já instalado ($commit)."
    exit 0
fi
src="$(fetch_repo https://github.com/yeyushengfan258/Future-cursors "$commit" Future-cursors)"
mkdir -p "$dest"
cp -a "$src/dist/." "$dest/"
echo "$commit" >"$stamp"
echo "Future-cursors instalado em $dest"
