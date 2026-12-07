#!/usr/bin/env bash
# Home no método PARA: só Projetos, Áreas, Recursos e Arquivados.
# As pastas pessoais padrão (Downloads, Imagens, Músicas, Vídeos...) ficam
# dentro de Recursos; o Público fica em Projetos; a Área de trabalho (uso
# contínuo) e Documentos ficam em Áreas. Fora delas só existem as quatro pastas PARA.
# Pastas ocultas (.config, .local...) não são tocadas.
#
# Uso: ./common/para.sh   (idempotente; nunca move nem apaga conteúdo)
set -euo pipefail

cfg="${XDG_CONFIG_HOME:-$HOME/.config}"
state="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/xdg-metadata-$(date +%Y%m%d%H%M%S)"
mkdir -p "$cfg"
mkdir -p "$HOME"/{Projetos,Áreas,Recursos,Arquivados}
mkdir -p "$HOME/Áreas/Desktop"
mkdir -p "$HOME/Projetos/Público"
mkdir -p "$HOME/Áreas/Documentos"
mkdir -p "$HOME/Recursos"/{Downloads,Imagens,Músicas,Vídeos,Modelos}

cat >"$cfg/user-dirs.dirs" <<'EOF'
# Gerado por common/para.sh (método PARA).
XDG_DESKTOP_DIR="$HOME/Áreas/Desktop"
XDG_DOWNLOAD_DIR="$HOME/Recursos/Downloads"
XDG_DOCUMENTS_DIR="$HOME/Áreas/Documentos"
XDG_PROJECTS_DIR="$HOME/Projetos"
XDG_MUSIC_DIR="$HOME/Recursos/Músicas"
XDG_PICTURES_DIR="$HOME/Recursos/Imagens"
XDG_VIDEOS_DIR="$HOME/Recursos/Vídeos"
XDG_TEMPLATES_DIR="$HOME/Recursos/Modelos"
XDG_PUBLICSHARE_DIR="$HOME/Projetos/Público"
EOF
# Sem isto, o xdg-user-dirs-update do login recria as pastas padrão.
printf 'enabled=False\n' >"$cfg/user-dirs.conf"

# Capturas do Spectacle vão para a caixa de entrada (Downloads).
if command -v kwriteconfig6 >/dev/null; then
    kwriteconfig6 --file spectaclerc --group ImageSave --key imageSaveLocation "file://$HOME/Recursos/Downloads"
    kwriteconfig6 --file spectaclerc --group VideoSave --key videoSaveLocation "file://$HOME/Recursos/Downloads"
fi

# Barra lateral do Dolphin: os atalhos guardam o caminho fixo, não consultam o
# user-dirs.dirs; reaponta cada pasta padrão para o lugar dela no PARA.
places="${XDG_DATA_HOME:-$HOME/.local/share}/user-places.xbel"
if [[ -f $places ]]; then
    mkdir -p "$state"; cp -a "$places" "$state/"
    for d in Áreas/Desktop Áreas/Documentos Recursos/{Downloads,Músicas,Imagens,Vídeos}; do
        sed -i -E "s|href=\"file://$HOME/([^\"]*/)?${d##*/}/?\"|href=\"file://$HOME/$d\"|" "$places"
    done
fi

# Favoritos do GTK (barra lateral do Nautilus e dos diálogos de arquivo): como
# no Dolphin, guardam o caminho fixo. Reaponta só os que ainda indicam uma
# pasta padrão na raiz do $HOME; os demais favoritos ficam como estão.
bookmarks="$cfg/gtk-3.0/bookmarks"
if [[ -f $bookmarks ]]; then
    mkdir -p "$state"; cp -a "$bookmarks" "$state/gtk-bookmarks"
    python3 - "$bookmarks" <<'PY'
import os, sys
from urllib.parse import quote, unquote

home = os.path.expanduser("~")
para = {
    "Áreas/Desktop": ["Desktop", "Área de trabalho", "Área de Trabalho"],
    "Áreas/Documentos": ["Documentos", "Documents"],
    "Recursos/Downloads": ["Downloads"],
    "Recursos/Músicas": ["Músicas", "Música", "Music"],
    "Recursos/Imagens": ["Imagens", "Pictures"],
    "Recursos/Vídeos": ["Vídeos", "Videos"],
    "Recursos/Modelos": ["Modelos", "Templates"],
    "Projetos/Público": ["Público", "Public"],
}
old_to_new = {f"{home}/{old}": f"{home}/{new}" for new, olds in para.items() for old in olds}
path = sys.argv[1]
out, seen = [], set()
for line in open(path, encoding="utf-8").read().splitlines():
    uri, _, label = line.partition(" ")
    if uri.startswith("file://"):
        target = unquote(uri[7:]).rstrip("/")
        if target in old_to_new:
            uri, label = "file://" + quote(old_to_new[target]), ""
    if uri in seen:
        continue
    seen.add(uri)
    out.append(f"{uri} {label}".rstrip())
open(path, "w", encoding="utf-8").write("\n".join(out) + "\n")
PY
fi

# Nomes em inglês e em português, como o xdg-user-dirs cria em cada idioma.
for d in Desktop Documents Downloads Music Pictures Projects Public Templates Videos \
    "Área de trabalho" "Área de Trabalho" Documentos Música Músicas Imagens Público Modelos Vídeos; do
    [[ -d $HOME/$d && ! -L $HOME/$d ]] || continue
    # O KDE põe um .directory de metadados mesmo em pastas vazias; guarde-o em
    # vez de deixar a pasta fora do PARA (nunca apagar conteúdo do usuário).
    if [[ -f $HOME/$d/.directory ]] && (( $(find "$HOME/$d" -mindepth 1 -maxdepth 1 | wc -l) == 1 )); then
        mkdir -p "$state/$d"
        mv "$HOME/$d/.directory" "$state/$d/.directory"
    fi
    if rmdir "$HOME/$d" 2>/dev/null; then
        echo "  removida ~/$d (vazia)"
    else
        echo "aviso: ~/$d tem conteúdo; mova para a pasta PARA certa e apague à mão." >&2
    fi
done
echo "Home PARA: ~/Projetos ~/Áreas ~/Recursos ~/Arquivados"
