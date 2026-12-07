// Fundo da tela de login: o papel de parede com o blur da tela de bloqueio, no
// lugar do cinza do tema. Mesmo método e valores de ui/unlockDialog.js do Shell
// (conferido no GNOME 51). API interna: Main.screenShield._lockDialogGroup.
// O papel de parede vem do dconf do GDM (login-cursor.sh grava picture-uri).
import Clutter from 'gi://Clutter';
import Shell from 'gi://Shell';
import St from 'gi://St';
import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';
import * as Background from 'resource:///org/gnome/shell/ui/background.js';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';

export default class LoginBlur extends Extension {
    enable() {
        this._managers = [];
        this._group = new Clutter.Actor();
        Main.screenShield._lockDialogGroup.insert_child_below(this._group, null);
        Main.layoutManager.connectObject('monitors-changed', () => this._update(), this);
        this._update();
    }

    disable() {
        Main.layoutManager.disconnectObject(this);
        this._managers.forEach(manager => manager.destroy());
        this._group.destroy();
        this._managers = this._group = null;
    }

    _update() {
        this._managers.forEach(manager => manager.destroy());
        this._group.destroy_all_children();
        const radius = 90 * St.ThemeContext.get_for_stage(global.stage).scale_factor;
        this._managers = Main.layoutManager.monitors.map((monitor, monitorIndex) => {
            const widget = new St.Widget({
                style_class: 'screen-shield-background',
                x: monitor.x,
                y: monitor.y,
                width: monitor.width,
                height: monitor.height,
                effect: new Shell.BlurEffect({brightness: 0.65, radius}),
            });
            this._group.add_child(widget);
            return new Background.BackgroundManager({container: widget, monitorIndex, controlPosition: false});
        });
    }
}
