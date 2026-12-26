# Gerenciado pelos dotfiles (desktop/omarchy/home). Só vale no Omarchy.
#
# A configuração de fish da distro é o pacote omarchy-fish (em
# /usr/share/fish/vendor_*.d): tema do bat, man com bat, mise, zoxide, starship,
# fzf e os aliases e funções do Omarchy. Aqui fica só o que ele não traz.
# O fish é o shell que o kitty abre (kitty/dotfiles.conf); o shell de login
# continua o bash. O `omarchy-setup-fish` do pacote não é usado: ele troca o
# ~/.bashrc inteiro por um modelo que perde a linha dos dotfiles.
#
# Carrega depois do dotfiles.fish e do init.fish do pacote (ordem alfabética).
set -q OMARCHY_PATH; or set -gx OMARCHY_PATH /usr/share/omarchy

# O dotfiles.fish fixa nvim e Catppuccin para as outras máquinas; aqui o editor
# e o tema do bat seguem o Omarchy, como no bash dele.
set -gx EDITOR 'omarchy-launch-editor --inline'
set -gx SUDO_EDITOR $EDITOR
set -q BROWSER; or set -gx BROWSER omarchy-launch-browser
set -gx BAT_THEME ansi

# O pacote liga as teclas do vi; aqui ficam as padrão do fish, como nas outras
# máquinas. No primeiro prompt, para valer depois do init.fish do pacote.
function __omarchy_default_keys --on-event fish_prompt
    functions --erase __omarchy_default_keys
    set -g fish_key_bindings fish_default_key_bindings
end

# Os agentes (claude etc.) passam pelos wrappers de conta do Omarchy, que têm
# de vir antes de tudo no PATH. O mise reescreve o PATH a cada prompt, então a
# ordem é refeita depois dele, como o bash do Omarchy faz.
function __omarchy_agent_accounts_path --on-event fish_prompt
    set -l dir ~/.local/state/omarchy/agent-accounts/bin
    test -d $dir; or return
    test "$PATH[1]" = $dir; and return
    set -l rest
    for p in $PATH
        test $p = $dir; or set -a rest $p
    end
    set -gx PATH $dir $rest
end
__omarchy_agent_accounts_path
