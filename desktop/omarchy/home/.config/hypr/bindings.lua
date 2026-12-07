-- Keep only your personal keybinding overrides here. Add new bindings with
-- o.bind or replace defaults with o.rebind.

-- See current bindings and descriptions:
--   omarchy menu keybindings --print

-- To disable every Omarchy default binding, set this in
-- ~/.config/hypr/hyprland.lua before require("default.hypr.omarchy"), then add
-- only the bindings you want below:
--   omarchy_default_bindings = false

-- To disable only the preinstalled app/webapp bindings, set this in the same
-- place in ~/.config/hypr/hyprland.lua:
--   omarchy_preinstalled_bindings = false

-- Add a new binding. xdg-terminal-exec opens the default terminal.
-- o.bind("SUPER + SHIFT + R", "SSH", "xdg-terminal-exec -e ssh your-server")

-- Change an existing binding. o.rebind takes the same arguments as o.bind.
-- This example replaces the default file manager with Flea.
-- o.rebind("SUPER + SHIFT + F", "File manager", { launch = "flea" })

-- Disable a default binding without replacing it.
-- hl.unbind("SUPER + SHIFT + B")

-- Logitech MX Keys examples:
-- o.bind("SUPER + H", nil, "voxtype record toggle")
-- o.bind("SUPER + PERIOD", nil, { panel = "omarchy.emojis" })

-- Atalhos pessoais, os mesmos das outras máquinas (tabela no README.md da raiz).
-- Já são iguais de fábrica: Meta+Enter (terminal), Meta+Q (fechar), Meta+1…0 e
-- Meta+Shift+1…0 (áreas), Print (captura). Meta+Espaço fica com o menu do
-- Omarchy (lançador). Meta+C, Meta+X e Meta+L ficam com o Omarchy (copiar,
-- recortar e layout da área); Claude, sair e bloquear não usam essas teclas aqui.
o.bind("SUPER + B", "Navegador", { omarchy = "browser" })
o.bind("SUPER + E", "Arquivos", { omarchy = "files" })
o.bind("SUPER + D", "Mostrar a área de trabalho", "~/.local/bin/dotfiles-show-desktop")

-- Meta+F ocupa a área toda mantendo a barra (era: tela cheia). A tela cheia de
-- verdade passa para Meta+Alt+F (era: largura total, que agora é o Meta+F).
o.rebind("SUPER + F", "Maximizar", hl.dsp.window.fullscreen({ mode = "maximized" }))
o.rebind("SUPER + ALT + F", "Tela cheia", hl.dsp.window.fullscreen({ mode = "fullscreen" }))

-- Meta+S captura a tela (era: alternar scratchpad, que passa para Meta+Shift+Alt+S).
o.rebind("SUPER + S", "Captura de tela", "omarchy-capture-screenshot")
o.bind("SUPER + SHIFT + ALT + S", "Alternar scratchpad", hl.dsp.workspace.toggle_special("scratchpad"))

-- Meta+Shift+S abre as configurações do Omarchy (era: Google Maps).
o.rebind("SUPER + SHIFT + S", "Configurações", { menu = "setup" })

-- Meta+I abre o Herdr no terminal (era: alternar idioma de entrada, que segue
-- em Meta+Shift+I no sentido inverso).
o.rebind("SUPER + I", "Herdr", { tui = "herdr", focus = true })
