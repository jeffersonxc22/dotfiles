#!/usr/bin/python3
"""Divide a barra única do Cinnamon em duas: fina em cima (menu, relógio no centro, bandeja) e a
de baixo só com os aplicativos, no centro. Os outros monitores ganham a barra de cima com o relógio.
Os itens mantêm o número, e com ele a configuração. Pode rodar de novo: só cria o que falta.
Quem chama, e guarda a volta, é o catppuccin.sh."""
import json, os, time
from pathlib import Path

import gi

gi.require_version("Gdk", "3.0")
from gi.repository import Gdk, Gio

ALTURA = 32
RELOGIO = "calendar@cinnamon.org"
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


def espera():
    """O Cinnamon também grava estas chaves ao montar uma barra; sem a pausa, desfaz o passo seguinte."""
    Gio.Settings.sync()
    time.sleep(1.5)


def barras():
    return [(int(n), int(m), lado) for n, m, lado in (b.split(":") for b in s.get_strv("panels-enabled"))]


def divide():
    um, monitor, _ = barras()[0]
    dois = um + 1
    itens = {(dois, "left"): [], (dois, "center"): [], (dois, "right"): [], (um, "center"): [], (um, "right"): []}
    for item in s.get_strv("enabled-applets"):
        painel, zona, _, nome, numero = item.split(":")
        if painel != f"panel{um}":
            continue
        if nome.startswith(("grouped-window-list@", "window-list@", "panel-launchers@")):
            destino = (um, "center")
        elif nome.startswith("cornerbar@"):
            destino = (um, "right")
        elif nome == RELOGIO:
            destino = (dois, "center")
        elif nome.startswith("separator@") and zona == "left":
            continue  # separava o menu dos aplicativos
        else:
            destino = (dois, zona)
        itens[destino].append(f"{nome}:{numero}")
    cria(dois, monitor)
    s.set_strv("enabled-applets", [f"panel{p}:{z}:{i}:{x}" for (p, z), lista in itens.items() for i, x in enumerate(lista)])
    espera()


def relogio(monitor):
    """Barra de cima só com o relógio, configurado como o do monitor principal."""
    numero = max(n for n, _, _ in barras()) + 1
    item = s.get_int("next-applet-id")
    pasta = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config") / "cinnamon/spices" / RELOGIO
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


if len(barras()) == 1:
    divide()
for monitor in range(Gdk.Display.get_default().get_n_monitors()):
    if all(m != monitor for _, m, _ in barras()):
        relogio(monitor)
