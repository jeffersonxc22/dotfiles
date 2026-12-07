#!/usr/bin/env bash
# Instala o tema GTK Colloid-Dark-Catppuccin (vinceliuice/Colloid-gtk-theme com
# o tweak catppuccin) em ~/.local/share/themes, no commit pinado,
# pelo install.sh do próprio projeto (só escreve em $HOME). Hoje só o Cinnamon o usa (o GNOME fica no Adwaita);
# quem aplica é o apply.sh dele. Com -l o instalador também
# grava gtk.css e assets em ~/.config/gtk-4.0 (apps libadwaita não leem
# gtk-theme). Desfazer: o mesmo install.sh, em
# ~/.cache/dotfiles/src/colloid-gtk-theme, com `-u -l`.
#
# A paleta catppuccin do Colloid mistura Frappé e Macchiato; antes de compilar
# o script troca os fundos pelos do Mocha (crust, mantle, base, surface0) e o
# acento pelo Sapphire, e depois devolve o clone ao estado do commit.
#
# Uso: ./desktop/gnome/gtk-theme.sh   (idempotente)
set -euo pipefail
repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
# shellcheck source=../../common/lib.sh
source "$repo/common/lib.sh"

commit=fe11342f37f124f1b29d44cf33e9a06053f4bba2
theme=Colloid-Dark-Catppuccin
themes="$HOME/.local/share/themes"
stamp="$themes/$theme/.dotfiles-commit"
versao="$commit mocha-sapphire menu3 selecao sidebar"
gtk4="$HOME/.config/gtk-4.0"

if [[ $(cat "$stamp" 2>/dev/null) == "$versao" && -f $gtk4/gtk.css && ! -L $gtk4 ]]; then
    echo "$theme já instalado ($commit)."
    exit 0
fi
# Sem sassc o instalador do Colloid chama sudo por conta própria.
command -v sassc >/dev/null || { echo "Falta o sassc (está em packages.cachyos.txt): sudo pacman -S --needed sassc" >&2; exit 1; }
# Link deixado por um tema anterior: sem remover, o instalador escreveria dentro do tema antigo.
[[ -L $gtk4 ]] && rm "$gtk4"
src="$(fetch_repo https://github.com/vinceliuice/Colloid-gtk-theme "$commit" colloid-gtk-theme)"
paleta=src/sass/_color-palette-catppuccin.scss
trap 'git -C "$src" checkout --quiet -- "$paleta"' EXIT
sed -i -E \
    -e 's/^(\$grey-800:).*/\1 #11111b;/' -e 's/^(\$grey-750:).*/\1 #181825;/' \
    -e 's/^(\$grey-700:).*/\1 #1e1e2e;/' -e 's/^(\$grey-650:).*/\1 #313244;/' \
    -e 's/^(\$default-light:).*/\1 #74c7ec;/' "$src/$paleta"
[[ $(git -C "$src" diff --numstat -- "$paleta" | cut -f1) == 5 ]] || { echo "ERRO: a paleta do Colloid mudou; revise o sed em $0." >&2; exit 1; }
"$src/install.sh" -d "$themes" -c dark --tweaks catppuccin -l
# Barra lateral dos apps libadwaita (Nautilus) no mesmo tom da janela (base),
# em vez do mantle: sem isso a janela fica em dois tons.
sed -i -E 's/^(@define-color sidebar_bg_color) #181825;/\1 #1e1e2e;/' "$gtk4/gtk.css"
grep -q '^@define-color sidebar_bg_color #1e1e2e;' "$gtk4/gtk.css" || { echo "ERRO: sidebar_bg_color não encontrado em $gtk4/gtk.css; revise o sed em $0." >&2; exit 1; }
# O Colloid não estiliza o menu novo do Cinnamon (.appmenu-*) e a barra lateral
# ficava no cinza do tema padrão: aqui ela fica sem fundo próprio, no tom do
# menu, com os botões nas cores do Mocha e a foto de perfil redonda. As regras
# vão completas (padding, raio) porque o St não as herdou do tema padrão quando
# só as cores foram redefinidas.
cat >>"$themes/$theme/cinnamon/cinnamon.css" <<'CSS'

.appmenu-sidebar { padding: 10px 0px; background-color: transparent; border-right-width: 0; }
.appmenu-sidebar-button { padding: 3px 6px 3px 6px; margin: 0 10px 0 10px; border-radius: 8px; spacing: 4px; }
.appmenu-sidebar-button:hover { background-color: #313244; }
.appmenu-system-button,
.appmenu-sidebar .appmenu-system-button { padding: 8.4px; border: 1px solid #313244; border-radius: 9999px; background-color: #313244; }
.appmenu-sidebar .appmenu-system-button-lock:hover,
.appmenu-sidebar .appmenu-system-button-logout:hover { background-color: #45475a; }
.appmenu-sidebar .appmenu-system-button-shutdown { background-color: #f38ba8; border-color: #f38ba8; color: #11111b; }
.appmenu-sidebar .appmenu-system-button-shutdown:hover { background-color: #eba0ac; }
.user-icon, .user-icon.user-avatar { border-radius: 99px; }
CSS
# O Colloid marca a linha selecionada das listas GTK3 (barra lateral do Nemo,
# seletor de arquivos) com um cinza quase igual ao fundo; aqui ela usa o acento
# cheio, como o próprio tema já faz no Thunar.
for css in "$themes/$theme"/gtk-3.0/gtk{,-dark}.css; do
    cat >>"$css" <<'CSS'

treeview.view:selected,
.csd treeview.view:selected,
.nemo-window .view:selected { background-color: #74c7ec; color: #11111b; }
CSS
done
echo "$versao" >"$stamp"
echo "$theme instalado em $themes/$theme"
