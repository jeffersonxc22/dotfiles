-- Gerenciado pelos dotfiles (desktop/omarchy/home). Só overrides pessoais:
-- os defaults do Omarchy ficam em $OMARCHY_PATH/default/hypr/input.lua e o
-- modelo comentado de fábrica em $OMARCHY_PATH/config/hypr/input.lua.

-- Teclados Logitech com layout físico US ANSI: US International só neles.
-- O teclado do notebook (ABNT2) segue o layout do sistema (br), definido na
-- instalação. Substitui o keyd das outras máquinas (system/keyd), que só
-- aproxima o US International por cima do layout brasileiro.
--
-- Com o idioma pt_BR, ' + c dá ç; AltGr + vírgula também.
-- O nome é o que aparece em `hyprctl devices` com o teclado conectado; um nome
-- que não existe é ignorado. Pelo receptor Bolt o nome é outro: acrescente aqui.
local us_intl = {
  "mx-mchncl-m-keyboard", -- MX Mechanical Mini (Bluetooth)
  "mx-keys-mini-keyboard", -- MX Keys Mini (Bluetooth)
}

for _, name in ipairs(us_intl) do
  hl.device({ name = name, kb_layout = "us", kb_variant = "intl" })
end
