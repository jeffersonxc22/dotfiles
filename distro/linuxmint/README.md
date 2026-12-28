# Linux Mint

Para o Linux Mint 27 (base Ubuntu 26.04) com Cinnamon. Rode `./install.sh` na raiz do
repositório, dentro da sessão gráfica. O repositório pode ficar em qualquer pasta (aqui, `~/dotfiles`).

## O que fica como o Mint entrega

- **Visual:** formas do Mint, com outras cores (item seguinte). Dos dotfiles vêm a fonte Inter 11, os
  atalhos, as 10 áreas de trabalho, o GMerry, o foco que segue o mouse, o cursor Future em tamanho
  20, o efeito de abrir e fechar e os cantos de 8 px iguais em todas as janelas
  (`desktop/cinnamon/linuxmint/` e a extensão Rounded Corners).
- **Tema e cor:** Catppuccin Mocha com destaque Sapphire, por `desktop/cinnamon/linuxmint/catppuccin.sh`,
  sem instalar programa. `aplicar` gera os temas Mint-Y-Dark-Mocha e Mint-Y-Mocha a partir dos
  instalados (rode de novo quando o Mint os atualizar) e a paleta do terminal. O papel de parede
  é o `common/wallpaper.jpg`, posto pelo `apply.sh`.
- **Ícones:** Reversal-Slot, montado por `desktop/cinnamon/linuxmint/icones.sh` (chamado pelo
  `catppuccin.sh`): os ícones do Reversal com as pastas do Slot Beauty Dark, baixados em
  `~/.local/share/icons` com commit e sha256 fixados. Sem rede, ficam os do Mint-Y-Mocha.
  Nas janelas só a cor muda: a barra e os botões, à direita, têm a forma do Mint-Y. `voltar`
  devolve o visual de antes, com a barra única.
- **Terminal:** `~/.local/bin/velocitty` abre o Velocitty do Mint com o botão de nova aba à direita.
- **Barras:** uma só por monitor, em cima: menu e janelas abertas, números das áreas no centro,
  bandeja e relógio no fim (`barras.py`, chamado pelo `catppuccin.sh`). Cada ícone da bandeja tem
  uma cor do Catppuccin; o destaque continua só no Sapphire.
- **Lançador:** Vicinae no `Super+Espaço` (`desktop/cinnamon/linuxmint/vicinae.sh`; `remover`
  desinstala). O menu do Cinnamon continua no `Super`.
- **Tela de login:** `desktop/cinnamon/linuxmint/login.sh` copia o papel de parede, a cor, a fonte, o cursor e a foto
  (`~/.face`) e fixa a escala normal. Rode de novo depois de trocar um deles.
- **Cursor:** `desktop/cinnamon/linuxmint/cursor.sh` (chamado pelo `apply.sh`) cuida da sessão, e o
  `login.sh`, do login, do root e do padrão do X. O Future só tem 24, 30, 36 e 48: em 20 o sistema usa o
  24, cujo desenho tem o tamanho do Bibata em 20. Flatpaks já enxergam o tema, sem override. Um snap só
  usa o cursor se o tema vier num snap de temas (o snapd não é instalado aqui).
- **Terminal:** Velocitty (sem kitty).
- **Pastas da home:** em português; o `common/home.sh` não roda. O código fica em
  `~/Projetos`: o GMerry (clonado pelo instalador), o `harness` e o vault do Hivemind (`~/Projetos/hivemind`),
  que são privados e você clona à mão.
- **Harness no Claude Code:** depois de clonar, rode `./common/harness.sh` (regras, skills,
  status line, settings e mods; pode repetir). O RTK é à parte: ver o `INSTALL.md` do harness.
- **Editor:** Zed (instalador oficial, em `~/.local`), padrão para texto, Markdown, JSON e
  scripts. O Antigravity entra como App (`.deb` oficial, atualiza pelo apt) e CLI (`agy`), sem a IDE.
- **Navegador padrão**, driver NVIDIA e Claude Code (instalação nativa em `~/.local/bin`).

Claude Desktop, Cursor e Orca são opcionais:
`EXTRAS="claude-desktop cursor orca" ./install.sh`

## Docker

São duas coisas separadas, dos mesmos repositórios oficiais:

| | Docker Engine | Docker Sandboxes (`sbx`) |
|---|---|---|
| Isolamento | contêiner (kernel do PC) | microVM com kernel e Docker próprios |
| Uso | projetos, Compose, CUDA | agentes de IA |
| GPU | sim: `docker-gpu <imagem>` | não configurada |
| Conta Docker | não precisa | `sbx login` |

```sh
docker-gpu ubuntu:24.04 nvidia-smi -L   # CUDA num contêiner
sbx run claude                          # Claude Code numa microVM, na pasta atual
```

O `sbx` tem passagem de GPU, mas experimental: a placa sai do sistema e vai inteira para
a microVM (VFIO), exige uma GPU que nada mais use e um pacote de driver montado à mão.
Aqui a RTX é usada pelo Docker Engine, então isso fica desligado.
Guia: <https://docs.docker.com/sandboxes-cli/configuration/gpu-passthrough/>.
A Docker não testa nem dá suporte ao `sbx` no Linux Mint, só no Ubuntu.

## Celular e outros aparelhos

- **KDE Connect:** celular ↔ PC (notificações, arquivos, controle). Instale o app no
  celular, na mesma rede, e pareie pelo ícone da bandeja.
- **Warpinator:** já vem no Mint; envia arquivos entre computadores.
- **Tailscale:** `sudo tailscale up` faz o login.

## Depois de instalar

1. Reinicie (zsh e grupos `docker` e `kvm`).
2. `sudo systemctl enable --now keyd`, `sudo tailscale up`, `sbx login`.
3. `./install.sh verify`.
