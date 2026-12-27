# Conferências do Linux Mint (sourced por common/verify.sh; usa check).
echo "## Linux Mint"
check "JoPDF leitor de PDF padrão" bash -c 'dpkg -s jopdf >/dev/null && [[ $(xdg-mime query default application/pdf) == jopdf.desktop ]]'
check "Antigravity App" command -v antigravity-app
check "terminal do Mint (velocitty)" command -v velocitty
check "tailscaled ativo" systemctl is-active tailscaled
check "Tailscale com login (sudo tailscale up)" tailscale status
check "KDE Connect instalado e na bandeja ao iniciar" bash -c 'command -v kdeconnect-indicator && [[ -e $HOME/.config/autostart/dotfiles-kdeconnect-indicator.desktop ]]'
echo "## Docker"
check "docker compose" docker compose version
check "docker ativo" systemctl is-active docker
check "usuário nos grupos docker e kvm (vale após novo login)" bash -c 'g=$(id -nG "$USER"); grep -qw docker <<<"$g" && grep -qw kvm <<<"$g"'
check "Docker Sandboxes (sbx)" sbx version
check "/dev/kvm acessível" test -w /dev/kvm
if command -v nvidia-smi >/dev/null 2>&1 && nvidia-smi -L >/dev/null 2>&1; then
check "runtime nvidia no Docker" grep -q nvidia /etc/docker/daemon.json
fi
