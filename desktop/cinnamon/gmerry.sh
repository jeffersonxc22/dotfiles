#!/usr/bin/env bash
# Gaps e tiling no Cinnamon pela extensão GMerry, que mora em repositório
# próprio (~/Work/gmerry; no Linux Mint, ~/Projetos/gmerry) e tem uma versão para o Cinnamon na pasta cinnamon/.
# Atalhos, limitações e recuperação estão no README de lá. Aqui: clone e
# instalação.
#
# Uso: ./desktop/cinnamon/gmerry.sh   (dentro da sessão Cinnamon; idempotente)
set -euo pipefail
# shellcheck disable=SC1091
. /etc/os-release
if [[ $ID == linuxmint ]]; then gmerry="$HOME/Projetos/gmerry"; else gmerry="$HOME/Work/gmerry"; fi

# GIT_TERMINAL_PROMPT=0: sem o repositório no ar, o git pararia pedindo senha.
if [[ ! -d $gmerry ]]; then
    GIT_TERMINAL_PROMPT=0 git clone https://github.com/kode-d-xeno/gmerry "$gmerry" || true
fi
# Sai com 0 para não derrubar o resto do instalador; o verify.sh acusa a falta.
if [[ ! -x $gmerry/cinnamon/install.sh ]]; then
    echo "  GMerry não instalado: $gmerry/cinnamon/install.sh não existe ou não é executável. Sem gaps nem tiling." >&2
    exit 0
fi
"$gmerry/cinnamon/install.sh"
