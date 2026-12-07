# Camada dos dotfiles por cima do bash do Omarchy.
#
# O ~/.bashrc continua sendo o da distro (carrega $OMARCHY_PATH/default/bash/rc
# e recebe as atualizações dela); o distro/omarchy/install.sh só acrescenta a
# linha que carrega este arquivo. O rc do Omarchy já cuida de prompt (starship),
# mise, zoxide, fzf, eza, EDITOR e BAT_THEME: nada disso é repetido aqui.
#
# Espelho de home/fish e home/zsh: mesmo PATH, aliases e funções.

# --- PATH -------------------------------------------------------------------
for _d in "$HOME/.opencode/bin" /usr/local/go/bin; do
    [[ -d $_d && ":$PATH:" != *":$_d:"* ]] && PATH="$_d:$PATH"
done
unset _d
export PATH

[[ $- == *i* ]] || return 0

# --- ssh-agent (sobe se não houver socket) -----------------------------------
if [[ -z ${SSH_AUTH_SOCK:-} ]]; then
    eval "$(ssh-agent -s)" >/dev/null
    ssh-add ~/.ssh/id_ed25519 2>/dev/null
fi

# --- Aliases ----------------------------------------------------------------
# O repositório é achado pelo link deste arquivo: vale onde quer que ele esteja.
_dotfiles_repo="$(readlink -f "${BASH_SOURCE[0]}")"
_dotfiles_repo="${_dotfiles_repo%/home/bash/.config/bash/dotfiles.bash}"
# shellcheck disable=SC2139 # expandir agora é o que se quer
alias dotfiles="cd '$_dotfiles_repo'"
unset _dotfiles_repo
alias bashconfig='$EDITOR ~/.config/bash/dotfiles.bash'
alias nvimconfig='$EDITOR ~/.config/nvim'
command -v bat >/dev/null 2>&1 && alias cat='bat --paging=never'

# --- Funções ----------------------------------------------------------------
# Passa a usar SSH em todo clone do GitHub.
git-use-ssh() {
    git config --global url."git@github.com:".insteadOf "https://github.com/"
    echo "✅ Git configurado: agora o GitHub usará SSH por padrão!"
}

# Remove a regra que força SSH e volta ao HTTPS padrão.
git-use-https() {
    git config --global --unset url."git@github.com:".insteadOf
    echo "♻️  Git resetado: voltando ao padrão original (HTTPS)."
}

# Clona de uma vez os repos da Cometa que interessam.
clone_repos_cometa() {
    gh repo list cometagaming --limit 1000 --json name -q '.[].name' \
        | grep -E '(-sdk|cometa-reports-api|infra-modules-iac)' \
        | xargs -P 4 -I {} gh repo clone cometagaming/{}
}

# Docker com todas as GPUs NVIDIA (runtime nvidia). O install põe o usuário no
# grupo docker (docker sem sudo); o sudo fica só para a sessão que ainda não
# tem acesso ao socket (antes do reboot que aplica o grupo).
# Para manter o contêiner depois (sem --rm), use `docker run` diretamente.
docker-gpu() {
    if [[ -w /var/run/docker.sock ]]; then
        command docker run --rm --gpus all "$@"
    else
        sudo docker run --rm --gpus all "$@"
    fi
}
