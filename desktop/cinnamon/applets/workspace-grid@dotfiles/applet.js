// Seletor de áreas de trabalho em duas fileiras (1–5 em cima, 6–10 embaixo).
// O applet padrão só desenha uma fileira, e o Cinnamon fixa o layout em 1 linha
// (main.js); aqui o Muffin recebe a mesma grade, então ir da 2 para a 6 anima
// na diagonal e Ctrl+Alt+↑/↓ troca de fileira. Ao trocar, o aviso na tela mostra
// a grade com a área atual marcada (no lugar do nome da área), e a tela inteira
// (papel de parede e janelas) desliza pela grade até a área de destino, como no KDE;
// o Cinnamon só desliza as janelas.
const St = imports.gi.St;
const Meta = imports.gi.Meta;
const Clutter = imports.gi.Clutter;
const Mainloop = imports.mainloop;
const WorkspaceGroup = imports.ui.workspaceAnimation.WorkspaceGroup; // cópia de uma área (papel de parede + janelas)
const Applet = imports.ui.applet;
const Main = imports.ui.main;

const ROWS = 2;
const SLIDE_MS = 400; // deslize entre áreas; o padrão do Cinnamon é 150
const GAP = 48;       // faixa preta entre áreas vizinhas durante o deslize
const OSD_MS = 900;   // tempo do aviso em grade na tela
const CELL = 'width: 72px; height: 44px; margin: 4px; border-radius: 8px; font-size: 18px; font-weight: bold;';
const CELL_IDLE = CELL + ' background-color: rgba(205, 214, 244, 0.12);';
const CELL_ACTIVE = CELL + ' background-color: #74c7ec; color: #11111b;'; // Sapphire, acento do tema

class WorkspaceGrid extends Applet.Applet {
    constructor(metadata, orientation, panelHeight, instanceId) {
        super(orientation, panelHeight, instanceId);
        this._manager = global.workspace_manager;
        this._buttons = [];
        this._signals = [
            [this._manager, this._manager.connect('notify::n-workspaces', () => this._build())],
            [global.window_manager, global.window_manager.connect('switch-workspace', () => this._mark())],
        ];
        this._slideDefault = Main.wm.WORKSPACE_ANIMATION_TIME;
        Main.wm.WORKSPACE_ANIMATION_TIME = SLIDE_MS;
        // Sombreia o método do protótipo; o delete na remoção devolve o aviso padrão.
        Main.wm.showWorkspaceOSD = () => this._showOsd();
        Main.wm._switchWorkspace = (...args) => this._slide(...args);
        this._build();
    }

    _build() {
        const count = this._manager.n_workspaces;
        const cols = Math.ceil(count / ROWS);
        this._manager.override_workspace_layout(Meta.DisplayCorner.TOPLEFT, false, ROWS, cols);

        this.actor.destroy_all_children();
        this._buttons = [];
        // _panelHeight vem em pixels físicos; o CSS do St é multiplicado pela escala.
        const side = Math.floor(this._panelHeight / ROWS / global.ui_scale);
        const style = `width: ${side + 6}px; height: ${side}px; padding: 0; font-weight: bold; font-size: ${Math.floor(side * 0.6)}px;`;
        const grid = new St.BoxLayout({ vertical: true });
        for (let row = 0; row < ROWS; row++) {
            const line = new St.BoxLayout();
            for (let i = row * cols; i < Math.min(count, (row + 1) * cols); i++) {
                // 'workspace-button' é a classe do applet padrão: as cores vêm do tema.
                const button = new St.Button({ style_class: 'workspace-button', style, label: String(i + 1) });
                button.connect('clicked', () => Main.wm.moveToWorkspace(this._manager.get_workspace_by_index(i)));
                line.add_actor(button);
                this._buttons.push(button);
            }
            grid.add_actor(line);
        }
        this.actor.add_actor(grid);
        this._mark();
        this._buildOsd(count, cols);
    }

