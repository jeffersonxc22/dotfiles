# Conferências do Omarchy (sourced por common/verify.sh; usa check).
echo "## Omarchy"
check "rc do bash da distro instalado" test -r /usr/share/omarchy/default/bash/rc
check "~/.bashrc ainda é o da distro (arquivo real, carrega o rc dela)" bash -c '[[ ! -L $HOME/.bashrc ]] && grep -q "default/bash/rc" "$HOME/.bashrc"'
check "~/.bashrc carrega home/bash" grep -qF '.config/bash/dotfiles.bash' "$HOME/.bashrc"
check "configs de nvim, kitty e starship são as da distro (sem link dos dotfiles)" bash -c '
    for f in "$HOME/.config/nvim/init.lua" "$HOME/.config/kitty/kitty.conf" "$HOME/.config/starship.toml"; do
        [[ -e $f && ! -L $f ]] || { echo "$f"; exit 1; }
    done'
check "shell de login continua o bash" bash -c '[[ $(getent passwd "$USER" | cut -d: -f7) == */bash ]]'
check "pacote omarchy-fish (fish configurado pela distro)" pacman -Qq omarchy-fish
check "kitty abre o fish" grep -qx 'shell /usr/bin/fish' "$HOME/.config/kitty/dotfiles.conf"
check "bash carrega sem erro" bash -ic 'exit'
check "fish com o ambiente do Omarchy (EDITOR, BAT_THEME)" fish -ic '[ "$EDITOR" = "omarchy-launch-editor --inline" ]; and [ "$BAT_THEME" = ansi ]'
check "fish: agentes pelos wrappers de conta do Omarchy" fish -ic 'emit fish_prompt; string match -q "*/omarchy/agent-accounts/bin/claude" (command -v claude)'
check "kitty é o terminal padrão" bash -c '[[ $(xdg-terminal-exec --print-id) == kitty.desktop ]]'
check "kitty.conf do Omarchy carrega o cursor dos dotfiles" grep -qxF 'include dotfiles.conf' "$HOME/.config/kitty/kitty.conf"
for c in kitty docker claude-desktop obsidian; do check "cmd $c" command -v "$c"; done
check "ZapZap (Flatpak)" flatpak info com.rtosta.zapzap
check "docker compose" docker compose version
check "docker.socket ativo" systemctl is-active docker.socket
check "usuário no grupo docker (docker sem sudo)" bash -c 'id -nG "$USER" | grep -qw docker'
check "docker sem sudo nesta sessão (vale depois de reiniciar)" test -w /var/run/docker.sock
if command -v nvidia-smi >/dev/null 2>&1; then
    check "runtime nvidia no Docker" grep -q nvidia /etc/docker/daemon.json
fi
check "Chrome instalado" bash -c 'command -v google-chrome-stable || command -v google-chrome'
check "navegador padrão não é o Firefox (fica o Chrome)" bash -c '[[ $(xdg-settings get default-web-browser) != *firefox* ]]'
check "keyd não instalado (teclados pelo Hyprland)" bash -c '! command -v keyd'
check "tailscaled ativo" systemctl is-active tailscaled
check "Tailscale com login (sudo tailscale up)" tailscale status
