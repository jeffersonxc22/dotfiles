# Conferências do CachyOS (sourced por common/verify.sh; usa check).
echo "## CachyOS"
check "config do fish da distro instalada" test -r /usr/share/cachyos-fish-config/cachyos-config.fish
check "config.fish ainda carrega a config da distro" grep -q cachyos-fish-config "$HOME/.config/fish/config.fish"
for c in podman kitty xdg-terminal-exec claude-desktop; do check "cmd $c" command -v "$c"; done
check "kitty é o pacote da distro" pacman -Qq kitty
check "kitty é o único terminal instalado" sh -c '! pacman -Qq alacritty ptyxis 2>/dev/null | grep -q .'
check "xdg-terminal-exec aponta para o kitty" grep -qx kitty.desktop "$HOME/.config/xdg-terminals.list"
check "keyd é o pacote da distro" pacman -Qq keyd
check "tailscaled ativo" systemctl is-active tailscaled
check "Tailscale com login (sudo tailscale up)" tailscale status
