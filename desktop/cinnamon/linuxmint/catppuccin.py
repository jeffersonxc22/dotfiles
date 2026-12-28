#!/usr/bin/python3
"""Gera o tema Mint-Y-Dark-Mocha: o Mint-Y-Dark-Blue (aplicativos) e o tema "cinnamon" (barra e
menus) instalados, com as cores do Catppuccin Mocha. Só troca cor: forma, espaço e canto ficam.
Gera também o papel de parede. Usa o Python do sistema (cairo e PIL). Quem aplica é o catppuccin.sh.

Uso: catppuccin.py <pasta do tema> <arquivo do papel de parede> <pasta dos ícones>"""
import colorsys, math, re, shutil, sys
from pathlib import Path

import cairo
from PIL import Image

APPS = Path("/usr/share/themes/Mint-Y-Dark-Blue")
SHELL = Path("/usr/share/cinnamon/theme")
CRUST, MANTLE, BASE, TEXT, ACCENT = "11111b", "181825", "1e1e2e", "cdd6f4", "74c7ec"


def rgb(h):
    h = h.lstrip("#")
    if len(h) == 3:
        h = "".join(c * 2 for c in h)
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def mix(a, b, t):
    t = max(0, min(1, t))
    return tuple(round(x + (y - x) * t) for x, y in zip(a, b))


# Cinza do Mint -> tom do Mocha, pela claridade: fundo de janela (46) vira base, cabeçalho (34)
# vira mantle, e assim por diante até o texto.
RAMPS = {
    "apps": [(0, "0b0b12"), (24, CRUST), (34, MANTLE), (46, BASE), (52, "242437"), (60, "313244"), (70, "45475a"),
             (84, "585b70"), (103, "6c7086"), (125, "7f849c"), (149, "9399b2"), (170, "a6adc8"), (200, "bac2de"), (219, TEXT), (255, TEXT)],
    "shell": [(0, "0b0b12"), (27, CRUST), (36, MANTLE), (51, BASE), (57, "313244"), (70, "3b3d50"), (74, "45475a"),
              (86, "585b70"), (103, "6c7086"), (125, "7f849c"), (149, "9399b2"), (179, "a6adc8"), (204, "bac2de"), (230, TEXT), (255, TEXT)],
}
# Matiz (graus, até) -> cor do Mocha.
HUES = [(18, "f38ba8"), (42, "fab387"), (70, "f9e2af"), (165, "a6e3a1"), (195, "94e2d5"), (255, ACCENT), (320, "cba6f7"), (361, "f38ba8")]


def neutral(c):
    return max(c) - min(c) <= 20 or max(c) < 12


def convert(c, kind):
    if neutral(c):
        y = sum(c) / 3
        ramp = RAMPS[kind]
        for (a, ca), (b, cb) in zip(ramp, ramp[1:]):
            if y <= b:
                return mix(rgb(ca), rgb(cb), (y - a) / (b - a))
    h, l, _ = colorsys.rgb_to_hls(*(x / 255 for x in c))
    target = rgb(next(t for limit, t in HUES if h * 360 < limit))
    if l > 0.55:
        return mix(target, rgb(TEXT), (l - 0.55) / 0.45 * 0.8)
    if l < 0.40:
        return mix(target, rgb(CRUST), (0.40 - l) / 0.40 * 0.7)
    return target


TOKEN = re.compile(r"#[0-9a-fA-F]{6}\b|#[0-9a-fA-F]{3}\b|rgba?\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*(,\s*[\d.]+\s*)?\)")


def recolor(text, kind):
    def one(m):
        if m.group(0)[0] == "#":
            return "#%02x%02x%02x" % convert(rgb(m.group(0)), kind)
        c = tuple(int(m.group(i)) for i in (1, 2, 3))
        if c == (0, 0, 0):  # sombra
            return m.group(0)
        new = "%d, %d, %d" % convert(c, kind)
        return f"rgba({new}{m.group(4)})" if m.group(4) else f"rgb({new})"
    return TOKEN.sub(one, text)


WHITE = re.compile(r"(?<![-\w])((?:-gtk-icon-|caret-)?color:\s*)(#fff(?:fff)?|white)\b", re.I)
FILL = re.compile(r"background(?:-color|-image)?:([^;]*)", re.I)


