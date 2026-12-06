# Conferências do COSMIC (sourced por common/verify.sh; usa check).
echo "## COSMIC / tema"
check "cmd cosmic-term" command -v cosmic-term
check "ícones Slot-Dark-Tray" test -f "$HOME/.local/share/icons/Slot-Dark-Tray/index.theme"
check "cursor Catppuccin Mocha Sapphire" test -f "$HOME/.local/share/icons/catppuccin-mocha-sapphire-cursors/index.theme"
check "tema Catppuccin do COSMIC baixado" test -f "${XDG_CACHE_HOME:-$HOME/.cache}/dotfiles/src/catppuccin-cosmic/themes/cosmic-settings/catppuccin-mocha-sapphire+round.ron"
check "desktop/cosmic/home com configuração (desktop/cosmic/README.md)" test -d "$repo/desktop/cosmic/home/.config/cosmic"
