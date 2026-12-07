#!/usr/bin/env bash
# Extensões do GNOME Shell vindas do extensions.gnome.org: instala as que
# faltam e habilita todas. Só instala e habilita; as preferências de cada uma
# (dconf em /org/gnome/shell/extensions/) não são versionadas aqui, fora as da
# Rounded Window Corners, que o gmerry.sh grava.
#
# O GSConnect fica em gsconnect.sh (tem firewall e pareamento) e a de texto
# preto da barra, que é local, em panel-text.sh.
#
# Uso: ./desktop/gnome/extensions.sh   (dentro da sessão GNOME; idempotente)
set -euo pipefail

extensions=(
    appindicatorsupport@rgcjonas.gmail.com # ícones de bandeja (AppIndicator)
    blur-my-shell@aunetx                   # blur na barra, visão geral e janelas
    caffeine@patapon.info                  # segura o bloqueio e a suspensão
    clipboard-indicator@tudmotu.com        # histórico da área de transferência
    CoverflowAltTab@palatis.blogspot.com   # Alt+Tab em coverflow
    dhruva@narkagni                        # dock
    monitor@astraext.github.io             # Astra Monitor: CPU, RAM, rede na barra
    rounded-window-corners@fxgn            # cantos e sombra também na janela maximizada (opções: gmerry.sh)
    vicinae@dagimg-dot                     # Vicinae: área de transferência, lista de janelas e janela flutuante (o Mutter não tem layer-shell)
)

for cmd in gnome-extensions gsettings curl python3; do
    command -v "$cmd" >/dev/null || { echo "ERRO: comando '$cmd' não encontrado." >&2; exit 1; }
done
shell_ver="$(gnome-shell --version | grep -oE '[0-9]+' | head -1)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

installed=0
for uuid in "${extensions[@]}"; do
    if [[ -d $HOME/.local/share/gnome-shell/extensions/$uuid || -d /usr/share/gnome-shell/extensions/$uuid ]]; then
        echo "  já instalada: $uuid"
        continue
    fi
    # shortcut: o extensions.gnome.org entrega a versão compatível com o GNOME
    # Shell em uso, sem checksum fixo (mesma escolha do gsconnect.sh).
    if curl -fsSL -o "$tmp/$uuid.zip" \
        "https://extensions.gnome.org/download-extension/$uuid.shell-extension.zip?shell_version=$shell_ver"; then
        gnome-extensions install --force "$tmp/$uuid.zip"
        echo "  instalada:    $uuid"
        installed=$((installed + 1))
    else
        echo "  AVISO: sem versão de $uuid para o GNOME $shell_ver; pulada." >&2
    fi
done

# Um único gsettings para todas: `gnome-extensions enable` falha enquanto o
# Shell não carregou a extensão (recém-instalada no Wayland). Só entram as
# que estão de fato instaladas.
python3 - "${extensions[@]}" <<'PY'
import ast, os, subprocess, sys

args = ["org.gnome.shell", "enabled-extensions"]
dirs = [os.path.expanduser("~/.local/share/gnome-shell/extensions"), "/usr/share/gnome-shell/extensions"]
raw = subprocess.check_output(["gsettings", "get", *args], text=True).strip()
enabled = ast.literal_eval(raw.removeprefix("@as "))
new = [u for u in sys.argv[1:] if u not in enabled and any(os.path.isdir(f"{d}/{u}") for d in dirs)]
if new:
    subprocess.run(["gsettings", "set", *args, str(enabled + new)], check=True)
    print("  habilitadas:  " + ", ".join(new))
PY
((installed == 0)) || echo "  $installed nova(s); o GNOME só as carrega no próximo login."