def vivid_fill(body):
    """O fundo do bloco é uma cor viva e opaca? Então o texto branco em cima precisa escurecer."""
    for m in FILL.finditer(body):
        for t in TOKEN.finditer(m.group(1)):
            alpha = float(t.group(4).strip(", ")) if t.group(4) else 1
            c = rgb(t.group(0)) if t.group(0)[0] == "#" else tuple(int(t.group(i)) for i in (1, 2, 3))
            if alpha > 0.6 and not neutral(c):
                return True
    return False


# Texto de item selecionado que vem em regra separada da do fundo.
ON_ACCENT = re.compile(r":selected|\bselection\b|suggested-action|destructive-action|needs-attention|selection-mode|dialog-button:default|enter-key")


DEFINE = re.compile(r"@define-color[^;{}]*;")


def css(text, kind):
    def paint(part):
        part = re.sub(r"(selected_fg_color\s+)#ffffff", r"\1@CRUST@", part, flags=re.I)
        # `white` por extenso não passa pelo TOKEN.
        part = re.sub(r"(?<=[:\s(,])white(?=\s*[;,)])", "@TEXT@", part, flags=re.I)
        return recolor(part, kind).replace("@CRUST@", f"#{CRUST}").replace("@TEXT@", f"#{TEXT}")

    def block(m):
        selector, body = m.group(1), m.group(2)
        if vivid_fill(body) or (ON_ACCENT.search(selector) and not FILL.search(body)):
            body = WHITE.sub(r"\1@CRUST@", body)
        # Nos seletores, `#add-color-button` é nome e não cor: fora do corpo, só o @define-color muda.
        return f"{DEFINE.sub(lambda d: paint(d.group(0)), selector)}{{{paint(body)}}}"
    text = re.sub(r"([^{}]*)\{([^{}]*)\}", block, text)
    # O que vem depois do último bloco.
    head, brace, tail = text.rpartition("}")
    return head + brace + DEFINE.sub(lambda d: paint(d.group(0)), tail)


def png(src, dst):
    """Caixas, botões e chaves são imagem. O azul vira o Sapphire e o desenho em cima dele, escuro."""
    im = Image.open(src).convert("RGBA")
    cache = {}
    accent = (12, 117, 222)
    raw = im.tobytes()
    pixels = [tuple(raw[i:i + 4]) for i in range(0, len(raw), 4)]
    has_accent = any(p[3] > 200 and p[2] - p[0] > 120 for p in pixels)

    def one(p):
        c, a = p[:3], p[3]
        if a == 0:
            return p
        if c not in cache:
            if has_accent:
                # O desenho em cima do azul é branco ou cinza-escuro: quanto menos cor, mais escuro.
                cache[c] = mix(rgb(ACCENT), rgb(CRUST), (1 - (max(c) - min(c)) / (max(accent) - min(accent))) * 1.1)
            elif "unchecked" in src.name and max(c) < 70 and max(c) - min(c) > 8:
                # No GTK4 a borda da caixa vazia quase some no fundo; aqui ela aparece.
                cache[c] = rgb("6c7086")
            else:
                cache[c] = convert(c, "apps")
        return cache[c] + (a,)
    im.putdata([one(p) for p in pixels])
    im.save(dst)


# Papéis de cor da libadwaita; as formas continuam as do Mint.
ADWAITA = {
    "accent": ACCENT, "accent-bg": ACCENT, "accent-fg": CRUST, "destructive": "f38ba8", "destructive-bg": "f38ba8", "destructive-fg": CRUST,
    "success": "a6e3a1", "success-bg": "a6e3a1", "success-fg": CRUST, "warning": "f9e2af", "warning-bg": "f9e2af", "warning-fg": CRUST,
    "error": "f38ba8", "error-bg": "f38ba8", "error-fg": CRUST, "window-bg": BASE, "window-fg": TEXT, "view-bg": BASE, "view-fg": TEXT,
    "headerbar-bg": MANTLE, "headerbar-fg": TEXT, "headerbar-backdrop": MANTLE, "sidebar-bg": MANTLE, "sidebar-fg": TEXT, "sidebar-backdrop": MANTLE,
    "secondary-sidebar-bg": MANTLE, "secondary-sidebar-fg": TEXT, "secondary-sidebar-backdrop": MANTLE, "card-bg": "313244", "card-fg": TEXT,
    "dialog-bg": BASE, "dialog-fg": TEXT, "popover-bg": "313244", "popover-fg": TEXT, "overview-bg": CRUST, "overview-fg": TEXT,
    "thumbnail-bg": "313244", "thumbnail-fg": TEXT,
}


