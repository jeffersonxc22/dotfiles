#!/usr/bin/env bash
# Confere a instalação dos dotfiles e grava o resultado em
# bootstrap/verify.log (ignorado pelo git via **/*.log).
# Uso: ./bootstrap/verify.sh   (dentro da sessão gráfica)
# As conferências próprias de cada distro ficam em verify.<distro>.sh.
# shellcheck disable=SC1091
. /etc/os-release
repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
log="$repo/bootstrap/verify.log"
export PATH="$HOME/.local/bin:$PATH"
ok=0 fail=0
check() { # check <descrição> <comando...>
    local d="$1"; shift
    if out="$("$@" 2>&1)"; then echo "OK   $d"; ((ok++)); else echo "FAIL $d :: ${out//$'\n'/ | }"; ((fail++)); fi
}
link_to() { [[ -L $1 && $(readlink -f "$1") == "$repo"/* ]]; }
{
echo "# verify $(date -Is) — $PRETTY_NAME"
echo "## Binários"
for c in zsh fzf zoxide bat eza fd rg nvim git stow starship mise gh wl-copy; do
    check "cmd $c" command -v "$c"
done
check "cmd keyd" command -v keyd
check "keyd ativo e casando o MX Mechanical" bash -c 'systemctl is-active -q keyd && [[ -e /etc/keyd/logitech.conf ]]'
check "fzf >= 0.48 (fzf --zsh)" fzf --zsh
check "nvim versão" nvim --version
check "shell padrão é zsh" bash -c '[[ $(getent passwd "$USER" | cut -d: -f7) == */zsh ]]'
echo "## Stow"
for f in .zshenv .gitconfig .config/zsh/.zshrc .config/nvim/init.lua .config/starship.toml .config/mise/config.toml; do
    check "link ~/$f" link_to "$HOME/$f"
done
echo "## zsh"
check "zsh carrega sem erro" zsh -ic 'exit'
check "plugins carregados" zsh -ic '(( $+functions[_zsh_autosuggest_start] )) && (( $+functions[_zsh_highlight] )) && (( $+functions[fzf-tab-complete] ))'
check "BAT_THEME existe" zsh -ic 'bat --list-themes | grep -qx "$BAT_THEME"'
echo "## mise"
check "mise ls" mise ls
echo "## Fontes"
check "JetBrainsMono Nerd Font" bash -c 'fc-list | grep -q "JetBrainsMono Nerd Font"'
check "Inter" bash -c 'fc-list | grep -qi "Inter"'
echo "## Programas"
for c in firefox google-chrome slack claude; do check "cmd $c" command -v "$c"; done
for c in antigravity-ide agy cursor cursor-agent; do check "cmd $c" command -v "$c"; done
for t in text/plain text/markdown application/json application/x-shellscript; do
    check "Antigravity IDE padrão para $t" bash -c '[[ $(xdg-mime query default "$1") == antigravity-ide.desktop ]]' _ "$t"
done
check "Orca (pacote orca-ide)" bash -c 'rpm -q orca-ide 2>/dev/null || dpkg -s orca-ide 2>/dev/null'
check "Obsidian (Flatpak)" flatpak info md.obsidian.Obsidian
check "Firefox navegador padrão" bash -c '[[ $(xdg-settings get default-web-browser) == *firefox.desktop ]]'
# shellcheck disable=SC1090
[[ -r $repo/bootstrap/verify.$ID.sh ]] && source "$repo/bootstrap/verify.$ID.sh"
if command -v nvidia-smi >/dev/null 2>&1 && nvidia-smi -L >/dev/null 2>&1; then
echo "## NVIDIA em contêiner"
check "cmd nvidia-ctk" command -v nvidia-ctk
check "pacote nvidia-container-toolkit" bash -c 'rpm -q nvidia-container-toolkit 2>/dev/null || dpkg -s nvidia-container-toolkit' 
check "dispositivo CDI nvidia.com/gpu=all" bash -c 'nvidia-ctk cdi list | grep -q "nvidia.com/gpu=all"'
check "spec CDI /var/run/cdi/nvidia.yaml" test -s /var/run/cdi/nvidia.yaml
check "nvidia-cdi-refresh.path ativo" systemctl is-active nvidia-cdi-refresh.path
# Teste real: sobe um contêiner e roda o nvidia-smi dentro dele (baixa a imagem na primeira vez).
if command -v docker >/dev/null; then
    # sg: o grupo docker recém-criado só entra na sessão depois de novo login.
    check "contêiner Docker enxerga a GPU" timeout 300 sg docker -c 'docker run --rm --gpus all ubuntu:24.04 nvidia-smi -L'
else
    check "contêiner Podman enxerga a GPU" timeout 300 podman run --rm --device nvidia.com/gpu=all --security-opt=label=disable docker.io/library/ubuntu:24.04 nvidia-smi -L
fi
fi
echo "## Home PARA"
for d in Projetos Áreas Recursos Arquivados; do check "~/$d" test -d "$HOME/$d"; done
check "~/Desktop em Áreas" test -d "$HOME/Áreas/Desktop"
check "~/Público em Projetos" test -d "$HOME/Projetos/Público"
check "~/Documentos em Áreas" test -d "$HOME/Áreas/Documentos"
for d in Downloads Imagens Músicas Vídeos Modelos; do
    check "~/$d em Recursos" test -d "$HOME/Recursos/$d"
done
check "XDG_DESKTOP_DIR em Áreas" test "$(xdg-user-dir DESKTOP)" = "$HOME/Áreas/Desktop"
check "XDG_DOCUMENTS_DIR em Áreas" test "$(xdg-user-dir DOCUMENTS)" = "$HOME/Áreas/Documentos"
check "XDG_PROJECTS_DIR em Projetos" test "$(xdg-user-dir PROJECTS)" = "$HOME/Projetos"
check "XDG_PUBLICSHARE_DIR em Projetos" test "$(xdg-user-dir PUBLICSHARE)" = "$HOME/Projetos/Público"
for k in DOWNLOAD MUSIC PICTURES VIDEOS TEMPLATES; do
    check "XDG_${k}_DIR em Recursos" bash -c '[[ $(xdg-user-dir "$1") == "$HOME/Recursos/"* ]]' _ "$k"
done
for d in Desktop Documents Downloads Music Pictures Public Templates Videos \
    "Área de trabalho" "Área de Trabalho" Documentos Música Músicas Imagens Público Modelos Vídeos; do
    check "sem ~/$d" test ! -e "$HOME/$d"
done
echo "## Resumo: $ok OK, $fail FAIL"
} | tee "$log"
