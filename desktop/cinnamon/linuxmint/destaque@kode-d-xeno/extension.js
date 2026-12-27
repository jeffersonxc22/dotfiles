// O tema "cinnamon" tem cores fixas: na tela de bloqueio, o campo da senha fica com a borda
// branca. Aqui a cor de destaque escolhida em Temas (a do tema dos aplicativos) entra por cima.
const Gio = imports.gi.Gio;
const GLib = imports.gi.GLib;
const St = imports.gi.St;
const Main = imports.ui.main;

let settings, settingsId, themeId, loaded; // loaded: {theme, file}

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
    unload();
    settings = null;
}
