#!/usr/bin/env bash
# Vicinae (lançador em Meta+Espaço) no Linux Mint: AppImage oficial aberto em ~/.local/opt, porque o
# .tar.gz pede bibliotecas mais novas que as do Mint 27. Para atualizar, troque versão e sha256.
#
# vicinae.json: sem layer-shell (com um monitor só, o Muffin derruba o servidor na segunda abertura:
# vicinaehq/vicinae#2369), sem telemetria e sem o serviço que lê o teclado inteiro.
#
# Uso: vicinae.sh            instala, configura e liga
#      vicinae.sh remover    desliga e apaga o programa; a configuração fica
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
version=0.31.2
sha256=187de8fa655a67d989ed9076df41a99306cb644ebcbdfdd90f0eefd6d0232b51
dest="$HOME/.local/opt/vicinae"
unit="$HOME/.config/systemd/user/vicinae.service"
data="${XDG_DATA_HOME:-$HOME/.local/share}"

if [[ ${1:-} == remover ]]; then
    systemctl --user disable --now vicinae 2>/dev/null || true
    rm -f "$unit" "$HOME/.local/bin/vicinae" "$data/applications/vicinae.desktop"
    rm -rf "$dest"
    systemctl --user daemon-reload
    echo "Vicinae removido. Rode desktop/cinnamon/apply.sh --apply para refazer os atalhos."
    exit
fi

if [[ $(cat "$dest/.versao" 2>/dev/null) != "$version" ]]; then
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT
    curl -fsSL -o "$tmp/v.AppImage" "https://github.com/vicinaehq/vicinae/releases/download/v$version/Vicinae-x86_64.AppImage"
    echo "$sha256  $tmp/v.AppImage" | sha256sum -c --quiet
    chmod +x "$tmp/v.AppImage"
    (cd "$tmp" && ./v.AppImage --appimage-extract >/dev/null)
    rm -rf "$dest"
    mkdir -p "$(dirname "$dest")"
    mv "$tmp/squashfs-root" "$dest"
    echo "$version" >"$dest/.versao"
fi
mkdir -p "$HOME/.local/bin" "$data/vicinae/themes"
# Script, e não link: o AppRun procura os arquivos dele pela pasta de onde foi chamado.
rm -f "$HOME/.local/bin/vicinae"
printf '#!/bin/sh\nexec "%s/AppRun" "$@"\n' "$dest" >"$HOME/.local/bin/vicinae"
chmod +x "$HOME/.local/bin/vicinae"
sed -e 's/^name = .*/name = "Catppuccin Mocha Sapphire"/' -e 's/^accent = .*/accent = "#74C7EC"/' -e '/^icon = /d' \
    "$dest/usr/share/vicinae/themes/catppuccin-mocha.toml" >"$data/vicinae/themes/catppuccin-mocha-sapphire.toml"
# Só na primeira vez: depois vale o que a tela de configurações do Vicinae gravar.
[[ -e $HOME/.config/vicinae/settings.json ]] || install -Dm644 "$here/vicinae.json" "$HOME/.config/vicinae/settings.json"
install -Dm644 "$dest/usr/share/applications/vicinae.desktop" "$data/applications/vicinae.desktop"
install -Dm644 "$dest/vicinae.png" "$data/icons/hicolor/256x256/apps/vicinae.png"
mkdir -p "$(dirname "$unit")"
sed "s|^ExecStart=vicinae|ExecStart=$dest/AppRun|; s/^RestartSec=.*/RestartSec=5/" "$dest/usr/lib/systemd/user/vicinae.service" >"$unit"
systemctl --user daemon-reload
systemctl --user enable --now vicinae
