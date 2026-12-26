#!/usr/bin/env bash
# Home padrão: pastas pessoais em inglês na raiz do $HOME e código em ~/Work
# (a pasta de trabalho que o Omarchy já cria e usa).
#
# Uso: ./common/home.sh   (idempotente; nunca move nem apaga conteúdo)
set -euo pipefail

cfg="${XDG_CONFIG_HOME:-$HOME/.config}"
mkdir -p "$cfg" "$HOME"/{Desktop,Downloads,Documents,Music,Pictures,Videos,Templates,Public,Work}

cat >"$cfg/user-dirs.dirs" <<'DIRS'
# Pastas padrão na home (common/home.sh dos dotfiles).
XDG_DESKTOP_DIR="$HOME/Desktop"
XDG_DOWNLOAD_DIR="$HOME/Downloads"
XDG_DOCUMENTS_DIR="$HOME/Documents"
XDG_PROJECTS_DIR="$HOME/Work"
XDG_MUSIC_DIR="$HOME/Music"
XDG_PICTURES_DIR="$HOME/Pictures"
XDG_VIDEOS_DIR="$HOME/Videos"
XDG_TEMPLATES_DIR="$HOME/Templates"
XDG_PUBLICSHARE_DIR="$HOME/Public"
DIRS
# Sem isto, o xdg-user-dirs-update do login pode trocar os nomes pelo idioma.
printf 'enabled=False\n' >"$cfg/user-dirs.conf"

# Capturas do Spectacle (KDE).
if command -v kwriteconfig6 >/dev/null; then
    kwriteconfig6 --file spectaclerc --group ImageSave --key imageSaveLocation "file://$HOME/Downloads"
    kwriteconfig6 --file spectaclerc --group VideoSave --key videoSaveLocation "file://$HOME/Downloads"
fi
echo "Home: pastas padrão na raiz e código em ~/Work"
