# Ponto de entrada do zsh (Fedora e Pop!_OS), instalado em ~/.zshenv pelo Stow.
#
# O restante da configuração vive em ~/.config/zsh (padrão XDG). Este é o único
# arquivo que precisa ficar no $HOME porque é o primeiro que o zsh lê e define
# o ZDOTDIR.

export ZDOTDIR="${ZDOTDIR:-$HOME/.config/zsh}"

# O .zcompdump é gravado no cache (ver .zshrc). Desligar o compinit global
# evita rodar a inicialização duas vezes em distros que já a fazem no /etc/zshrc.
skip_global_compinit=1

# Shims do mise: deixam as ferramentas disponíveis em shells não interativos
# (`zsh -c`, scripts, editores). No shell interativo quem assume é o
# `mise activate zsh` do .zshrc.
#
# Vão no FIM do PATH: a sessão gráfica herda o PATH do shell de login, e com os
# shims antes de /usr/bin os apps do sistema com `#!/usr/bin/env python3`
# (gnome-tweaks etc.) rodam no Python do mise, que não tem os módulos da
# distro (gi/PyGObject).
if [[ -d $HOME/.local/share/mise/shims ]]; then
    case ":$PATH:" in
        *":$HOME/.local/share/mise/shims:"*) ;;
        *) export PATH="$PATH:$HOME/.local/share/mise/shims" ;;
    esac
fi

# Binários do usuário (hc do Herdr): o app do celular os chama por SSH não interativo.
case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) export PATH="$HOME/.local/bin:$PATH" ;;
esac
