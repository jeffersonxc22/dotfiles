#!/usr/bin/env bash
# Confere a instalação dos dotfiles e grava o resultado em
# common/verify.log (ignorado pelo git via **/*.log).
# Uso: ./install.sh verify   (dentro da sessão gráfica)
# Aqui fica só o que vale para qualquer máquina. O próprio de cada distro está
# em distro/<distro>/verify.sh e o de cada interface em desktop/<desktop>/verify.sh.
repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=env.sh
source "$repo/common/env.sh"
desktop="$(dotfiles_desktop)"
shell="$(dotfiles_shell)"
log="$repo/common/verify.log"
export PATH="$HOME/.local/bin:$PATH"
ok=0 fail=0
check() { # check <descrição> <comando...>
    local d="$1"; shift
    if out="$("$@" 2>&1)"; then echo "OK   $d"; ((ok++)); else echo "FAIL $d :: ${out//$'\n'/ | }"; ((fail++)); fi
}
link_to() { [[ -L $1 && $(readlink -f "$1") == "$repo"/* ]]; }
{
echo "# verify $(date -Is) — $PRETTY_NAME · desktop: $desktop · shell: $shell"
echo "## Binários"
for c in "$shell" fzf zoxide bat eza fd rg nvim git stow starship mise gh wl-copy; do
    check "cmd $c" command -v "$c"
done
# No Omarchy os teclados Logitech são tratados pelo Hyprland (desktop/omarchy), sem keyd.
if [[ $ID != omarchy ]]; then
check "cmd keyd" command -v keyd
check "keyd ativo e casando o MX Mechanical" bash -c 'systemctl is-active -q keyd && [[ -e /etc/keyd/logitech.conf ]]'
fi
check "fzf >= 0.48 (fzf --$shell)" fzf "--$shell"
check "nvim versão" nvim --version
check "shell padrão é $shell" bash -c '[[ $(getent passwd "$USER" | cut -d: -f7) == */$1 ]]' _ "$shell"
echo "## Stow"
all_linked() { # all_linked <dir do pacote>: todo arquivo do pacote é link para o repositório
    local f
    while IFS= read -r -d '' f; do
        link_to "$HOME/${f#"$1"/}" || { echo "sem link: ~/${f#"$1"/}"; return 1; }
    done < <(find "$1" -type f -print0)
}
while read -r pkg; do check "pacote home/$pkg" all_linked "$repo/home/$pkg"; done < <(home_packages)
[[ -d $repo/desktop/$desktop/home ]] && check "pacote desktop/$desktop/home" all_linked "$repo/desktop/$desktop/home"
echo "## Shell ($shell)"
if [[ $shell == fish ]]; then
    check "fish carrega sem erro" fish -ic 'exit'
    check "config.fish da distro preservado" bash -c '[[ ! -L $HOME/.config/fish/config.fish ]]'
    check "funções e aliases dos dotfiles" fish -ic 'emit fish_prompt; functions -q podman-gpu git-use-ssh dotfiles'
    check "prompt é o starship" fish -ic 'emit fish_prompt; functions fish_prompt | string match -q "*starship*"'
    check "BAT_THEME existe" fish -ic 'bat --list-themes | grep -qx "$BAT_THEME"'
elif [[ $shell == bash ]]; then
    check "bash carrega sem erro" bash -ic 'exit'
    check "funções e aliases dos dotfiles" bash -ic 'declare -F docker-gpu git-use-ssh clone_repos_cometa >/dev/null && alias dotfiles >/dev/null'
    check "prompt é o starship" bash -ic '[[ ${PROMPT_COMMAND[*]} == *starship* ]]'
else
    check "zsh carrega sem erro" zsh -ic 'exit'
    check "plugins carregados" zsh -ic '(( $+functions[_zsh_autosuggest_start] )) && (( $+functions[_zsh_highlight] )) && (( $+functions[fzf-tab-complete] ))'
    check "BAT_THEME existe" zsh -ic 'bat --list-themes | grep -qx "$BAT_THEME"'
    check "função podman-gpu" zsh -ic '(( $+functions[podman-gpu] ))'
fi
echo "## mise"
check "mise ls" mise ls
echo "## Fontes"
check "JetBrainsMono Nerd Font" bash -c 'fc-list | grep -q "JetBrainsMono Nerd Font"'
check "Inter" bash -c 'fc-list | grep -qi "Inter"'
echo "## Programas"
check "cmd claude" command -v claude
# No Omarchy o navegador é o Chrome da distro, sem Firefox (distro/omarchy/verify.sh).
[[ $ID == omarchy ]] || check "cmd firefox" command -v firefox
# No CachyOS o único navegador é o Firefox.
[[ $ID == cachyos ]] || check "cmd google-chrome" bash -c 'command -v google-chrome || command -v google-chrome-stable'
check "Slack" bash -c 'command -v slack || flatpak info com.slack.Slack'
for c in antigravity-ide agy cursor cursor-agent; do check "cmd $c" command -v "$c"; done
for t in text/plain text/markdown application/json application/x-shellscript; do
    check "Antigravity IDE padrão para $t" bash -c '[[ $(xdg-mime query default "$1") == antigravity-ide.desktop ]]' _ "$t"
done
[[ $ID == cachyos || $ID == omarchy ]] || check "Orca (pacote orca-ide)" bash -c 'rpm -q orca-ide 2>/dev/null || dpkg -s orca-ide 2>/dev/null'
# No Omarchy o Obsidian é o pacote da distro e o navegador padrão é o Chrome.
if [[ $ID != omarchy ]]; then
check "Obsidian (Flatpak)" flatpak info md.obsidian.Obsidian
check "Firefox navegador padrão" bash -c '[[ $(xdg-settings get default-web-browser) == *firefox.desktop ]]'
fi
# shellcheck disable=SC1090
[[ -r $repo/distro/$ID/verify.sh ]] && source "$repo/distro/$ID/verify.sh"
# shellcheck disable=SC1090
[[ -r $repo/desktop/$desktop/verify.sh ]] && source "$repo/desktop/$desktop/verify.sh"
if command -v nvidia-smi >/dev/null 2>&1 && nvidia-smi -L >/dev/null 2>&1; then
echo "## NVIDIA em contêiner"
check "cmd nvidia-ctk" command -v nvidia-ctk
check "pacote nvidia-container-toolkit" bash -c 'rpm -q nvidia-container-toolkit 2>/dev/null || dpkg -s nvidia-container-toolkit 2>/dev/null || pacman -Qq nvidia-container-toolkit'
check "dispositivo CDI nvidia.com/gpu=all" bash -c 'nvidia-ctk cdi list | grep -q "nvidia.com/gpu=all"'
check "spec CDI /var/run/cdi/nvidia.yaml" test -s /var/run/cdi/nvidia.yaml
check "nvidia-cdi-refresh.path ativo" systemctl is-active nvidia-cdi-refresh.path
# Teste real: sobe um contêiner e roda o nvidia-smi dentro dele (baixa a imagem na primeira vez).
if command -v docker >/dev/null; then
    # Sem acesso ao socket nesta sessão (usuário recém-adicionado ao grupo
    # docker, que só entra na sessão depois de novo login ou reboot): sg quando
    # já está no grupo; sudo quando não está.
    docker_gpu_test() {
        local run='docker run --rm --gpus all ubuntu:24.04 nvidia-smi -L'
        if [[ -w /var/run/docker.sock ]]; then $run
        elif id -nG "$USER" | grep -qw docker && command -v sg >/dev/null; then sg docker -c "$run"
        else sudo $run
        fi
    }
    check "contêiner Docker enxerga a GPU" docker_gpu_test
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
for d in Desktop Documents Downloads Music Pictures Projects Public Templates Videos \
    "Área de trabalho" "Área de Trabalho" Documentos Música Músicas Imagens Público Modelos Vídeos; do
    check "sem ~/$d" test ! -e "$HOME/$d"
done
echo "## Resumo: $ok OK, $fail FAIL"
} | tee "$log"
