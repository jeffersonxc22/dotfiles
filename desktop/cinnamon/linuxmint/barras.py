#!/usr/bin/python3
"""Uma barra só, fina, em cima: menu e janelas abertas à esquerda, áreas de trabalho no centro,
bandeja e relógio à direita. A de baixo sai. Os outros monitores ganham a de cima com as áreas e o relógio. Os itens mantêm o número,
e com ele a configuração. Pode rodar de novo: só muda o que falta. Quem chama, e guarda a volta, é o
catppuccin.sh."""
import json, os, subprocess, sys, time
from pathlib import Path

import gi

gi.require_version("Gdk", "3.0")
from gi.repository import Gdk, Gio

ALTURA = 32
RELOGIO = "calendar@cinnamon.org"
AREAS = "workspace-switcher@cinnamon.org"
JANELAS = ("grouped-window-list@", "window-list@", "panel-launchers@")
s = Gio.Settings(schema_id="org.cinnamon")


def cria(numero, monitor):
    """Acrescenta uma barra fina no topo do monitor."""
    for chave, valor in (("panels-height", ALTURA), ("panels-autohide", "false")):
        s.set_strv(chave, [x for x in s.get_strv(chave) if not x.startswith(f"{numero}:")] + [f"{numero}:{valor}"])
    for chave, zonas in (("panel-zone-icon-sizes", (0, 0, 20)), ("panel-zone-symbolic-icon-sizes", (20, 20, 16)), ("panel-zone-text-sizes", (0.0, 0.0, 0.0))):
        lista = [z for z in json.loads(s.get_string(chave)) if z.get("panelId") != numero]
        lista.append({"panelId": numero, **dict(zip(("left", "center", "right"), zonas))})
        s.set_string(chave, json.dumps(lista))
    s.set_strv("panels-enabled", s.get_strv("panels-enabled") + [f"{numero}:{monitor}:top"])
    espera()


CONFIG = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config") / "cinnamon/spices"
FIXADOS = Path(os.environ.get("XDG_STATE_HOME") or Path.home() / ".local/state") / "dotfiles/fixados-antes.json"


def fixados(volta=False):
    """A lista de janelas mostra só o que está aberto: quem abre programa é o Vicinae e o menu."""
    uuid = "grouped-window-list@cinnamon.org"
    antes = json.loads(FIXADOS.read_text()) if FIXADOS.is_file() else {}
    mudou = False
    for arq in (CONFIG / uuid).glob("*.json"):
        conf = json.loads(arq.read_text())
        atual = conf["pinned-apps"]["value"]
        novo = antes.get(arq.stem, atual) if volta else []
        if atual == novo:
            continue
        if not volta:
            antes[arq.stem] = atual
        conf["pinned-apps"]["value"] = novo
        arq.write_text(json.dumps(conf, indent=4, ensure_ascii=False))
        mudou = True
    if mudou:  # o Cinnamon não relê o arquivo sozinho
        subprocess.run(["gdbus", "call", "--session", "--dest", "org.Cinnamon", "--object-path", "/org/Cinnamon", "--method",
                        "org.Cinnamon.ReloadXlet", uuid, "APPLET"], stdout=subprocess.DEVNULL, check=False)
    if not volta and antes:
        FIXADOS.parent.mkdir(parents=True, exist_ok=True)
        FIXADOS.write_text(json.dumps(antes))


def espera():
    """O Cinnamon também grava estas chaves ao montar uma barra; sem a pausa, desfaz o passo seguinte."""
    Gio.Settings.sync()
    time.sleep(1.5)


def barras():
    return [(int(n), int(m), lado) for n, m, lado in (b.split(":") for b in s.get_strv("panels-enabled"))]


