#!/usr/bin/env bash
# Liga a configuração do Claude Code ao $HOME a partir do harness, um
# repositório privado à parte. Settings, status line, skills e mods ficam lá;
# aqui fica só este passo, porque este repositório é público e as settings
# citam dados de trabalho.
#
# Não substitui arquivo real nem link que aponte para outro lugar: avisa e segue.
# Os mods não são instalados aqui; o comando está no INSTALL.md do harness.
#
# Uso: ./common/claude.sh   (idempotente)
#   HARNESS_ROOT  pasta do harness (padrão: ~/Work/IA/harness)
#   HARNESS_URL   de onde clonar se a pasta não existir
set -euo pipefail

harness="${HARNESS_ROOT:-$HOME/Work/IA/harness}"
url="${HARNESS_URL:-git@github.com:jeffersonxc22/harness.git}"
claude="$HOME/.claude"

if [[ ! -d $harness/.git && ! -f $harness/.git ]]; then
    echo "→ clonando o harness em $harness"
    mkdir -p "$(dirname "$harness")"
    git clone --quiet "$url" "$harness"
fi

link() { # link <alvo> <caminho>
    local target=$1 path=$2
    if [[ ! -e $target ]]; then
        echo "AVISO: $target não existe no harness; pulado" >&2
    elif [[ -L $path ]]; then
        [[ $(readlink -f "$path") == "$(readlink -f "$target")" ]] ||
            echo "AVISO: $path aponta para outro lugar; mantido" >&2
    elif [[ -e $path ]]; then
        if cmp -s "$target" "$path"; then
            echo "AVISO: $path é uma cópia igual à do harness, não um link; mantido" >&2
        else
            echo "AVISO: $path existe e difere do harness; mantido" >&2
        fi
    else
        ln -s "$target" "$path" && echo "linkado: $path"
    fi
}

mkdir -p "$claude/skills"

# Instruções globais. O Omarchy já liga ~/.claude/CLAUDE.md a ~/.agents/AGENTS.md;
# lá basta esse arquivo importar o AGENTS.md do harness.
agents="$HOME/.agents/AGENTS.md"
import="@${harness/#$HOME/\~}/AGENTS.md"
if [[ -f $agents ]]; then
    if ! grep -qxF "$import" "$agents"; then
        printf '\n%s\n' "$import" >>"$agents"
        echo "import do harness acrescentado em $agents"
    fi
else
    link "$harness/AGENTS.md" "$claude/CLAUDE.md"
fi

link "$harness/adapters/claude/statusline-command.sh" "$claude/statusline-command.sh"
for skill in "$harness"/skills/*/; do
    [[ -d $skill ]] || continue
    skill=${skill%/}
    link "$skill" "$claude/skills/$(basename "$skill")"
done

# Cópia, não link: o Claude regrava o settings.json.
src="$harness/adapters/claude/settings.json" dst="$claude/settings.json"
if [[ ! -e $src ]]; then
    echo "AVISO: $src não existe no harness; pulado" >&2
elif [[ ! -e $dst ]]; then
    cp "$src" "$dst" && echo "copiado: $dst"
elif ! cmp -s "$src" "$dst"; then
    echo "AVISO: $dst difere do harness; mantido. Compare com: diff $src $dst" >&2
fi

echo "Claude Code ligado ao harness. Mods: seção \"Mods do Claude Code\" de $harness/INSTALL.md"
