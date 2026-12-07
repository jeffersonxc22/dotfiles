#!/usr/bin/env bash
# Parte de interface do Omarchy (Hyprland + shell do Omarchy). Tema, barra,
# menus e atalhos de fábrica ficam com a distro; aqui entram só os overrides
# pessoais, como links para desktop/omarchy/home (ver README.md desta pasta).
#
# Uso: ./install.sh desktop   (dentro da sessão do Omarchy; idempotente)
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
# shellcheck source=../../common/ui.sh
source "$repo/common/ui.sh"
# shellcheck source=../../common/common.sh
source "$repo/common/common.sh"
[[ $EUID -ne 0 ]] || { echo "Rode como usuário normal (sem sudo)." >&2; exit 1; }
[[ $ID == omarchy ]] || { echo "ERRO: desktop/omarchy só vale no Omarchy." >&2; exit 1; }
UI_COMPACT=1 ui_banner 3 "Omarchy: overrides do Hyprland e da sessão"
trap 'ui_fail $?' ERR

step 1 "Links dos overrides (desktop/omarchy/home)"
# O deploy.sh chama o pre-deploy.sh, que guarda os arquivos de fábrica substituídos.
"$repo/deploy.sh"

step 2 "Pastas de captura dentro do PARA"
# O Omarchy pede que a pasta de gravações exista (uwsm/env.d/20-dotfiles-para).
mkdir -p "$HOME/Recursos/Imagens/Screenshots" "$HOME/Recursos/Vídeos/Screencasts"

step 3 "Hyprland: recarrega e confere a configuração"
if [[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]]; then
    hyprctl reload >/dev/null
    errors="$(hyprctl configerrors)"
    if [[ -n ${errors//[[:space:]]/} ]]; then
        echo "$errors" >&2
        echo "ERRO: o Hyprland recusou a configuração acima." >&2
        exit 1
    fi
else
    ui_warn "fora da sessão do Hyprland: configuração não conferida."
fi

ui_done "As pastas de captura valem no próximo login."
