#!/usr/bin/env bash
# Preferências do Cinnamon, independentes da distro: 10 áreas de trabalho fixas,
# os mesmos atalhos dos outros desktops (tabela "Atalhos" do README da raiz),
# fontes, ícones, cursor, papel de parede e kitty como terminal padrão.
#
# Tudo vai para o dconf do usuário via gsettings, nos schemas org.cinnamon.*
# (o Cinnamon não lê os atalhos de org.gnome.*). Duas opções moram no JSON dos
# applets e extensões (~/.config/cinnamon/spices), como a tecla do menu e o painel.
# Para voltar uma chave ao padrão: gsettings reset <schema> <chave>.
#
# Uso: ./desktop/cinnamon/apply.sh --apply   (dentro da sessão Cinnamon; idempotente)
set -euo pipefail
repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
# shellcheck source=../../common/env.sh
source "$repo/common/env.sh"
# No Linux Mint o painel e os ícones são os da distro; daqui vêm os atalhos, as
# áreas de trabalho, o tema "cinnamon" (menu solto da barra), a cor de destaque azul, o papel
# de parede, os cantos de 8 px iguais em todas as janelas, o cursor Future e o efeito de abrir e fechar.
if [[ $ID == linuxmint ]]; then stock=1; else stock=; fi
# Catppuccin do Mint já aplicado (linuxmint/catppuccin.sh)?
mocha=; [[ -z $stock || $(gsettings get org.cinnamon.desktop.interface gtk-theme 2>/dev/null) != *Mint-Y-Dark-Mocha* ]] || mocha=1
if [[ ${1:-} != --apply || $# != 1 ]]; then
    echo 'Uso: ./desktop/cinnamon/apply.sh --apply (sessão Cinnamon ativa; altera atalhos, áreas de trabalho e aparência)'
    exit 1
fi
for cmd in gsettings gdbus python3; do
    command -v "$cmd" >/dev/null || { echo "ERRO: comando '$cmd' não encontrado." >&2; exit 1; }
done

keys=org.cinnamon.desktop.keybindings
wm=$keys.wm
media=$keys.media-keys
iface=org.cinnamon.desktop.interface
gs() { gsettings set "$@"; }

echo "== Áreas de trabalho: 10 fixas"
gs org.cinnamon.muffin dynamic-workspaces false
areas=10; [[ -z $stock ]] || areas=9
gs org.cinnamon.desktop.wm.preferences num-workspaces $areas
gs org.cinnamon number-workspaces $areas # o que o Cinnamon recria no login

echo "== Atalhos: Meta+1…0 (ir) e Meta+Shift+1…0 (mover a janela)"
for n in 1 2 3 4 5 6 7 8 9 10; do
    key=$((n % 10)) # a área 10 fica no 0
    gs "$wm" "switch-to-workspace-$n" "['<Super>$key']"
    gs "$wm" "move-to-workspace-$n" "['<Shift><Super>$key']"
done

echo "== Atalhos: janelas e sistema"
gs "$wm" close "['<Super>q', '<Alt>F4']"
gs "$wm" toggle-maximized "['<Super>f', '<Alt>F10']"
gs "$wm" show-desktop "['<Super>d']"
# Meta+Espaço abre o Vicinae (abaixo); o padrão troca o layout de teclado.
gs "$wm" switch-input-source "['XF86Keyboard']"
gs "$wm" switch-input-source-backward "['<Shift>XF86Keyboard']"
gs "$keys" show-desklets '[]'          # padrão: Meta+S, que passa a capturar a tela
gs "$keys" looking-glass-keybinding '[]' # padrão: Meta+L, que passa a bloquear (o Melange segue em Alt+F2 → lg)
gs "$media" area-screenshot "['<Super>s', '<Shift>Print']"
gs "$media" screenshot "['Print']"
gs "$media" terminal "['<Super>Return', '<Primary><Alt>t']"
gs "$media" home "['<Super>e', 'XF86Explorer']"       # arquivos
gs "$media" www "['<Super>b', 'XF86WWW']"             # navegador padrão
gs "$media" logout "['<Super>x', '<Control><Alt>Delete']"
gs "$media" screensaver "['<Super>l', '<Control><Alt>l', 'XF86ScreenSaver']"

echo "== Vicinae: launcher no lugar do menu"
# O Muffin não tem layer-shell: com ele ligado o servidor do Vicinae cai com erro
# de protocolo ao abrir a janela. O arquivo só é gravado enquanto não trata disso,
# para manter o que a tela de configurações do Vicinae escrever depois.
if [[ -n $stock ]]; then
    "$repo/desktop/cinnamon/linuxmint/vicinae.sh"
elif command -v vicinae >/dev/null; then
    grep -qs layer_shell "$HOME/.config/vicinae/settings.json" \
        || install -Dm644 "$repo/desktop/cinnamon/vicinae.json" "$HOME/.config/vicinae/settings.json"
    systemctl --user enable --now vicinae
fi

echo "== Atalhos personalizados, extensão e painel: Vicinae, Claude, configurações, Herdr, cantos arredondados e relógio"
# Só entram os programas instalados. Atalhos personalizados que não são dos
# dotfiles (id sem o prefixo dotfiles-) são mantidos.
REPO="$repo" STOCK="$stock" python3 - <<'PY'
import ast, glob, json, os, shutil, subprocess, time

SCHEMA = "org.cinnamon.desktop.keybindings"
BASE = "/org/cinnamon/desktop/keybindings/custom-keybindings/"
wanted = [  # (id, nome, comando, teclas)
    ("vicinae", "Vicinae", "vicinae toggle", ["<Super>space"] if os.environ["STOCK"] else ["Super_L", "<Super>space"]),  # Meta sozinho, como era o menu; no Mint ele continua do menu
    ("claude", "Claude", "claude-desktop", ["<Super>c"]),
    ("settings", "Configurações", "cinnamon-settings", ["<Shift><Super>s"]),
    ("herdr", "Herdr", "herdr-app", ["<Super>i"]),
]

def gset(*args):
    subprocess.run(["gsettings", "set", *args], check=True)

raw = subprocess.check_output(["gsettings", "get", SCHEMA, "custom-list"], text=True).strip()
ids = [i for i in ast.literal_eval(raw.removeprefix("@as ")) if not i.startswith("dotfiles-")]
for ident, name, command, binding in wanted:
    if not shutil.which(command.split()[0]):
        print(f"  pulado (não instalado): {name}")
        continue
    sub = f"{SCHEMA}.custom-keybinding:{BASE}dotfiles-{ident}/"
    gset(sub, "name", name)
    gset(sub, "command", command)
    gset(sub, "binding", str(binding))
    ids.append(f"dotfiles-{ident}")
    print(f"  {' '.join(binding):<18} {command}")
gset(SCHEMA, "custom-list", str(ids))

stock = bool(os.environ["STOCK"])  # painel padrão: só as teclas dos applets mudam

# Extensão e painel do vídeo de referência (README desta pasta); só com os
# extras instalados pelo spices.sh. Applets que já estão no painel mantêm o id.
share = os.path.expanduser("~/.local/share/cinnamon")
spices = os.path.expanduser("~/.config/cinnamon/spices")

def glist(key):
    raw = subprocess.check_output(["gsettings", "get", "org.cinnamon", key], text=True).strip()
    return ast.literal_eval(raw.removeprefix("@as "))

if os.path.isdir(f"{share}/extensions/RoundedCorners@klangman"):
    exts = glist("enabled-extensions")
    if "RoundedCorners@klangman" not in exts:
        gset("org.cinnamon", "enabled-extensions", str(exts + ["RoundedCorners@klangman"]))

# Cor de destaque na tela de bloqueio, que o tema "cinnamon" não segue (só Linux Mint).
if stock:
    uuid = "destaque@kode-d-xeno"
    link = f"{share}/extensions/{uuid}"
    os.makedirs(f"{share}/extensions", exist_ok=True)
    if not os.path.islink(link):
        os.symlink(os.path.join(os.environ["REPO"], "desktop/cinnamon/linuxmint", uuid), link)
    exts = glist("enabled-extensions")
    if uuid not in exts:
        gset("org.cinnamon", "enabled-extensions", str(exts + [uuid]))

menu = [] if shutil.which("vicinae") else ["menu@cinnamon.org"]
if not stock:
    # Applet das áreas em grade: symlink para o repo. O painel sobe para 56 px para
    # caber duas fileiras de botões grandes; outros painéis mantêm a altura.
    os.makedirs(f"{share}/applets", exist_ok=True)
    for applet in ("workspace-grid@dotfiles", "usage@dotfiles"):
        link = f"{share}/applets/{applet}"
        if not os.path.islink(link):
            os.symlink(os.path.join(os.environ["REPO"], "desktop/cinnamon/applets", applet), link)
    first = (glist("enabled-applets") or ["panel1"])[0].split(":")[0].removeprefix("panel")
    heights = [f"{first}:56" if h.split(":")[0] == first else h for h in glist("panels-height")]
    if heights != glist("panels-height"):
        gset("org.cinnamon", "panels-height", str(heights))

    # Com o Vicinae o menu sai do painel; sem ele fica o menu padrão do Cinnamon,
    # que é o que mostra a foto de perfil (o Cinnamenu não tem).
    cur = [e.split(":") for e in glist("enabled-applets")]
    panel = cur[0][0] if cur else "panel1"
    ids = {uuid: int(i) for _, _, _, uuid, i in cur}
    nxt = max([int(subprocess.check_output(["gsettings", "get", "org.cinnamon", "next-applet-id"]))] + [i + 1 for i in ids.values()])
    left = menu + ["usage@dotfiles"]  # uso de CPU, memória, GPU e disco, cada um num anel que se enche com a porcentagem, com o número e o nome no meio
    grid = "workspace-grid@dotfiles"  # áreas de trabalho em grade 2×5 (applet deste repo), à direita, antes da bandeja
    center = ["grouped-window-list@cinnamon.org"]                 # janelas abertas no centro
    # Saem o Cinnamenu, o separador ao lado do menu e o "mostrar área de trabalho" do canto (é o Meta+D).
    inhibit = "inhibit@cinnamon.org"  # o "Caffeine" do próprio Cinnamon: um clique impede suspensão e protetor de tela
    gone = {"Cinnamenu@json", "separator@cinnamon.org", "cornerbar@cinnamon.org", "workspace-switcher@cinnamon.org", "menu@cinnamon.org", grid, inhibit, *left, *center}
    right = [grid, inhibit] + [u for _, zone, pos, u, _ in sorted(cur, key=lambda e: (e[1] != "right", int(e[2]))) if u not in gone]
    wanted = []
    for zone, uuids in (("left", left), ("center", center), ("right", right)):
        for pos, uuid in enumerate(uuids):
            if uuid not in ids:
                ids[uuid], nxt = nxt, nxt + 1
            wanted.append(f"{panel}:{zone}:{pos}:{uuid}:{ids[uuid]}")
    if wanted != [":".join(e) for e in cur]:
        gset("org.cinnamon", "next-applet-id", str(nxt))
        gset("org.cinnamon", "enabled-applets", str(wanted))
        print("  painel: uso à esquerda, janelas no centro, áreas à direita")

# O Cinnamon cria o JSON de um applet ou extensão novo ao carregá-lo: espera até 10 s.
new = [u for u in ("extensions/RoundedCorners@klangman",) if os.path.isdir(f"{share}/{u}")] + [f"applets/{u}" for u in menu]
for _ in range(20):
    if all(glob.glob(f"{spices}/{u.split('/')[1]}/*.json") for u in new):
        break
    time.sleep(0.5)

# Opções de applet e de extensão ficam em JSON por instância. Sem o applet no
# painel não há arquivo e nada é feito. O Cinnamon não relê o arquivo sozinho:
# quem teve opção alterada é recarregado no fim.
changed = set()
# No Linux Mint os cantos seguem o tema: 8 px e contorno de 1 px.
mint_corners = [
    ("RoundedCorners@klangman", "auto-include", True),
    ("RoundedCorners@klangman", "corner-radius", 8),
    ("RoundedCorners@klangman", "border-mode", "match"),
    ("RoundedCorners@klangman", "border-width", 1),
    ("RoundedCorners@klangman", "disable-maximized", True),
]
menu_key = "Super_L::" if stock else "Super_L::<Super>space"  # no Mint, Meta+Espaço é do Vicinae; Meta sozinho abre o menu; Meta+Espaço entra no lugar do Super direito
for applet, key, value in [option for option in [
    ("menu@cinnamon.org", "overlay-key", menu_key),
    ("menu@cinnamon.org", "show-avatar", True),       # foto de perfil (~/.face) no topo da barra lateral
    ("menu@cinnamon.org", "show-sidebar", True),
    ("menu@cinnamon.org", "sidebar-max-width", 280),  # o padrão (180) corta os nomes na Inter 11
    ("menu@cinnamon.org", "menu-custom", True),       # só o logo do Cinnamon, sem o texto "Menu"
    ("menu@cinnamon.org", "menu-label", ""),
    # O padrão usa Meta+1…9 para abrir o N-ésimo app da lista de janelas.
    ("grouped-window-list@cinnamon.org", "super-num-hotkeys", False),
    ("grouped-window-list@cinnamon.org", "show-all-workspaces", True),  # a barra mostra os apps de todas as áreas
    ("calendar@cinnamon.org", "use-custom-format", True),
    ("calendar@cinnamon.org", "custom-format", "%A, %H:%M"),  # dia da semana e hora
    ("RoundedCorners@klangman", "auto-include", True),        # todas as janelas
    ("RoundedCorners@klangman", "corner-radius", 18),
    ("RoundedCorners@klangman", "border-mode", "custom-colors"),
    ("RoundedCorners@klangman", "border-color", "rgb(116,199,236)"),  # Sapphire, acento do tema na janela em foco
    ("RoundedCorners@klangman", "border-width", 2),
    # Com os gaps do GMerry a maximizada não encosta nas bordas: mantém cantos e borda.
    ("RoundedCorners@klangman", "disable-maximized", False),
] if not stock or option[1] in ("overlay-key", "show-avatar", "show-sidebar", "sidebar-max-width", "super-num-hotkeys")] + (mint_corners if stock else []):
    for path in glob.glob(f"{spices}/{applet}/*.json"):
        with open(path) as f:
            conf = json.load(f)
        if key in conf and conf[key].get("value") != value:
            conf[key]["value"] = value
            tmp = path + ".new"
            with open(tmp, "w") as f:
                json.dump(conf, f, indent=4, ensure_ascii=False)
            os.replace(tmp, path)
            changed.add(applet)
            print(f"  {applet}: {key} = {value!r}")
for uuid in sorted(changed):
    kind = "EXTENSION" if os.path.isdir(f"{share}/extensions/{uuid}") else "APPLET"
    subprocess.run(["gdbus", "call", "--session", "--dest", "org.Cinnamon", "--object-path", "/org/Cinnamon",
                    "--method", "org.Cinnamon.ReloadXlet", uuid, kind], stdout=subprocess.DEVNULL, check=False)
PY

echo "== Janelas e Nemo"
if [[ -z $stock ]]; then
# Rolar sobre a barra de título muda a opacidade da janela.
gs org.cinnamon.desktop.wm.preferences action-scroll-titlebar opacity
fi
# O foco segue o mouse; a janela só sobe ao clicar.
gs org.cinnamon.desktop.wm.preferences focus-mode sloppy
if [[ -n $stock ]]; then
    # Cursor Future, um pouco menor que o padrão (24), e efeito de abrir e fechar no lugar do "voar".
    "$repo/desktop/cinnamon/linuxmint/cursor.sh"
    gs "$iface" cursor-size 20
    gs org.gnome.desktop.interface cursor-size 20
    gs org.cinnamon desktop-effects-map traditional
    gs org.cinnamon desktop-effects-close traditional
    gs org.cinnamon window-effect-speed 0 # 0 é a mais lenta
    # Visual do Mint, a base para onde o `catppuccin.sh voltar` leva. Com o Catppuccin já aplicado,
    # fica como está: senão o visual guardado para a volta se perderia.
    if [[ -z $mocha ]]; then
        gs org.cinnamon.theme name cinnamon
        gs "$iface" gtk-theme Mint-Y-Dark-Blue
        gs "$iface" icon-theme Mint-Y-Blue
    fi
    # Símbolo nas pastas de código, no estilo de Documentos e Downloads.
    /usr/bin/python3 "$repo/desktop/cinnamon/linuxmint/icones-pasta.py"
    [[ ! -d $HOME/Projetos ]] || gio set "$HOME/Projetos" metadata::custom-icon-name folder-development
    gio set "$repo" metadata::custom-icon-name folder-script
    # O tema do Mint arredonda GTK3 e libadwaita de formas diferentes: o CSS deixa as duas
    # retas e o Rounded Corners aplica os 8 px. Vale para programas abertos depois.
    for v in 3 4; do
        css="$repo/desktop/cinnamon/linuxmint/gtk-$v.0.css" dst="$HOME/.config/gtk-$v.0/gtk.css"
        cmp -s "$css" "$dst" && continue
        [[ ! -e $dst ]] || cp "$dst" "$dst.antes-dotfiles-$(date +%s)"
        install -Dm644 "$css" "$dst"
    done
fi
# Super+arrastar em qualquer ponto da janela move (esquerdo) ou redimensiona (direito), como no GNOME.
gs org.cinnamon.desktop.wm.preferences mouse-button-modifier '<Super>'
if [[ -z $stock ]] && command -v nemo >/dev/null; then
    nemo=org.nemo.preferences
    gs "$nemo" date-format informal # "Ontem", dia da semana
    for b in open-in-terminal show-thumbnails toggle-extra-pane; do gs "$nemo" "show-$b-toolbar" true; done
fi

echo "== Fontes, ícones, cursor e tema"
# $(...) em vez de `fc-list | grep -q`: com pipefail o grep -q fecha o pipe cedo.
if [[ -z $stock && -n $(fc-list 'Inter' family) ]]; then
    gs "$iface" font-name 'Inter 11'
    # Barra de título e ícones da área de trabalho têm chave própria; sem isso ficam em Adwaita Sans.
    gs org.cinnamon.desktop.wm.preferences titlebar-font 'Inter Bold 11'
    command -v nemo >/dev/null && gs org.nemo.desktop font 'Inter 11'
fi
# No Linux Mint, a Inter também nas chaves do GNOME, no título em peso médio e no bloqueio.
if [[ -n $stock && -n $(fc-list 'Inter' family) ]]; then
    for s in org.cinnamon.desktop org.gnome.desktop; do
        gs "$s.interface" font-name 'Inter 11'
        gs "$s.wm.preferences" titlebar-font 'Inter Medium 11'
    done
    gs org.gnome.desktop.interface document-font-name 'Inter 11'
    command -v nemo >/dev/null && gs org.nemo.desktop font 'Inter 11'
    for f in 'time 64' 'date 24' 'message 14'; do
        gs org.cinnamon.desktop.screensaver "font-${f% *}" "Inter ${f#* }"
    done
fi
# O Cinnamon lê a fonte monoespaçada do schema do GNOME.
[[ -z $stock && -n $(fc-list 'JetBrainsMono Nerd Font' family) ]] \
    && gs org.gnome.desktop.interface monospace-font-name 'JetBrainsMono Nerd Font 11'
# Mesmos ícones e cursor do GNOME (desktop/gnome/icons.sh e common/cursor.sh); sem eles, fica o padrão.
[[ -z $stock && -f $HOME/.local/share/icons/Hatter-Tela/index.theme ]] && gs "$iface" icon-theme Hatter-Tela
for cursor in Future-cursors catppuccin-mocha-sapphire-cursors; do
    if [[ -z $stock && -f $HOME/.local/share/icons/$cursor/index.theme ]]; then
        gs "$iface" cursor-theme "$cursor"
        break
    fi
done

# Tema Colloid-Dark-Catppuccin (desktop/gnome/gtk-theme.sh) nos apps GTK, no painel/menus e nas bordas de janela.
tema=$HOME/.local/share/themes/Colloid-Dark-Catppuccin
if [[ -z $stock && -f $tema/gtk-3.0/gtk.css ]]; then
    gs "$iface" gtk-theme Colloid-Dark-Catppuccin
    # Preferência claro/escuro que o portal do Cinnamon (xapp) informa a apps libadwaita,
    # Electron, navegadores e Flatpak; o padrão é "sem preferência", que eles leem como claro.
    gs org.x.apps.portal color-scheme prefer-dark
    [[ -d $tema/cinnamon ]] && gs org.cinnamon.theme name Colloid-Dark-Catppuccin
    [[ -d $tema/metacity-1 ]] && gs org.cinnamon.desktop.wm.preferences theme Colloid-Dark-Catppuccin
fi

echo "== Papel de parede (o bloqueio de tela usa o mesmo)"
wall="$HOME/.local/share/backgrounds/dotfiles.jpg"
install -Dm644 "$repo/common/wallpaper.jpg" "$wall"
# O Cinnamon 6.8 migra esta chave para picture-uri-list e a esvazia; é o esperado.
gs org.cinnamon.desktop.background picture-uri "file://$wall"
gs org.cinnamon.desktop.background picture-options zoom
sleep 1
if [[ -n $stock ]]; then
    echo "== Catppuccin Mocha com Sapphire (cores, pastas, terminal, papel de parede e barras)"
    "$repo/desktop/cinnamon/linuxmint/catppuccin.sh" aplicar
fi

echo "== Terminal"
if command -v kitty >/dev/null; then
    gs org.cinnamon.desktop.default-applications.terminal exec kitty
else
    echo "  kitty não instalado; terminal padrão não alterado."
fi

echo "Pronto. Os atalhos valem na hora; fontes e ícones em apps já abertos, depois de reabrir."
