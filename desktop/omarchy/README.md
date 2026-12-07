# Omarchy (Hyprland)

Parte de interface do Omarchy. Só vale no Omarchy: os arquivos de
`~/.config/hypr` carregam os defaults dele (`$OMARCHY_PATH/default/hypr`).

Tema, barra, menus e atalhos de fábrica ficam com a distro. Aqui entram só os
overrides pessoais, em `home/` (pacote Stow para `$HOME`):

| Arquivo | O que faz |
|---|---|
| `home/.config/hypr/input.lua` | US International só nos teclados Logitech (US ANSI); o do notebook segue o layout do sistema (`br`) |
| `home/.config/uwsm/env.d/20-dotfiles-para` | capturas em `~/Recursos/Imagens/Screenshots` e gravações em `~/Recursos/Vídeos/Screencasts` (vale no próximo login) |

`./install.sh desktop` faz os links, cria as pastas de captura, recarrega o
Hyprland e falha se `hyprctl configerrors` apontar erro.

## Trazer outro arquivo para o repositório

O Omarchy cria arquivos reais em `~/.config`. Para versionar um deles depois de
ajustar (por exemplo `bindings.lua`, `looknfeel.lua`, `autostart.lua` ou
`omarchy/shell.json`):

```sh
cp ~/.config/hypr/bindings.lua desktop/omarchy/home/.config/hypr/
./deploy.sh
```

O `pre-deploy.sh` guarda o arquivo real em
`~/.local/state/dotfiles/omarchy-original-<data>/` e o Stow põe o link no lugar.

Ficam de fora: `hypr/hyprland.lua` (é o ponto de entrada da distro) e
`hypr/monitors.lua` (é desta máquina; a escala e a resolução escolhidas no
painel ficam em `~/.local/state/omarchy/monitors/`).

Um comando do Omarchy que regrave um arquivo ligado (`omarchy refresh ...`)
pode trocar o link por um arquivo real; o `./install.sh verify` acusa
("sem link") e o `./deploy.sh` refaz.

## Teclados Logitech

Nas outras máquinas o keyd (`system/keyd`) remapeia as teclas por cima do
layout brasileiro. Aqui o Hyprland aplica `us` + `intl` direto no dispositivo:
é o US International completo, sem serviço de root nem link em `/etc`.
Só vale dentro da sessão gráfica (não no console nem na senha do disco).

Os nomes em `input.lua` são os do Bluetooth. Confira com o teclado conectado:

```sh
hyprctl devices | grep -A1 keyboard
```

Pelo receptor Bolt o nome é outro; acrescente-o à lista `us_intl`.
