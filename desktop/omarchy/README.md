# Omarchy (Hyprland)

Parte de interface do Omarchy. Só vale no Omarchy: os arquivos de
`~/.config/hypr` carregam os defaults dele (`$OMARCHY_PATH/default/hypr`).

Tema, barra, menus e atalhos de fábrica ficam com a distro. Aqui entram só os
overrides pessoais, em `home/` (pacote Stow para `$HOME`):

| Arquivo | O que faz |
|---|---|
| `home/.config/hypr/input.lua` | US International só nos teclados Logitech (US ANSI); o do notebook segue o layout do sistema (`br`) |
| `home/.config/uwsm/env.d/20-dotfiles-capturas` | capturas em `~/Pictures/Screenshots` e gravações em `~/Videos/Screencasts` (vale no próximo login) |
| `home/.config/uwsm/env.d/21-dotfiles-cursor` | cursor Future em toda sessão (`XCURSOR_THEME`); só o cursor, o tema e os ícones seguem os do Omarchy |
| `home/.config/kitty/dotfiles.conf` | cursor beam com rastro no kitty; entra por uma linha `include dotfiles.conf` no `kitty.conf` do Omarchy, que continua o da distro |
| `home/.config/fish/conf.d/omarchy.fish` | o que o pacote `omarchy-fish` não traz: editor e navegador do Omarchy, wrappers de conta dos agentes e as teclas padrão do fish no lugar das do vi |
| `home/.config/wireplumber/wireplumber.conf.d/hdmi-nomes.conf` | nomes das saídas de som dos dois Odyssey G5 no WirePlumber: "HDMI Monitor Central" (o que tem a caixa) e "HDMI Monitor Direito" |
| `home/.config/hypr/bindings.lua` | atalhos pessoais por cima dos de fábrica (tabela abaixo) |
| `home/.local/bin/dotfiles-show-desktop` | ação do Meta+D: esconde as janelas da área atual e, na segunda vez, traz de volta |

`./install.sh desktop` faz os links, cria as pastas de captura, instala e
aplica o cursor Future (`common/cursor.sh`), recarrega o Hyprland e falha se `hyprctl configerrors` apontar erro.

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

## Atalhos

Os mesmos das outras máquinas (tabela no `README.md` da raiz), menos Meta+C,
Meta+X e Meta+L, que aqui ficam com o Omarchy. Lista completa do que está
valendo: `omarchy menu keybindings --print`.

| Tecla | O que faz | De fábrica era |
|---|---|---|
| Meta+B | navegador padrão | livre (o de fábrica, Meta+Shift+B, continua) |
| Meta+E | arquivos (Folio) | livre (o de fábrica, Meta+Shift+F, continua) |
| Meta+D | mostrar a área de trabalho (`dotfiles-show-desktop`) | livre |
| Meta+F | maximizar, mantendo a barra | tela cheia |
| Meta+Alt+F | tela cheia | largura total (é o que o Meta+F faz agora) |
| Meta+S | captura de tela | alternar scratchpad |
| Meta+Shift+Alt+S | alternar scratchpad | livre |
| Meta+Shift+S | configurações (menu Setup do Omarchy) | Google Maps |
| Meta+I | Herdr no terminal | alternar idioma de entrada (Meta+Shift+I continua, no sentido inverso) |

Iguais de fábrica, sem override: Meta+Enter (terminal), Meta+Q (fechar),
Meta+1…0 (ir para a área), Meta+Shift+1…0 (mover a janela e seguir) e Print
(captura). Meta+Espaço abre o menu do Omarchy, que é o lançador daqui.

Ficam com o Omarchy: Meta+C e Meta+X (copiar e recortar universais) e Meta+L
(layout da área). Bloquear é Meta+Ctrl+L e a tela de sair é Meta+Esc.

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
