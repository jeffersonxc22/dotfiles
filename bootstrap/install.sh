#!/usr/bin/env bash
# Entrada única: escolhe o instalador da distro pelo ID de /etc/os-release
# (bootstrap/fedora.sh, bootstrap/pop.sh). O que é comum fica em common.sh.
#
# Uso: ./bootstrap/install.sh   (logo após clonar, dentro da sessão gráfica)
set -euo pipefail
repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck disable=SC1091
. /etc/os-release
[[ -x $repo/bootstrap/$ID.sh ]] || { echo "ERRO: sem instalador para '$ID' (existem: fedora, pop)." >&2; exit 1; }
exec "$repo/bootstrap/$ID.sh"
