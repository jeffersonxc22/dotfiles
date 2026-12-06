// Uso do processador, da memória, da GPU e do disco no painel: para cada um, um anel
// que se enche com a porcentagem, com o número e o nome (CPU, MEM, GPU, SSD) no meio.
// CPU e memória vêm do /proc; a GPU, do nvidia-smi (sem ele, o anel da GPU some);
// o disco é o sistema de arquivos da raiz.
const Applet = imports.ui.applet;
const Clutter = imports.gi.Clutter;
const Gio = imports.gi.Gio;
const St = imports.gi.St;
const GLib = imports.gi.GLib;
const Mainloop = imports.mainloop;
const Util = imports.misc.util;

const INTERVAL = 2; // s
const NAMES = {cpu: 'CPU', mem: 'MEM', gpu: 'GPU', disk: 'SSD'};
const GPU_CMD = 'nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader,nounits';

function read(path) {
    const [ok, bytes] = GLib.file_get_contents(path);
    return ok ? new TextDecoder().decode(bytes) : '';
}

const RING = 4; // espessura do anel, px
const ACCENT = [0x74 / 255, 0xc7 / 255, 0xec / 255]; // Sapphire, acento do tema

class Usage extends Applet.Applet {
    constructor(orientation, panelHeight, instanceId) {
        super(orientation, panelHeight, instanceId);
        this.set_applet_tooltip('Uso do processador, da memória, da GPU e do disco (/)');
        this._cpu = null; // [ocupado, total] da leitura anterior
        this._gpu = null; // null: sem nvidia-smi ou ainda sem resposta
        this._asking = false;
        this._boxes = {};
        this._labels = {};
        this._rings = {};
        this._values = {cpu: 0, mem: 0, gpu: 0, disk: 0};
        const size = Math.max(24, Math.min(panelHeight - 8, 48));
        const center = {x_align: Clutter.ActorAlign.CENTER, y_align: Clutter.ActorAlign.CENTER};
        for (const [key, name] of Object.entries(NAMES)) {
            const ring = this._rings[key] = new St.DrawingArea({width: size, height: size});
            ring.connect('repaint', () => this._draw(ring, this._values[key]));
            // Número em cima, nome embaixo, os dois dentro do anel.
            const text = new St.BoxLayout({vertical: true, x_expand: true, y_expand: true, ...center});
            this._labels[key] = new St.Label({style: `font-size: ${Math.round(size * 0.25)}px; font-weight: bold;`, x_align: Clutter.ActorAlign.CENTER});
            text.add_child(this._labels[key]);
            text.add_child(new St.Label({text: name, style: `font-size: ${Math.round(size * 0.17)}px;`, opacity: 180, x_align: Clutter.ActorAlign.CENTER}));
            const stack = this._boxes[key] = new St.Widget({layout_manager: new Clutter.BinLayout(), style: 'margin: 0 4px;', y_align: Clutter.ActorAlign.CENTER});
            stack.add_child(ring);
            stack.add_child(text);
            this.actor.add_child(stack);
        }
        this._update();
        this._timer = Mainloop.timeout_add_seconds(INTERVAL, () => {
            try {
                this._update();
            } catch (e) {
                global.logError(`usage@dotfiles: ${e}`);
            }
            return true;
        });
    }

    _update() {
        // Primeira linha: "cpu user nice system idle iowait irq softirq steal ..."
        const t = read('/proc/stat').split('\n')[0].trim().split(/\s+/).slice(1, 9).map(Number);
        const total = t.reduce((a, b) => a + b, 0);
        const busy = total - t[3] - t[4];
        const [b0, t0] = this._cpu ?? [busy, total];
        this._cpu = [busy, total];
        const cpu = total > t0 ? 100 * (busy - b0) / (total - t0) : 0;

        const mem = Object.fromEntries(read('/proc/meminfo').split('\n').map(l => l.split(/:\s+/)).map(([k, v]) => [k, parseInt(v)]));
        const used = 100 * (1 - mem.MemAvailable / mem.MemTotal);

        if (!this._asking) {
            this._asking = true;
            Util.spawnCommandLineAsyncIO(GPU_CMD, (stdout, _stderr, code) => {
                this._asking = false;
                const n = parseInt(stdout);
                this._gpu = code === 0 && !isNaN(n) ? n : null;
            });
        }
        this._boxes.gpu.visible = this._gpu !== null;
        const fs = Gio.File.new_for_path('/').query_filesystem_info('filesystem::size,filesystem::free', null);
        const disk = 100 * (1 - fs.get_attribute_uint64('filesystem::free') / fs.get_attribute_uint64('filesystem::size'));
        this._values = {cpu, mem: used, gpu: this._gpu ?? 0, disk};
        for (const [key, value] of Object.entries(this._values)) {
            this._labels[key].set_text(`${Math.round(value)}%`);
            this._rings[key].queue_repaint();
        }
    }

    // Trilho apagado na cor do texto do painel e, por cima, o arco do uso a partir do topo.
    _draw(area, value) {
        const cr = area.get_context();
        const [w, h] = area.get_surface_size();
        const fg = area.get_theme_node().get_foreground_color();
        const r = Math.min(w, h) / 2 - RING / 2;
        cr.setLineWidth(RING);
        cr.setSourceRGBA(fg.red / 255, fg.green / 255, fg.blue / 255, 0.2);
        cr.arc(w / 2, h / 2, r, 0, 2 * Math.PI);
        cr.stroke();
        cr.setLineCap(1); // ROUND
        cr.setSourceRGBA(...ACCENT, 1);
        cr.arc(w / 2, h / 2, r, -Math.PI / 2, -Math.PI / 2 + 2 * Math.PI * Math.min(Math.max(value, 0), 100) / 100);
        cr.stroke();
        cr.$dispose();
    }

    on_applet_removed_from_panel() {
        Mainloop.source_remove(this._timer);
    }
}

function main(metadata, orientation, panelHeight, instanceId) {
    return new Usage(orientation, panelHeight, instanceId);
}
