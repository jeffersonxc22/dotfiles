// O PowerDevil fixa o máximo do brilho ao iniciar. Se inicia com a tela embutida
// desligada, usa a escala 0-100 do nvidia_0 no painel Intel (0-96000) e a tela
// fica em ~0,1% com o KDE marcando 100%. Reiniciá-lo com a tela ligada corrige.
function internalOn() {
    return workspace.screens.some(function (s) { return s.name.indexOf("eDP") === 0; });
}

var was = internalOn();
var timer = new QTimer();
timer.singleShot = true;
timer.interval = 2000; // espera o sysfs marcar o conector como enabled
timer.timeout.connect(function () {
    callDBus("org.freedesktop.systemd1", "/org/freedesktop/systemd1",
        "org.freedesktop.systemd1.Manager", "RestartUnit", "plasma-powerdevil.service", "replace");
});

workspace.screensChanged.connect(function () {
    var now = internalOn();
    if (now && !was) timer.start();
    was = now;
});
