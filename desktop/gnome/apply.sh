#!/usr/bin/env bash
# Preferências do GNOME, independentes da distro: 10 áreas de trabalho fixas,
# os mesmos atalhos do Plasma e do COSMIC (tabela "Atalhos" do README da raiz),
# fontes, ícones, cursor, papel de parede e kitty como terminal padrão.
#
# Tudo vai para o dconf do usuário via gsettings. Os padrões que a distro grava
# no dconf de sistema (no CachyOS: /etc/dconf/db/local.d/00-cachyos.conf, tema
# escuro e adw-gtk3) não são editados: o que não é definido aqui continua vindo deles.
# Para voltar uma chave ao padrão: gsettings reset <schema> <chave>.
#
# Uso: ./desktop/gnome/apply.sh --apply   (dentro da sessão GNOME; idempotente)
set -euo pipefail
repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
if [[ ${1:-} != --apply || $# != 1 ]]; then
    echo 'Uso: ./desktop/gnome/apply.sh --apply (sessão GNOME ativa; altera atalhos, áreas de trabalho e aparência)'
    exit 1
fi
for cmd in gsettings dconf python3; do
    command -v "$cmd" >/dev/null || { echo "ERRO: comando '$cmd' não encontrado." >&2; exit 1; }
done

wm=org.gnome.desktop.wm.keybindings
shell=org.gnome.shell.keybindings
media=org.gnome.settings-daemon.plugins.media-keys
iface=org.gnome.desktop.interface
gs() { gsettings set "$@"; }

echo "== Áreas de trabalho: 10 fixas"
gs org.gnome.mutter dynamic-workspaces false
gs org.gnome.desktop.wm.preferences num-workspaces 10

echo "== Atalhos: Meta+1…0 (ir) e Meta+Shift+1…0 (mover a janela)"
for n in 1 2 3 4 5 6 7 8 9 10; do
    key=$((n % 10)) # a área 10 fica no 0
    # O padrão do GNOME usa Meta+N para abrir o N-ésimo app da dock.
    ((n <= 9)) && gs "$shell" "switch-to-application-$n" '[]'
    gs "$wm" "switch-to-workspace-$n" "['<Super>$key']"
    gs "$wm" "move-to-workspace-$n" "['<Super><Shift>$key']"
done
# A dock Dhruva também quer Meta+1…9 (abrir o N-ésimo app fixado) e ganha do
# atalho de área de trabalho; sem a extensão, a chave fica sem efeito.
dconf write /org/gnome/shell/extensions/dhruva/quick-launch-enabled false

echo "== Atalhos: janelas e sistema"
gs "$wm" close "['<Super>q', '<Alt>F4']"
gs "$wm" toggle-maximized "['<Super>f']"               # ocupa a área toda; com o tiling ligado, a extensão o troca pelo Monocle
gs "$wm" show-desktop "['<Super>d']"                   # esconde as janelas da área atual
gs org.gnome.mutter auto-maximize false                # senão janela grande abre maximizada por cima da divisão
gs org.gnome.mutter edge-tiling false                  # senão o arrasto à borda deixa a janela meio maximizada
gs org.gnome.desktop.wm.preferences focus-mode sloppy  # o foco segue o mouse, como no Cinnamon
gs "$wm" toggle-above "[]"                             # padrão do GNOME; Meta+T é o atalho próprio do GMerry
# Meta+Espaço abre a visão geral (lançador); o padrão troca o layout de teclado.
gs "$wm" switch-input-source "['XF86Keyboard']"
gs "$wm" switch-input-source-backward "['<Shift>XF86Keyboard']"
gs "$shell" toggle-overview "['<Super>space']"
# Com o Vicinae, Meta+Espaço é dele (atalho personalizado abaixo); a visão geral segue no Meta sozinho.
if command -v vicinae >/dev/null; then
    gs "$shell" toggle-overview '[]'
    # A extensão põe um segundo ícone na barra, além do da bandeja do próprio Vicinae.
    dconf write /org/gnome/shell/extensions/vicinae/show-status-indicator false
    systemctl --user enable --now vicinae
fi
# Meta+S captura a tela; o padrão abre as configurações rápidas.
gs "$shell" toggle-quick-settings '[]'
gs "$shell" show-screenshot-ui "['<Super>s', 'Print']"
gs "$media" home "['<Super>e']"                        # arquivos
gs "$media" www "['<Super>b']"                         # navegador padrão
gs "$media" logout "['<Super>x']"
gs "$media" screensaver "['<Super>l']"                 # bloquear (já é o padrão)

echo "== Atalhos personalizados: terminal, Claude, configurações e Herdr"
# Só entram os programas instalados. Atalhos personalizados que não são dos
# dotfiles (caminho sem o prefixo dotfiles-) são mantidos.
python3 - <<'PY'
import ast, shutil, subprocess

SCHEMA = "org.gnome.settings-daemon.plugins.media-keys"
BASE = "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/"
wanted = [  # (id, nome, comando, tecla)
    ("terminal", "Terminal (kitty)", "kitty", "<Super>Return"),
    ("claude", "Claude", "claude-desktop", "<Super>c"),
    ("settings", "Configurações", "gnome-control-center", "<Super><Shift>s"),
    ("herdr", "Herdr", "herdr-app", "<Super>i"),
    ("vicinae", "Vicinae", "vicinae toggle", "<Super>space"),
]

def gset(*args):
    subprocess.run(["gsettings", "set", *args], check=True)

raw = subprocess.check_output(["gsettings", "get", SCHEMA, "custom-keybindings"], text=True).strip()
current = ast.literal_eval(raw.removeprefix("@as "))
paths = [p for p in current if not p.startswith(BASE + "dotfiles-")]
for ident, name, command, binding in wanted:
    if not shutil.which(command.split()[0]):
        print(f"  pulado (não instalado): {name}")
        continue
    path = f"{BASE}dotfiles-{ident}/"
    sub = f"{SCHEMA}.custom-keybinding:{path}"
    gset(sub, "name", name)
    gset(sub, "command", command)
    gset(sub, "binding", binding)
    paths.append(path)
    print(f"  {binding:<18} {command}")
gset(SCHEMA, "custom-keybindings", str(paths))
PY

echo "== Fontes, ícones, cursor e tema GTK"
# $(...) em vez de `fc-list | grep -q`: com pipefail, o grep -q fecha o pipe
# cedo e o fc-list morre com SIGPIPE, fazendo o teste falhar com a fonte instalada.
[[ -n $(fc-list 'Inter' family) ]] && { gs "$iface" font-name 'Inter 11'; gs "$iface" document-font-name 'Inter 11'; }
[[ -n $(fc-list 'JetBrainsMono Nerd Font' family) ]] && gs "$iface" monospace-font-name 'JetBrainsMono Nerd Font 11'
# Ícones: Hatter-Tela (icons.sh desta pasta: o Hatter com as pastas do Tela).
# Sem ele o GNOME fica com o padrão.
[[ -f $HOME/.local/share/icons/Hatter-Tela/index.theme ]] && gs "$iface" icon-theme Hatter-Tela
# Cursor: Future (cursor.sh desta pasta); sem ele, o Catppuccin dos outros desktops.
for cursor in Future-cursors catppuccin-mocha-sapphire-cursors; do
    if [[ -f $HOME/.local/share/icons/$cursor/index.theme ]]; then
        gs "$iface" cursor-theme "$cursor"
        break
    fi
done
# Tema: Adwaita puro. O reset devolve o GTK3 ao padrão da distro (adw-gtk3-dark no CachyOS).
gsettings reset "$iface" gtk-theme
# Blur my Shell: todas as janelas translúcidas com o blur do painel atrás (GTK, Qt, Flatpak e
# kitty de uma vez, sem tema). O pipeline padrão é o do painel; sem a extensão, as chaves ficam sem efeito.
bms=/org/gnome/shell/extensions/blur-my-shell/applications
dconf write $bms/pipeline-dark "'pipeline_default'"
dconf write $bms/opacity 230
dconf write $bms/enable-all true
dconf write $bms/blur true
# Raio do blur 30 → 40 para o texto se destacar do fundo; o pipeline é o mesmo do painel e da dock.
# Com a chave ainda vazia (extensão nunca aberta) não há o que trocar.
pipes=$(dconf read ${bms%/*}/pipelines | sed -E "s/('pipeline_default': \{[^}]*'unscaled_radius': <)30>/\140>/")
[[ -z $pipes ]] || dconf write ${bms%/*}/pipelines "$pipes"
gs "$iface" accent-color green # o mais próximo (por escolha do usuário) do verde do CachyOS (#00aa88, borda do GMerry) entre os accents do GNOME

echo "== Papel de parede (área de trabalho e bloqueio)"
wall="$HOME/.local/share/backgrounds/dotfiles.jpg"
install -Dm644 "$repo/common/wallpaper.jpg" "$wall"
gs org.gnome.desktop.background picture-uri "file://$wall"
gs org.gnome.desktop.background picture-uri-dark "file://$wall"
gs org.gnome.desktop.screensaver picture-uri "file://$wall"

echo "== kitty como terminal padrão (xdg-terminal-exec)"
terms="${XDG_CONFIG_HOME:-$HOME/.config}/xdg-terminals.list"
if command -v kitty >/dev/null; then
    if [[ $(head -n1 "$terms" 2>/dev/null) != kitty.desktop ]]; then
        { echo kitty.desktop; grep -vx kitty.desktop "$terms" 2>/dev/null || true; } >"$terms.new"
        mv "$terms.new" "$terms"
    fi
else
    echo "  kitty não instalado; terminal padrão não alterado."
fi

echo "Pronto. Os atalhos valem na hora; fontes e ícones em apps já abertos, depois de reabrir."
