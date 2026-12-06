# Conferências do Pop!_OS (sourced por common/verify.sh; usa check).
echo "## Pop!_OS"
check "cmd claude-desktop" command -v claude-desktop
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