def junta():
    """Leva tudo da barra de baixo para a de cima do mesmo monitor e remove a de baixo."""
    baixo, monitor, _ = next(b for b in barras() if b[2] == "bottom")
    cima = next((n for n, m, lado in barras() if m == monitor and lado == "top"), None)
    if cima is None:
        cima = max(n for n, _, _ in barras()) + 1
        cria(cima, monitor)
    zonas, outros = {"left": [], "center": [], "right": []}, []
    for item in s.get_strv("enabled-applets"):
        painel, zona, _, nome, numero = item.split(":")
        if painel not in (f"panel{baixo}", f"panel{cima}"):
            outros.append(item)
        elif nome.startswith(JANELAS):
            zonas["left"].append(f"{nome}:{numero}")
        elif nome == RELOGIO:
            zonas["right"].append(f"{nome}:{numero}")
        elif not (nome.startswith("separator@") and zona == "left"):  # separava o menu dos aplicativos
            zonas[zona].append(f"{nome}:{numero}")
    # O menu primeiro, as janelas depois; mostrar a área de trabalho, no fim.
    zonas["left"].sort(key=lambda x: (not x.startswith("menu@"), x.startswith(JANELAS)))
    zonas["right"].sort(key=lambda x: x.startswith("cornerbar@"))
    s.set_strv("enabled-applets", [f"panel{cima}:{z}:{i}:{x}" for z, lista in zonas.items() for i, x in enumerate(lista)] + outros)
    espera()
    s.set_strv("panels-enabled", [b for b in s.get_strv("panels-enabled") if not b.startswith(f"{baixo}:")])
    espera()


def areas():
    """Em cada barra de cima: os números das áreas no centro e o relógio no fim da direita."""
    antes, saida, proximo = s.get_strv("enabled-applets"), [], s.get_int("next-applet-id")
    for numero, _, lado in barras():
        zonas = {"left": [], "center": [], "right": []}
        for item in antes:
            painel, zona, _, nome, ident = item.split(":")
            if painel == f"panel{numero}":
                zonas["right" if nome == RELOGIO else zona].append(f"{nome}:{ident}")
        if lado == "top" and not any(x.startswith(AREAS) for x in zonas["center"]):
            # Números no lugar das miniaturas, que são o padrão do applet.
            conf = json.loads(Path(f"/usr/share/cinnamon/applets/{AREAS}/settings-schema.json").read_text())
            for valor in conf.values():
                if isinstance(valor, dict) and "default" in valor:
                    valor["value"] = valor["default"]
            conf["display-type"]["value"] = "buttons"
            (CONFIG / AREAS).mkdir(parents=True, exist_ok=True)
            (CONFIG / AREAS / f"{proximo}.json").write_text(json.dumps(conf, indent=4, ensure_ascii=False))
            zonas["center"].insert(0, f"{AREAS}:{proximo}")
            proximo += 1
        # Relógio por último; a tira de mostrar a área de trabalho fica na beirada, depois dele.
        zonas["right"].sort(key=lambda x: (x.startswith(RELOGIO), x.startswith("cornerbar@")) if not x.startswith("cornerbar@") else (True, True))
        saida += [f"panel{numero}:{z}:{i}:{x}" for z, lista in zonas.items() for i, x in enumerate(lista)]
    if saida != antes:
        s.set_int("next-applet-id", proximo)
        s.set_strv("enabled-applets", saida)
        espera()


def relogio(monitor):
    """Barra de cima só com o relógio, configurado como o do monitor principal."""
    numero = max(n for n, _, _ in barras()) + 1
    item = s.get_int("next-applet-id")
    pasta = CONFIG / RELOGIO
    atual = next((x.split(":")[4] for x in s.get_strv("enabled-applets") if f":{RELOGIO}:" in x), None)
    if atual and (pasta / f"{atual}.json").is_file():
        conf = json.loads((pasta / f"{atual}.json").read_text())
        if "keyOpen" in conf:
            conf["keyOpen"]["value"] = ""  # o atalho abre só o do principal
        (pasta / f"{item}.json").write_text(json.dumps(conf, indent=4, ensure_ascii=False))
    cria(numero, monitor)
    s.set_int("next-applet-id", item + 1)
    s.set_strv("enabled-applets", s.get_strv("enabled-applets") + [f"panel{numero}:center:0:{RELOGIO}:{item}"])
    espera()


if sys.argv[1:] == ["voltar"]:
    fixados(volta=True)
    sys.exit()
if any(lado == "bottom" for _, _, lado in barras()):
    junta()
for monitor in range(Gdk.Display.get_default().get_n_monitors()):
    if all(m != monitor for _, m, _ in barras()):
        relogio(monitor)
areas()
fixados()
