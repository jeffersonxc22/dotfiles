#!/usr/bin/env bash
# Chamado pelo deploy.sh antes do stow. O Omarchy cria arquivos reais em
# ~/.config (hypr/input.lua etc.) e o stow não substitui arquivo existente.
# Para cada arquivo de desktop/omarchy/home que ainda é um arquivo real no
# $HOME, guarda o original em ~/.local/state/dotfiles/ e libera o caminho.
# Links (os do próprio stow) não são tocados; nada é apagado.
#
# Uso: ./desktop/omarchy/pre-deploy.sh   (idempotente)
set -euo pipefail

pkg="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/home"
backup="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/omarchy-original-$(date +%Y%m%d%H%M%S)"

while IFS= read -r -d '' src; do
    rel="${src#"$pkg"/}"
    dst="$HOME/$rel"
    [[ -f $dst && ! -L $dst ]] || continue
    mkdir -p "$backup/$(dirname "$rel")"
    mv "$dst" "$backup/$rel"
    echo "original do Omarchy guardado: ~/$rel → $backup/$rel"
done < <(find "$pkg" -type f -print0)
