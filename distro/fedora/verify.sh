# Conferências do Fedora (sourced por common/verify.sh; usa check e link_to).
echo "## Fedora"
check "cmd podman" command -v podman
check "cmd kitty" command -v kitty
check "kitty oficial" bash -c '[[ $(readlink -f "$(command -v kitty)") == "$HOME/.local/kitty.app/"* ]]'
