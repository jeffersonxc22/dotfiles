#!/usr/bin/env bash
# keyd (remapeamento dos teclados Logitech, ver system/keyd/README.md).
# Onde a distro tem pacote (CachyOS/Arch), quem chama instala o pacote e passa
# KEYD_FROM_DISTRO=1. Sem pacote (Fedora, Pop!_OS), vale a forma oficial do
# projeto: compilar a tag fixa e `make install`.
# Depois liga system/keyd/keyd/logitech.conf em /etc/keyd via stow.
#
# Uso: ./common/keyd.sh   (idempotente; pede sudo)
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=lib.sh
source "$repo/common/lib.sh"
tag=v2.6.0

if [[ -n ${KEYD_FROM_DISTRO:-} ]]; then
    require_cmd keyd stow
else
    require_cmd git make gcc stow
    if [[ $(keyd --version 2>/dev/null) != *"${tag#v}"* ]]; then
        src="$(fetch_repo https://github.com/rvaiya/keyd "$tag" keyd)"
        make -C "$src"
        sudo make -C "$src" install # /usr/local/bin/keyd e /usr/local/lib/systemd/system/keyd.service
    fi
fi

# Um link antigo de outra localização do repositório (por exemplo, depois de
# renomear ~/dotfiles para ~/.dotfiles) fica quebrado e o stow o trata como
# conflito. Remove só links órfãos; arquivos reais não são tocados.
keyd_link=/etc/keyd/logitech.conf
if [[ -L $keyd_link && ! -e $keyd_link ]]; then
    sudo rm -f "$keyd_link"
fi
sudo stow --dir="$repo/system" --no-folding --simulate --target=/etc keyd
sudo stow --dir="$repo/system" --no-folding --target=/etc keyd
sudo keyd check "$keyd_link"
sudo systemctl daemon-reload
if systemctl is-active -q keyd; then
    echo "Link do keyd aplicado. Rode: sudo keyd reload"
else
    echo "Link do keyd aplicado. Rode: sudo systemctl enable --now keyd"
fi
echo "keyd $(keyd --version 2>/dev/null | head -1) configurado (emergência: Backspace + Esc + Enter)."