def adwaita(text):
    names = "".join(f"@define-color {k.replace('-', '_')}_color #{v};\n" for k, v in ADWAITA.items())
    roles = "".join(f"  --{k}-color: #{v};\n" for k, v in ADWAITA.items())
    return f"{text}\n\n/* Catppuccin Mocha */\n{names}:root {{\n{roles}}}\n"


# Barras no fundo do Mocha (base), o mesmo das janelas, com relógio e ícones no destaque: no tom mais
# escuro da paleta parecem pretas.
PANELS = f"""
.panel-top, .panel-bottom, .panel-left, .panel-right {{
  background-color: #{BASE};
  border-color: #313244;
  color: #{ACCENT}; }}
.panel-top .applet-box, .panel-bottom .applet-box, .panel-left .applet-box, .panel-right .applet-box {{
  color: #{ACCENT}; }}
  .panel-top .applet-box:hover, .panel-bottom .applet-box:hover, .panel-left .applet-box:hover, .panel-right .applet-box:hover {{
    background-color: #313244; }}
/* Cada item da bandeja na sua cor; o menu e o relógio ficam no destaque. Os do xapp-status (atualizações,
   Bluetooth, placa de vídeo) não têm classe própria: quem os pinta é a extensão destaque@kode-d-xeno. */
.panel-top .gmerry-applet {{ color: #f5c2e7; }}
.panel-top .notifications-cinnamon-org-applet {{ color: #f38ba8; }}
.panel-top .printers-cinnamon-org-applet {{ color: #cba6f7; }}
.panel-top .removable-drives-cinnamon-org-applet {{ color: #f9e2af; }}
.panel-top .keyboard-cinnamon-org-applet {{ color: #b4befe; }}
.panel-top .favorites-cinnamon-org-applet {{ color: #eba0ac; }}
.panel-top .network-cinnamon-org-applet {{ color: #a6e3a1; }}
.panel-top .sound-cinnamon-org-applet {{ color: #fab387; }}
.panel-top .power-cinnamon-org-applet {{ color: #f9e2af; }}
.panel-top .workspace-button {{
  width: 1.7em; border: none; border-radius: 6px; margin: 4px 1px;
  color: #7f849c; background-color: transparent; }}
  .panel-top .workspace-button:hover {{
    background-color: #313244; }}
  .panel-top .workspace-button:outlined, .panel-top .workspace-button:outlined:hover {{
    color: #{CRUST}; background-color: #{ACCENT}; }}
  .panel-top .workspace-button.gmerry-used {{
    color: #{TEXT}; }}
  .panel-top .workspace-button.gmerry-used:outlined {{
    color: #{CRUST}; }}
"""


def build(dest):
    shutil.rmtree(dest, ignore_errors=True)
    for part in sorted(p for p in APPS.iterdir() if p.is_dir() and re.match(r"gtk-|libada|libadwaita", p.name)):
        for src in part.rglob("*"):
            if not src.is_file():
                continue
            dst = dest / src.relative_to(APPS)
            dst.parent.mkdir(parents=True, exist_ok=True)
            if part.name.startswith("lib") and src.suffix == ".css":
                dst.write_text(adwaita(src.read_text()))
            elif src.suffix == ".css":
                dst.write_text(css(src.read_text(), "apps"))
            elif src.suffix == ".png" and src.parent.name == "assets":
                png(src, dst)
            elif src.suffix in (".svg", ".rc") or src.name == "gtkrc":
                dst.write_text(recolor(src.read_text(), "apps"))
            else:
                shutil.copy(src, dst)
    shell = dest / "cinnamon"
    shell.mkdir()
    for src in SHELL.iterdir():
        if src.suffix == ".css":
            text = css(src.read_text(), "shell")
            # Controle deslizante no destaque. É daqui que o bloqueio e a borda do GMerry tiram a cor.
            text = re.sub(r"(-slider-active-(?:background|border)-color:\s*)[^;]+", rf"\g<1>#{ACCENT}", text)
            (shell / src.name).write_text(text + PANELS)
        elif src.suffix == ".svg":
            (shell / src.name).write_text(recolor(src.read_text(), "shell"))
        else:
            shutil.copy(src, shell / src.name)
    index = (APPS / "index.theme").read_text().replace(APPS.name, dest.name)
    index = re.sub(r"^CursorTheme=.*\n", "", index, flags=re.M)  # o cursor não é deste tema
    (dest / "index.theme").write_text(index)


