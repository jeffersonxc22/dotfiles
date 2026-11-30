# Conferências do Pop!_OS / COSMIC (sourced por verify.sh; usa check).
echo "## COSMIC / tema"
check "cmd cosmic-term" command -v cosmic-term
check "ícones Slot-Dark-Tray" test -f "$HOME/.local/share/icons/Slot-Dark-Tray/index.theme"
check "cursor Catppuccin Mocha Sapphire" test -f "$HOME/.local/share/icons/catppuccin-mocha-sapphire-cursors/index.theme"
check "tema Catppuccin do COSMIC baixado" test -f "${XDG_CACHE_HOME:-$HOME/.cache}/dotfiles/src/catppuccin-cosmic/themes/cosmic-settings/catppuccin-mocha-sapphire+round.ron"
check "pacote cosmic/ com configuração (cosmic/README.md)" test -d "$repo/cosmic/.config/cosmic"
check "cmd claude-desktop" command -v claude-desktop
for c in antigravity-ide agy cursor cursor-agent; do check "cmd $c" command -v "$c"; done
check "Antigravity IDE editor de texto padrão" bash -c '[[ $(xdg-mime query default text/plain) == antigravity-ide.desktop ]]'
check "cmd jopdf" bash -c 'dpkg -s jopdf >/dev/null'
check "JoPDF leitor de PDF padrão" bash -c '[[ $(xdg-mime query default application/pdf) == jopdf.desktop ]]'
echo "## Docker"
check "cmd docker" command -v docker
check "docker compose" docker compose version
check "docker ativo" systemctl is-active docker
check "usuário no grupo docker (vale após novo login)" bash -c 'id -nG "$USER" | grep -qw docker'
if command -v nvidia-smi >/dev/null 2>&1 && nvidia-smi -L >/dev/null 2>&1; then
check "runtime nvidia no Docker" grep -q nvidia /etc/docker/daemon.json
fi
