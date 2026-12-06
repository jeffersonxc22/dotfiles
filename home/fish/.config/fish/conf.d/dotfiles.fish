# Camada dos dotfiles por cima do fish da distro.
#
# No CachyOS o ~/.config/fish/config.fish só carrega
# /usr/share/cachyos-fish-config/cachyos-config.fish. Esse arquivo NÃO é
# gerenciado aqui: continua sendo o da distro e recebe as atualizações dela.
# O fish lê conf.d/ antes do config.fish, então:
#   - ambiente e PATH são definidos direto neste arquivo;
#   - o que precisa valer por último (aliases, prompt) é aplicado uma única
#     vez no primeiro prompt, depois que o config.fish da distro já rodou.
#
# Espelho de home/zsh/.config/zsh/.zshrc: mesmas variáveis, aliases e funções.
# As funções ficam em ../functions/, uma por arquivo.

# --- Ambiente ---------------------------------------------------------------
set -gx EDITOR nvim
set -gx SUDO_EDITOR nvim
set -gx BAT_THEME "Catppuccin Mocha"
set -q ENV_NAME; or set -gx ENV_NAME (path basename $HOME)

# --- PATH -------------------------------------------------------------------
# -g: vale só nesta sessão, sem gravar em fish_variables (estado fora do git).
fish_add_path -g ~/.opencode/bin /usr/local/go/bin ~/.local/bin

# Shims do mise: deixam as ferramentas disponíveis em `fish -c`, scripts e
# editores. No shell interativo quem assume é o `mise activate` abaixo.
#
# Vão no FIM do PATH (--path --append; fish_user_paths sempre entra na frente):
# a sessão gráfica herda o PATH do shell de login, e com os shims antes de
# /usr/bin os apps do sistema com `#!/usr/bin/env python3` (gnome-tweaks etc.)
# rodam no Python do mise, que não tem os módulos da distro (gi/PyGObject).
if not status is-interactive; and test -d ~/.local/share/mise/shims
    fish_add_path --path --append ~/.local/share/mise/shims
end

status is-interactive; or return

# --- ssh-agent (sobe se não houver socket) -----------------------------------
if not set -q SSH_AUTH_SOCK
    eval (ssh-agent -c) >/dev/null
    ssh-add ~/.ssh/id_ed25519 2>/dev/null
end

# --- Depois do config.fish da distro ------------------------------------------
function __dotfiles_late --on-event fish_prompt
    functions --erase __dotfiles_late

    # eza no lugar de ls (os aliases da distro listam tudo em formato longo).
    if command -q eza
        alias ls 'eza --icons'
        alias ll 'eza -la --icons'
        alias lt 'eza --tree --level=2 --icons'
    end
    command -q bat; and alias cat 'bat --paging=never'

    # Atalhos de configuração
    alias fishconfig '$EDITOR ~/.config/fish/conf.d/dotfiles.fish'
    alias nvimconfig '$EDITOR ~/.config/nvim'
    alias dotfiles 'cd ~/Áreas/dotfiles'

    command -q fzf; and fzf --fish | source # Ctrl-T, Ctrl-R, Alt-C
    command -q zoxide; and zoxide init fish | source
    command -q mise; and mise activate fish | source
    # Por último: o starship define fish_prompt e substitui o prompt da distro.
    command -q starship; and starship init fish | source
end