    // Monta em cada monitor as cópias de todas as áreas na posição da grade e
    // desliza o conjunto da área de origem até a de destino.
    _slide(cinnamonwm, from, to, direction) {
        if (this._endSlide)
            this._endSlide();
        const grab = global.display.get_grab_op();
        // Gesto em curso, animações desligadas ou janela sendo arrastada: fica o efeito padrão.
        if (!Main.animations_enabled || Main.modalCount || Main.wm._movingWindow ||
            (Main.wm.workspaceAnimation && Main.wm.workspaceAnimation.gestureActive) ||
            grab === Meta.GrabOp.MOVING || grab === Meta.GrabOp.KEYBOARD_MOVING) {
            Object.getPrototypeOf(Main.wm)._switchWorkspace.call(Main.wm, cinnamonwm, from, to, direction);
            return;
        }
        Main.soundManager.play('switch');
        Main.wm.showWorkspaceOSD();

        const count = this._manager.n_workspaces;
        const cols = Math.ceil(count / ROWS);
        const cell = index => [index % cols, Math.floor(index / cols)];
        const [fromCol, fromRow] = cell(from);
        const [toCol, toRow] = cell(to);
        const boxes = [];
        let killId = 0;
        this._endSlide = () => {
            this._endSlide = null;
            cinnamonwm.disconnect(killId);
            // Overview e Expo escondem o grupo de janelas por conta própria.
            if (!Main.overview.visible && !Main.expo.visible)
                global.window_group.show();
            Meta.enable_unredirect_for_display(global.display);
            boxes.forEach(box => box.destroy());
            cinnamonwm.completed_switch_workspace();
        };
        killId = cinnamonwm.connect('kill-switch-workspace', () => this._endSlide && this._endSlide());

        Meta.disable_unredirect_for_display(global.display);
        for (const monitor of Main.layoutManager.monitors) {
            const stepX = monitor.width + GAP, stepY = monitor.height + GAP;
            const box = new St.Widget({ clip_to_allocation: true, style: 'background-color: black;',
                                        x: monitor.x, y: monitor.y, width: monitor.width, height: monitor.height });
            const board = new Clutter.Actor({ x: -fromCol * stepX, y: -fromRow * stepY });
            for (let i = 0; i < count; i++) {
                const group = new WorkspaceGroup(this._manager.get_workspace_by_index(i), monitor);
                const [col, row] = cell(i);
                group.set_position(col * stepX, row * stepY);
                board.add_child(group);
            }
            box.add_child(board);
            box.add_child(new WorkspaceGroup(null, monitor)); // janelas fixadas em todas as áreas não deslizam
            Main.switcherGroup.add_actor(box);
            boxes.push(box);
            board.ease({ x: -toCol * stepX, y: -toRow * stepY, duration: SLIDE_MS,
                         mode: Clutter.AnimationMode.EASE_OUT_CUBIC,
                         onStopped: () => this._endSlide && this._endSlide() });
        }
        global.window_group.hide();
    }

    _buildOsd(count, cols) {
        this._destroyOsd();
        // 'info-osd' é a classe dos avisos do tema: fundo e cor do texto vêm dele.
        this._osd = new St.BoxLayout({ vertical: true, style_class: 'info-osd', style: 'border-radius: 16px; spacing: 0;', visible: false });
        this._osdCells = [];
        for (let row = 0; row < ROWS; row++) {
            const line = new St.BoxLayout();
            for (let i = row * cols; i < Math.min(count, (row + 1) * cols); i++) {
                const cell = new St.Label({ text: String(i + 1), style: CELL_IDLE });
                cell.clutter_text.set_x_align(Clutter.ActorAlign.CENTER);
                cell.clutter_text.set_y_align(Clutter.ActorAlign.CENTER);
                line.add_actor(cell);
                this._osdCells.push(cell);
            }
            this._osd.add_actor(line);
        }
        Main.uiGroup.add_actor(this._osd);
    }

    _showOsd() {
        if (!global.settings.get_boolean('workspace-osd-visible'))
            return;
        const active = this._manager.get_active_workspace_index();
        this._osdCells.forEach((cell, i) => cell.set_style(i === active ? CELL_ACTIVE : CELL_IDLE));
        const monitor = Main.layoutManager.primaryMonitor;
        const [, , width, height] = this._osd.get_preferred_size();
        this._osd.set_position(monitor.x + Math.floor((monitor.width - width) / 2),
                               monitor.y + Math.floor((monitor.height - height) / 2));
        this._osd.remove_all_transitions();
        this._osd.opacity = 255;
        this._osd.show();
        this._osd.raise_top();
        if (this._osdTimer)
            Mainloop.source_remove(this._osdTimer);
        this._osdTimer = Mainloop.timeout_add(OSD_MS, () => {
            this._osdTimer = 0;
            this._osd.ease({ opacity: 0, duration: 200, onComplete: () => this._osd.hide() });
            return false;
        });
    }

    _destroyOsd() {
        if (this._osdTimer)
            Mainloop.source_remove(this._osdTimer);
        this._osdTimer = 0;
        if (this._osd)
            this._osd.destroy();
        this._osd = null;
    }

    _mark() {
        const active = this._manager.get_active_workspace_index();
        this._buttons.forEach((button, i) => {
            if (i === active)
                button.add_style_pseudo_class('outlined');
            else
                button.remove_style_pseudo_class('outlined');
        });
    }

    // O GMerry (extensão) insere o indicador dele no índice 0 da zona do painel,
    // fora da lista de applets; este applet volta para a frente sempre que algo entra.
    on_applet_added_to_panel() {
        this._zone = this.actor.get_parent();
        const toFront = () => this._zone.set_child_at_index(this.actor, 0);
        this._zoneId = this._zone.connect('actor-added', toFront);
        toFront();
    }

    on_panel_height_changed() {
        this._build();
    }

    on_applet_removed_from_panel() {
        this._signals.forEach(([object, id]) => object.disconnect(id));
        if (this._zone)
            this._zone.disconnect(this._zoneId);
        this._destroyOsd();
        if (this._endSlide)
            this._endSlide();
        delete Main.wm.showWorkspaceOSD;
        delete Main.wm._switchWorkspace;
        Main.wm.WORKSPACE_ANIMATION_TIME = this._slideDefault;
        // Volta ao layout que o Cinnamon define ao iniciar.
        this._manager.override_workspace_layout(Meta.DisplayCorner.TOPLEFT, false, 1, -1);
    }
}

function main(metadata, orientation, panelHeight, instanceId) {
    return new WorkspaceGrid(metadata, orientation, panelHeight, instanceId);
}
