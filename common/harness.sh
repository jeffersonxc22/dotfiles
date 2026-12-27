#!/usr/bin/env bash
# Liga o harness (repositório privado, clonado à mão) ao Claude Code: regras,
# status line, skills, settings e mods. Segue o INSTALL.md de lá. As settings vêm
# do harness com os caminhos desta máquina, sem os hooks de programas que não
# existem aqui. Settings que já conhecem o harness não são regravadas.
#
# Uso: ./common/harness.sh [pasta do harness]   (idempotente; vale em sessões novas)
set -euo pipefail
root="${1:-}"
for d in "$HOME/Projetos/harness" "$HOME/Work/IA/harness"; do
    [[ -n $root || ! -d $d ]] || root="$d"
done
[[ -n $root && -f $root/AGENTS.md ]] || { echo "ERRO: harness não encontrado; clone em ~/Projetos/harness ou passe a pasta." >&2; exit 1; }
root="$(cd "$root" && pwd -P)"
for cmd in stow claude python3 jq; do
    command -v "$cmd" >/dev/null || { echo "ERRO: comando '$cmd' não encontrado." >&2; exit 1; }
done

echo "== Regras, status line e skills"
mkdir -p "$HOME/.claude/skills"
stow -d "$root/adapters" -t "$HOME/.claude" claude
stow -d "$root" -t "$HOME/.claude/skills" skills

echo "== Settings"
python3 - "$root" <<'PY'
import json, os, re, shlex, shutil, sys, time

root, home = sys.argv[1], os.path.expanduser("~")
dst = f"{home}/.claude/settings.json"
cur = json.load(open(dst)) if os.path.exists(dst) else {}
if "xfkode" in cur.get("extraKnownMarketplaces", {}):
    print("  já ligadas ao harness: mantidas")
    raise SystemExit

raw = open(f"{root}/adapters/claude/settings.json").read()
old = json.loads(raw)["extraKnownMarketplaces"]["xfkode"]["source"]["path"]  # o harness na máquina de origem
old_home = re.match(r"/home/[^/]+", old)[0]
new = json.loads(re.sub(rf"{re.escape(old_home)}(?=/)", home, raw.replace(old, root)))

def runs(command):  # o programa e os scripts citados existem aqui?
    words = shlex.split(command)
    return shutil.which(words[0]) and all(os.path.exists(w) for w in words if w.startswith("/"))

for event, groups in list(new.get("hooks", {}).items()):
    for group in groups:
        for hook in list(group["hooks"]):
            if not runs(hook["command"]):
                group["hooks"].remove(hook)
                print(f"  hook {event} pulado, falta o programa: {hook['command']}")
    new["hooks"][event] = [g for g in groups if g["hooks"]]
    if not new["hooks"][event]:
        del new["hooks"][event]

if cur:
    shutil.copy2(dst, f"{dst}.antes-harness-{int(time.time())}")
with open(dst + ".new", "w") as f:
    json.dump({**new, **cur}, f, indent=2, ensure_ascii=False)
    f.write("\n")
os.replace(dst + ".new", dst)
print("  gravadas; o que já havia aqui prevaleceu")
PY

echo "== Mods e plugins ligados nas settings"
have="$(claude plugin marketplace list)"
while IFS=$'\t' read -r name source; do
    grep -q "❯ $name\b" <<<"$have" && grep -qF "$source" <<<"$have" || claude plugin marketplace add "$source" </dev/null
done < <(jq -r '.extraKnownMarketplaces | to_entries[] | [.key, (.value.source.repo // .value.source.path)] | @tsv' "$HOME/.claude/settings.json")
installed="$(claude plugin list --json </dev/null | jq -r '.[].id')"
failed=()
while read -r plugin; do
    grep -qxF "$plugin" <<<"$installed" || claude plugin install "$plugin" --scope user </dev/null || failed+=("$plugin")
done < <(jq -r '.enabledPlugins | to_entries[] | select(.value) | .key' "$HOME/.claude/settings.json")
((${#failed[@]} == 0)) || { echo "Não instalados: ${failed[*]}" >&2; exit 1; }
echo "Pronto. Abra uma sessão nova do Claude Code."
