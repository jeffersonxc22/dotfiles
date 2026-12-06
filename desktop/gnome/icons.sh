#!/usr/bin/env bash
# Monta o tema de ícones do GNOME e do Cinnamon, Hatter-Tela: os ícones do
# Hatter (gnome-look.org/p/2146096, GPL-3.0) com as pastas do Tela
# (vinceliuice/Tela-icon-theme, GPL-3.0, variante amarela), e o Tela cobrindo o que o Hatter não tem.
#
# Como: o Hatter-Tela é uma camada fina cujos diretórios places/ são links para
# os do Tela, e que herda o Hatter. A busca de ícones olha primeiro o próprio
# tema e depois os herdados, em profundidade: por isso o Inherits da cópia do
# Hatter é trocado para começar por Tela-dark, senão o Adwaita (herdado pelo
# Hatter) ganharia do Tela. Ordem final: pastas do Tela, Hatter, Tela, Adwaita,
# Papirus-Dark. Os simbólicos (inclusive de pasta) continuam os do Hatter.
#
# Uso: ./desktop/gnome/icons.sh   (idempotente; só instala, quem aplica é o apply.sh)
set -euo pipefail

icons="$HOME/.local/share/icons"
tela="$icons/Tela"
folders=Tela-yellow   # variante do Tela que dá a cor das pastas
hatter="$icons/Hatter"
dst="$icons/Hatter-Tela"
for cmd in curl unzip rsync sha256sum git; do
    command -v "$cmd" >/dev/null || { echo "ERRO: comando '$cmd' não encontrado." >&2; exit 1; }
done

# --- Hatter -----------------------------------------------------------------
# O gnome-look só entrega links assinados e temporários, então o link vem da
# API a cada instalação e o zip é conferido pelo sha256 fixado aqui. Quando o
# autor publicar outra versão, o sha256 deixa de bater: confira o zip novo e
# atualize hatter_version e hatter_sha.
hatter_id=2146096
hatter_version=4.2
hatter_sha=af454c326add68f0050b1df9785199c5d2671473da313061c7665d8cc5275687
if [[ ! -f $hatter/index.theme || $(cat "$hatter/.version" 2>/dev/null) != "$hatter_version" ]]; then
    echo "== Ícones Hatter $hatter_version (gnome-look.org/p/$hatter_id)"
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT
    url="$(curl -fsSL "https://api.opendesktop.org/ocs/v1/content/data/$hatter_id?format=json" |
        grep -oE '"downloadlink[0-9]+":"[^"]*/Hatter\.zip"' |
        sed -E '1!d; s/^"downloadlink[0-9]+":"//; s/"$//; s#\\/#/#g' || true)"
    [[ $url == https://*.pling.com/* ]] || { echo "ERRO: a API do gnome-look não devolveu o link do Hatter.zip." >&2; exit 1; }
    curl -fsSL -o "$tmp/Hatter.zip" "$url"
    echo "$hatter_sha  $tmp/Hatter.zip" | sha256sum -c --quiet ||
        { echo "ERRO: o Hatter.zip mudou (versão nova?); atualize hatter_version e hatter_sha em $0." >&2; exit 1; }
    # Só a base: Hatter-Blue, Hatter-Yaru-* etc. apenas recolorem as pastas,
    # que aqui são as do Tela.
    unzip -q "$tmp/Hatter.zip" 'Hatter/*' -d "$tmp/x"
    rsync -a --delete --exclude='icon-theme.cache' --exclude='*.sh' "$tmp/x/Hatter/" "$hatter/"
    echo "$hatter_version" >"$hatter/.version"
    gtk-update-icon-cache -f -t "$hatter" >/dev/null 2>&1 || true
fi

# --- Tela ---------------------------------------------------------------------
# Fetch raso do commit: o histórico completo do Tela leva minutos para clonar.
tela_commit=a1fffc5bfab716bd022dd228ee96fe3965cdb33d
if [[ ! -f $tela/index.theme || ! -f $icons/$folders/index.theme || $(cat "$tela/.dotfiles-commit" 2>/dev/null) != "$tela_commit" ]]; then
    echo "== Ícones Tela (vinceliuice/Tela-icon-theme)"
    src="${XDG_CACHE_HOME:-$HOME/.cache}/dotfiles/src/tela-icon-theme"
    [[ -d $src/.git ]] || { git init --quiet "$src"; git -C "$src" remote add origin https://github.com/vinceliuice/Tela-icon-theme; }
    git -C "$src" fetch --quiet --depth 1 origin "$tela_commit"
    git -C "$src" checkout --quiet --force FETCH_HEAD
    "$src/install.sh" -d "$icons" standard yellow >/dev/null
    echo "$tela_commit" >"$tela/.dotfiles-commit"
fi

# O que faltar no Hatter sai do Tela antes do Adwaita (a cópia do Hatter é nossa).
sed -i 's/^Inherits=.*/Inherits=Tela-dark,Adwaita,hicolor/' "$hatter/index.theme"

# --- Hatter-Tela: pastas do Tela por cima do Hatter ---------------------------
# Diretório:tamanho de cada places/ do Tela, como no index.theme dele.
sizes=(16:16 22:22 24:24 scalable:64)
build="$(mktemp -d "$icons/.Hatter-Tela.XXXXXX")"
mkdir "$build/places"
{
    printf '[Icon Theme]\nName=Hatter-Tela\n'
    printf 'Comment=Hatter com as pastas do Tela\n'
    printf 'Inherits=Hatter,Tela-dark,Adwaita,Papirus-Dark,hicolor\n'
    printf 'Example=folder\nFollowsColorScheme=true\n'
    printf 'Directories=places/16,places/22,places/24,places/scalable\n'
    for entry in "${sizes[@]}"; do
        dir="${entry%%:*}"; size="${entry##*:}"
        [[ -f $icons/$folders/$dir/places/folder.svg ]] || { echo "ERRO: $icons/$folders/$dir/places/folder.svg não existe." >&2; rm -rf "$build"; exit 1; }
        ln -s "../../$folders/$dir/places" "$build/places/$dir"
        printf '\n[places/%s]\nContext=Places\nSize=%s\n' "$dir" "$size"
        if [[ $dir == scalable ]]; then printf 'MinSize=22\nMaxSize=512\nType=Scalable\n'; else printf 'Type=Fixed\n'; fi
    done
} >"$build/index.theme"

rm -rf "$dst" "$icons/Hatter-Slot"
mv "$build" "$dst"
chmod 755 "$dst"
gtk-update-icon-cache -f -t "$dst" >/dev/null 2>&1 || true
echo "Hatter-Tela montado em $dst (pastas do Tela; o resto vem do Hatter e, na falta, do Tela)."
