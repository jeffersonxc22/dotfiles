#!/usr/bin/env bash
# GSConnect: o KDE Connect do GNOME (celular ↔ PC: área de transferência,
# notificações, arquivos). Instala a extensão, abre as portas no ufw e liga a
# área de transferência automática nos aparelhos já pareados.
#
# O pareamento é manual (ver "GSConnect" no README desta pasta). Como a opção
# da área de transferência é por aparelho, rode este script de novo depois de
# parear um aparelho novo.
#
# Uso: ./desktop/gnome/gsconnect.sh   (dentro da sessão GNOME; idempotente; pede sudo para o ufw)
set -euo pipefail

uuid=gsconnect@andyholmes.github.io
ext="$HOME/.local/share/gnome-shell/extensions/$uuid"
name=org.gnome.Shell.Extensions.GSConnect
dconf_base=/org/gnome/shell/extensions/gsconnect

echo "== Extensão"
if [[ ! -d $ext && ! -d /usr/share/gnome-shell/extensions/$uuid ]]; then
    # shortcut: sem pacote nos repositórios do CachyOS/Arch; o extensions.gnome.org
    # entrega a versão compatível com o GNOME Shell em uso, sem checksum fixo.
    shell_ver="$(gnome-shell --version | grep -oE '[0-9]+' | head -1)"
    tmp="$(mktemp -d)"
    curl -fsSL -o "$tmp/gsconnect.zip" \
        "https://extensions.gnome.org/download-extension/$uuid.shell-extension.zip?shell_version=$shell_ver"
    gnome-extensions install --force "$tmp/gsconnect.zip"
    rm -rf "$tmp"
    echo "  instalada; o GNOME só a carrega no próximo login."
fi
# `gnome-extensions enable` falha enquanto o Shell não carregou a extensão
# (recém-instalada no Wayland): nesse caso grava direto na lista de habilitadas.
gnome-extensions enable "$uuid" 2>/dev/null || python3 - "$uuid" <<'PY'
import ast, subprocess, sys

args = ["org.gnome.shell", "enabled-extensions"]
raw = subprocess.check_output(["gsettings", "get", *args], text=True).strip()
enabled = ast.literal_eval(raw.removeprefix("@as "))
if sys.argv[1] not in enabled:
    subprocess.run(["gsettings", "set", *args, str(enabled + [sys.argv[1]])], check=True)
PY

echo "== Firewall (ufw): portas 1714-1764 do KDE Connect"
if command -v ufw >/dev/null; then
    sudo ufw allow 1714:1764/udp >/dev/null
    sudo ufw allow 1714:1764/tcp >/dev/null
else
    echo "  ufw não instalado; nada a liberar."
fi

echo "== ~/.ssh/known_hosts"
# O plugin de arquivos (SFTP) roda `ssh-keygen -R` e falha se o arquivo não existir.
mkdir -p -m 700 "$HOME/.ssh"
[[ -e $HOME/.ssh/known_hosts ]] || install -m 600 /dev/null "$HOME/.ssh/known_hosts"

echo "== Serviço"
# A extensão cria o arquivo de serviço D-Bus ao ser ligada; o dbus-broker que já
# estava rodando não relê a pasta e a janela fica em "Aguardando serviço…".
if [[ -e $HOME/.local/share/dbus-1/services/$name.service ]] \
    && ! busctl --user list --activatable --no-legend | grep -q "^$name "; then
    systemctl --user reload dbus-broker.service 2>/dev/null || true
fi
busctl --user call org.freedesktop.DBus /org/freedesktop/DBus org.freedesktop.DBus \
    StartServiceByName su "$name" 0 >/dev/null 2>&1 \
    || echo "  serviço ainda não disponível (sobe no próximo login)."

echo "== Área de transferência automática nos aparelhos pareados"
# O padrão da extensão é desligado nos dois sentidos.
paired=0
while read -r id; do
    [[ -n $id && $(dconf read "$dconf_base/device/$id/paired") == true ]] || continue
    dconf write "$dconf_base/device/$id/plugin/clipboard/send-content" true
    dconf write "$dconf_base/device/$id/plugin/clipboard/receive-content" true
    echo "  $(dconf read "$dconf_base/device/$id/name")"
    paired=$((paired + 1))
done < <(dconf read "$dconf_base/devices" | grep -oE "'[^']+'" | tr -d "'" || true)
((paired)) || echo "  nenhum aparelho pareado; pareie e rode este script de novo."
