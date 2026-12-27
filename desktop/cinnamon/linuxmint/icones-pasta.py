#!/usr/bin/python3
"""Gera folder-development e folder-script para cada cor do Mint-Y.

Usa a pasta do tema instalado e a cor do símbolo de folder-documents.
Uso: icones-pasta.py [destino]   (padrão: ~/.local/share/icons)
Precisa de python3-pil. Não altera /usr/share.
"""
import sys
from collections import Counter
from pathlib import Path

from PIL import Image, ImageDraw

ORIGEM = Path("/usr/share/icons")
DESTINO = Path(sys.argv[1]) if len(sys.argv) > 1 else Path.home() / ".local/share/icons"
N = 2048  # máscara desenhada grande e reduzida; coordenadas em base 256
K = N / 256


def linha(d, pontos, larg, cor=255):
    p = [(x * K, y * K) for x, y in pontos]
    d.line(p, fill=cor, width=round(larg * K), joint="curve")
    r = larg * K / 2
    for x, y in (p[0], p[-1]):
        d.ellipse((x - r, y - r, x + r, y + r), fill=cor)


def desenvolvimento():
    """</>"""
    m = Image.new("L", (N, N))
    d = ImageDraw.Draw(m)
    linha(d, [(94, 122), (62, 153), (94, 184)], 14)
    linha(d, [(162, 122), (194, 153), (162, 184)], 14)
    linha(d, [(141, 112), (115, 194)], 14)
    return m


def terminal():
    """Janela cheia com >_ vazado"""
    m = Image.new("L", (N, N))
    d = ImageDraw.Draw(m)
    d.rounded_rectangle([v * K for v in (72, 108, 184, 198)], 9 * K, fill=255)
    linha(d, [(92, 130), (114, 152), (92, 174)], 13, 0)
    linha(d, [(128, 176), (160, 176)], 13, 0)
    return m


ICONES = {"folder-development": desenvolvimento(), "folder-script": terminal()}


def pixels(im):
    b = im.tobytes()
    return [tuple(b[i:i + 4]) for i in range(0, len(b), 4)]


def cor_simbolo(tema):
    a = Image.open(tema / "places/128@2x/folder.png").convert("RGBA")
    b = Image.open(tema / "places/128@2x/folder-documents.png").convert("RGBA")
    dif = Counter(q for p, q in zip(pixels(a), pixels(b)) if p != q)
    return dif.most_common(1)[0][0]


total = 0
for tema in sorted(ORIGEM.glob("Mint-Y*")):
    cor = cor_simbolo(tema)
    for arq in sorted(tema.glob("places/*/folder.png")):
        pasta = arq.parent
        base = Image.open(arq).convert("RGBA")
        saida = DESTINO / tema.name / "places" / pasta.name
        saida.mkdir(parents=True, exist_ok=True)
        for nome, mascara in ICONES.items():
            img = base.copy()
            img.paste(cor, (0, 0), mascara.resize(base.size, Image.LANCZOS))
            img.save(saida / f"{nome}.png", optimize=True)
            total += 1
print(f"{total} ícones em {DESTINO}")
