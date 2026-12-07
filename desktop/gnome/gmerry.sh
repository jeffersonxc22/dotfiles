#!/usr/bin/env bash
# Gaps e tiling no GNOME pela extensão GMerry, que mora em repositório próprio
# (~/Áreas/gmerry): reparte as janelas em BTree, como o Krohnkite, com animação,
# Monocle e um indicador na barra. Atalhos, preferências e testes estão no
# README de lá. Aqui: as opções da Rounded Window Corners para a janela
# maximizada manter os cantos, e a instalação do GMerry.
#
# Uso: ./desktop/gnome/gmerry.sh   (dentro da sessão GNOME; idempotente)
set -euo pipefail
gmerry="$HOME/Áreas/gmerry"

# Maximizada de verdade, a janela perde cantos arredondados e sombra (é o app
# que os desenha). A Rounded Window Corners Reborn (extensions.sh) recorta os
# cantos por cima; aqui ficam as opções dela para valer também na maximizada.
rwc=/org/gnome/shell/extensions/rounded-window-corners-reborn
dconf write "$rwc/skip-libadwaita-app" false # senão os apps libadwaita ficam quadrados
dconf write "$rwc/keep-shadow-for-maximized-fullscreen" true
# Sem borda aqui (seria igual em todas as janelas): quem desenha a borda, só na janela em foco, é o GMerry.
dconf write "$rwc/border-width" 0
# No primeiro início a extensão redefine as opções de canto (settings-version
# ainda vazio); gravar antes disso seria perdido.
if [[ -n $(dconf read "$rwc/settings-version") ]]; then
    dconf write "$rwc/global-rounded-corner-settings" "{'padding': <{'left': <uint32 1>, 'right': <uint32 1>, 'top': <uint32 1>, 'bottom': <uint32 1>}>, 'keepRoundedCorners': <{'maximized': <true>, 'fullscreen': <false>}>, 'borderRadius': <uint32 15>, 'smoothing': <0>, 'borderColor': <[0.208, 0.518, 0.894, 1.0]>, 'enabled': <true>}"
else
    echo "  cantos na janela maximizada: rode este script de novo depois do próximo login."
fi

# GIT_TERMINAL_PROMPT=0: sem o repositório no ar, o git pararia pedindo senha.
if [[ ! -d $gmerry ]]; then
    GIT_TERMINAL_PROMPT=0 git clone https://github.com/jeffersonxc22/gmerry "$gmerry" || true
fi
# Sai com 0 para não derrubar o resto do instalador; o verify.sh acusa a falta.
if [[ ! -x $gmerry/install.sh ]]; then
    echo "  GMerry não instalado: $gmerry não existe e o clone falhou. Sem gaps nem tiling." >&2
    exit 0
fi
"$gmerry/install.sh"