def icons(dest):
    """Pastas do Mint-Y-Blue no Sapphire. O resto vem do Mint-Y por herança."""
    shutil.rmtree(dest, ignore_errors=True)
    blue = (82, 148, 226)
    light = lambda c: 0.3 * c[0] + 0.59 * c[1] + 0.11 * c[2]

    def one(p):
        c, a = p[:3], p[3]
        if a == 0 or c[2] - c[0] < 15:  # transparente ou cinza (papel, lixeira)
            return p
        ratio = light(c) / light(blue)
        new = mix((0, 0, 0), rgb(ACCENT), ratio) if ratio <= 1 else mix(rgb(ACCENT), (255, 255, 255), (light(c) - light(blue)) / (255 - light(blue)))
        return new + (a,)
    # A pasta do usuário traz os símbolos de código feitos pelo icones-pasta.py.
    for root in (Path("/usr/share/icons/Mint-Y-Blue"), Path.home() / ".local/share/icons/Mint-Y-Blue"):
        for src in sorted(root.glob("places/*/*.png")):
            dst = dest / src.relative_to(root)
            dst.parent.mkdir(parents=True, exist_ok=True)
            if src.is_symlink():
                dst.symlink_to(src.readlink())
                continue
            im = Image.open(src).convert("RGBA")
            raw = im.tobytes()
            im.putdata([one(tuple(raw[i:i + 4])) for i in range(0, len(raw), 4)])
            im.save(dst)
    # O logo do Vicinae é preto e branco e a bandeja não o pinta: aqui vai só a lua, em mauve.
    (dest / "apps/scalable").mkdir(parents=True)
    (dest / "apps/scalable/vicinae.svg").write_text(
        '<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="36 36 440 440">'
        '<circle cx="256" cy="256" r="196" fill="none" stroke="#cba6f7" stroke-width="32"/>'
        '<path fill="#cba6f7" d="M335 110A166 166 0 1 0 335 402A154 154 0 0 1 335 110Z"/></svg>\n')
    index = Path("/usr/share/icons/Mint-Y-Blue/index.theme").read_text()
    index = index.replace("Name=Mint-Y-Blue", f"Name={dest.name}").replace("\nDirectories=", "\nDirectories=apps/scalable,")
    (dest / "index.theme").write_text(index.rstrip() + "\n\n[apps/scalable]\nContext=Applications\nSize=64\nMinSize=8\nMaxSize=512\nType=Scalable\n")


def wallpaper(path, w=3840, h=2160):
    """Ondas em camadas saindo de dois cantos, do Sapphire ao fundo escuro."""
    s = cairo.ImageSurface(cairo.FORMAT_RGB24, w, h)
    c = cairo.Context(s)
    c.set_source_rgb(*(x / 255 for x in rgb(BASE)))
    c.paint()
    stops = [rgb(x) for x in (BASE, "262b3d", "33435c", "456684", "5d96b8", ACCENT)]

    def corner(cx, cy, start, reach, phase):
        n = 6
        for i in range(n):
            r = reach * (1 - i / n) ** 0.92
            t = (i + 1) / n * (len(stops) - 1)
            k = min(int(t), len(stops) - 2)
            c.set_source_rgb(*(x / 255 for x in mix(stops[k], stops[k + 1], t - k)))
            c.move_to(cx, cy)
            for j in range(241):
                a = start + math.pi / 2 * j / 240
                wave = 1 + 0.075 * math.sin(5 * a + phase + i * 0.42) + 0.035 * math.sin(11 * a - phase + i * 0.7)
                c.line_to(cx + r * wave * math.cos(a), cy + r * wave * math.sin(a))
            c.close_path()
            c.fill()
    corner(0, h, -math.pi / 2, h * 0.80, 0.6)
    corner(w, 0, math.pi / 2, h * 0.66, 2.1)
    path.parent.mkdir(parents=True, exist_ok=True)
    s.write_to_png(str(path))


if __name__ == "__main__":
    if len(sys.argv) != 4:
        sys.exit(__doc__)
    build(Path(sys.argv[1]))
    wallpaper(Path(sys.argv[2]))
    icons(Path(sys.argv[3]))
