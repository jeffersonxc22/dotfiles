#!/usr/bin/env bash
# Parte de interface do COSMIC, independente da distro: ícones Slot, cursor e
# tema Catppuccin oficial. O COSMIC guarda o resto no formato que ele mesmo
# grava, então o que falta é aplicado uma vez pela tela de Configurações
# (ver README.md desta pasta) e depois trazido para desktop/cosmic/home/.
#
# Uso: ./install.sh desktop   (dentro da sessão COSMIC; idempotente)
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
# shellcheck source=../../common/ui.sh
source "$repo/common/ui.sh"
# shellcheck source=../../common/common.sh
source "$repo/common/common.sh"
# shellcheck source=../../common/lib.sh
source "$repo/common/lib.sh"
[[ $EUID -ne 0 ]] || { echo "Rode como usuário normal (sem sudo)." >&2; exit 1; }
UI_COMPACT=1 ui_banner 2 "COSMIC: tema, ícones e cursor"
sudo -v
trap 'ui_fail $?' ERR

step 1 "Pacotes do COSMIC nesta distro (desktop/cosmic/packages.$ID.txt)"
mapfile -t packages < <(desktop_package_list cosmic)
pkg_install "${packages[@]}"

step 2 "Tema: ícones Slot, cursor e Catppuccin oficial para o COSMIC"
"$repo/common/theme-assets.sh"
catppuccin="$(fetch_repo https://github.com/catppuccin/cosmic-desktop 95e81098042dd2102f0b258f6990f886c5759692 catppuccin-cosmic)"
# Aplicativos GTK leem ícones e cursor do gsettings.
gsettings set org.gnome.desktop.interface cursor-theme catppuccin-mocha-sapphire-cursors 2>/dev/null || true
gsettings set org.gnome.desktop.interface icon-theme Slot-Dark-Tray 2>/dev/null || true

ui_done "Falta o ajuste manual abaixo."
cat <<EOF

  Falta aplicar no COSMIC, uma vez, pela tela de Configurações (ver desktop/cosmic/README.md):
    Aparência → Importar:  $catppuccin/themes/cosmic-settings/catppuccin-mocha-sapphire+round.ron
    Aparência → Ícones:    Slot-Dark-Tray
    Terminal → Esquemas de cor → Importar:  $catppuccin/themes/cosmic-term/catppuccin-mocha.ron
    Terminal → Fonte:      JetBrainsMono Nerd Font, tamanho 16
    Papel de parede:       $repo/common/wallpaper.jpg
EOF
