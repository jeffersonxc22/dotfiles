// O tema "cinnamon" tem cores fixas: na tela de bloqueio, o campo da senha fica com a borda
// branca. Aqui a cor de destaque escolhida em Temas (a do tema dos aplicativos) entra por cima.
const Gio = imports.gi.Gio;
const GLib = imports.gi.GLib;
const St = imports.gi.St;
const Main = imports.ui.main;

const AppletManager = imports.ui.appletManager;
const {clearTimeout, setTimeout} = imports.misc.util;

let settings, settingsId, themeId, loaded; // loaded: {theme, file}
let trays = [], retry = 0;

// Bandeja no Catppuccin Mocha: uma cor por programa. Só com esse tema; nos outros fica a cor dele.
const TRAY = {mintupdate: '#f38ba8', blueman: '#89b4fa', 'nvidia-prime': '#94e2d5', mintreport: '#fab387'};
const OTHERS = ['#cba6f7', '#f5c2e7', '#94e2d5', '#fab387', '#a6e3a1'];

function paint(applet) {
    const mocha = settings.get_string('gtk-theme').endsWith('Mocha');
    for (const icon of Object.values(applet.statusIcons ?? {})) {
        const name = icon.proxy?.name ?? '';
        const sum = [...name].reduce((total, letter) => total + letter.charCodeAt(0), 0);
        icon.actor?.set_style(mocha ? `color: ${TRAY[name] ?? OTHERS[sum % OTHERS.length]};` : null);
    }
}

function watchTrays() {
    unwatchTrays();
    for (const applet of AppletManager.getRunningInstancesForUuid('xapp-status@cinnamon.org')) {
        const box = applet.manager_container;
        // O ícone entra na barra antes de dizer de que programa é.
        const id = box.connect('actor-added', () => setTimeout(() => trays.length && paint(applet), 300));
        trays.push([box, id]);
        paint(applet);
    }
    if (!trays.length) // no login a extensão pode ligar antes dos applets
        retry = setTimeout(watchTrays, 2000);
}

function unwatchTrays() {
    if (retry)
        clearTimeout(retry);
    retry = 0;
    for (const [box, id] of trays) {
        try {
            box.disconnect(id);
        } catch { /* o applet já saiu */ }
    }
    trays = [];
}

// A cor só existe dentro do tema; vem do arquivo do Cinnamon que acompanha o dos aplicativos.
function accent() {
    const name = settings.get_string('gtk-theme');
    const dirs = [`${GLib.get_home_dir()}/.themes`,
        ...[GLib.get_user_data_dir(), ...GLib.get_system_data_dirs()].map(dir => `${dir}/themes`)];
    for (const dir of dirs) {
        try {
            const [, bytes] = GLib.file_get_contents(`${dir}/${name}/cinnamon/cinnamon.css`);
            const match = /-slider-active-background-color:\s*(#[0-9a-f]{6})\b/i.exec(new TextDecoder().decode(bytes));
            if (match)
                return match[1];
        } catch { /* o tema não está nesta pasta */ }
    }
    return null;
}

const css = color => `
.screen-shield .prompt-dialog .prompt-dialog-password-entry,
.screen-shield .prompt-dialog .prompt-dialog-password-entry:focus { border: 2px solid ${color}; }
.screen-shield .prompt-dialog .user-widget .user-icon { border: 2px solid ${color}; }
.screen-shield .icon-button:hover, .screen-shield .icon-button:focus { background-color: ${color}; }
.screen-shield .albumart-widget .albumart-track-info-box .albumart-volume-box .albumart-volume-slider {
  -slider-active-background-color: ${color}; }
`;

function unload() {
    if (loaded)
        loaded.theme.unload_stylesheet(loaded.file);
    loaded = null;
}

function load() {
    unload();
    const color = accent();
    if (!color)
        return;
    // Um arquivo por cor: o St guarda a folha pelo caminho e não relê o mesmo.
    const file = `${GLib.get_user_runtime_dir()}/destaque-bloqueio-${color.slice(1)}.css`;
    GLib.file_set_contents(file, css(color));
    const theme = St.ThemeContext.get_for_stage(global.stage).get_theme();
    theme.load_stylesheet(file);
    loaded = {theme, file};
    watchTrays();
}

// O Cinnamon guarda os estilos já calculados; só recarregar o tema os refaz com a cor nova.
// A recarga avisa 'theme-set', que chama o load.
function reload() {
    Main.themeManager._changeTheme();
}

function init() {}

function enable() {
    settings = new Gio.Settings({schema_id: 'org.cinnamon.desktop.interface'});
    settingsId = settings.connect('changed::gtk-theme', reload);
    themeId = Main.themeManager.connect('theme-set', load);
    reload();
}

function disable() {
    settings.disconnect(settingsId);
    Main.themeManager.disconnect(themeId);
    unwatchTrays();
    unload();
    settings = null;
}
