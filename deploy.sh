#!/usr/bin/env bash
# Cria os links dos dotfiles com GNU Stow, sem adotar nem substituir arquivos existentes.
#   home/<pacote>          → $HOME   (lista em common/env.sh: home_packages)
#   desktop/<desktop>/home → $HOME   (se o desktop atual tiver arquivos próprios)
set -euo pipefail
repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
command -v stow >/dev/null || { echo "Instale GNU Stow primeiro." >&2; exit 1; }
# shellcheck source=common/env.sh
source "$repo/common/env.sh"
mapfile -t packages < <(home_packages)
desktop_dir="$repo/desktop/$(dotfiles_desktop)"

# Links criados quando os pacotes ficavam na raiz do repositório apontam para
# caminhos que não existem mais, e o stow os trata como conflito. Remove só
# links quebrados nos caminhos que este deploy gerencia; arquivos reais e links
# válidos não são tocados.
prune_orphans() { # prune_orphans <dir do pacote>
    local src link
    while IFS= read -r -d '' src; do
        link="$HOME/${src#"$1"/}"
        if [[ -L $link && ! -e $link ]]; then
            unlink "$link"
            echo "link quebrado removido: $link"
        fi
    done < <(find "$1" -type f -print0)
}
# Um desktop pode preparar o $HOME antes dos links (o Omarchy guarda os
# arquivos de fábrica que os pacotes daqui substituem).
if [[ -x $desktop_dir/pre-deploy.sh ]]; then "$desktop_dir/pre-deploy.sh"; fi

for p in "${packages[@]}"; do prune_orphans "$repo/home/$p"; done
[[ -d $desktop_dir/home ]] && prune_orphans "$desktop_dir/home"

echo "Pacotes: ${packages[*]}"
echo 'Verificando conflitos antes de criar links...'
stow --dir="$repo/home" --target="$HOME" --no-folding --simulate --verbose "${packages[@]}"
stow --dir="$repo/home" --target="$HOME" --no-folding "${packages[@]}"
if [[ -d $desktop_dir/home ]]; then
    stow --dir="$desktop_dir" --target="$HOME" --no-folding --simulate --verbose home
    stow --dir="$desktop_dir" --target="$HOME" --no-folding home
fi
