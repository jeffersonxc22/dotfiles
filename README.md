# Dotfiles — CachyOS, Omarchy, Fedora e Pop!_OS · GNOME, Cinnamon, Hyprland, KDE e COSMIC

Configuração para quatro máquinas. A principal é o CachyOS com GNOME; Omarchy
(Hyprland), Fedora com KDE Plasma 6 e Pop!_OS com COSMIC continuam mantidos.

O repositório é separado em três camadas independentes:

- **comum**: vale para qualquer máquina (Neovim, Starship, mise, git, fontes, keyd, ícones, cursor, pastas da home);
- **distro**: como instalar naquela distro (gerenciador de pacotes, drivers, repositórios, shell);
- **desktop**: tema, atalhos e áreas de trabalho daquela interface, em qualquer distro.

Distro e desktop não se conhecem: `desktop/gnome` serve a um GNOME em qualquer
distro e `distro/fedora` serve a um Fedora com qualquer desktop. O `./install.sh`
detecta os dois (`/etc/os-release` e `XDG_CURRENT_DESKTOP`) e roda um depois do outro.

A exceção é o Omarchy, que é distro e interface de uma vez: `distro/omarchy` e
`desktop/omarchy` só valem juntos (o `~/.config/hypr` dele carrega os defaults
do próprio Omarchy). Ele usa `common/` e as duas pastas dele, nada de `distro/cachyos`.

## Estrutura

| Pasta | Camada | Conteúdo |
|---|---|---|
| `home/` | comum | pacotes GNU Stow para `$HOME`: `nvim starship git mise fontconfig kitty zsh fish bash` |
| `system/keyd/` | comum | pacote Stow para `/etc` (teclados Logitech; ver `system/keyd/README.md`); não usado no Omarchy |
| `common/` | comum | `env.sh` (detecta distro, desktop e shell), `common.sh` e `lib.sh` (funções), `ui.sh`, `packages.txt`, `keyd.sh`, `home.sh`, `theme-assets.sh` (ícones Slot e cursor Catppuccin), `nvidia-container-toolkit.sh`, `zsh-plugins.sh`, `verify.sh`, `wallpaper.jpg` |
| `distro/cachyos/` | distro | `install.sh`, `packages.txt`, `verify.sh` |
| `distro/omarchy/` | distro | `install.sh`, `packages.txt`, `verify.sh` |
| `distro/fedora/` | distro | `install.sh`, `packages.txt`, `drivers.sh`, `kitty-official.sh`, `upgrade.sh`, `verify.sh` |
| `distro/pop/` | distro | `install.sh`, `packages.txt`, `verify.sh` |
| `distro/linuxmint/` | distro | `install.sh`, `packages.txt`, `verify.sh`; Linux Mint com Cinnamon, ver `distro/linuxmint/README.md` |
| `desktop/gnome/` | desktop | `install.sh`, `apply.sh` (gsettings), `gsconnect.sh`, `verify.sh`; ver `desktop/gnome/README.md` |
| `desktop/cinnamon/` | desktop | `install.sh`, `apply.sh` (gsettings em `org.cinnamon.*`), `verify.sh`; ver `desktop/cinnamon/README.md` |
| `desktop/omarchy/` | desktop | `install.sh`, `pre-deploy.sh`, `verify.sh` e `home/` (pacote Stow com os overrides de `~/.config/hypr` e `~/.config/uwsm`); ver `desktop/omarchy/README.md` |
| `desktop/kde/` | desktop | `install.sh`, `prereqs.sh`, `theme.sh`, `apply.sh`, `monitors.sh`, `theme.d/` (GTK, kitty, Flatpak e login seguindo o KDE); ver `desktop/kde/README.md` |
| `desktop/cosmic/` | desktop | `install.sh`, `verify.sh` e, depois do primeiro ajuste, `home/` (pacote Stow de `~/.config/cosmic`); ver `desktop/cosmic/README.md` |
| `docs/relatorios/` | — | relatórios de design e revisão (não entram na instalação) |

Onde cada coisa entra:

- **Pacote com o mesmo nome em todas as distros** → `common/packages.txt`.
- **Pacote só de uma distro** (ou com nome diferente nela) → `distro/<distro>/packages.txt`.
- **Pacote que só um desktop precisa** → `desktop/<desktop>/packages.<distro>.txt`.
- **Arquivo de configuração em `$HOME`** → novo pacote em `home/` e o nome em `home_packages` (`common/env.sh`).
- **Arquivo de `$HOME` que só existe num desktop** → `desktop/<desktop>/home/`.

| | CachyOS | Fedora | Pop!_OS |
|---|---|---|---|
| Desktop usado | GNOME e Cinnamon | KDE Plasma 6 (Layan, Krohnkite) | COSMIC (Catppuccin oficial) |
| Shell | fish (o da distro, com os dotfiles por cima) | zsh | zsh |
| Prompt | Starship | Starship | Starship |
| Terminal | kitty (pacman) | kitty oficial | COSMIC Terminal |
| Driver NVIDIA | já vem da distro | `drivers.sh` (akmod, RPM Fusion) | já vem na ISO |
| Pacotes | pacman | dnf, COPR | apt, repositórios oficiais |
| Contêineres | Podman + NVIDIA via CDI (`podman-gpu`) | Podman + NVIDIA via CDI (`podman-gpu`) | Docker oficial + runtime NVIDIA |
| starship, mise, keyd | pacotes da distro | instalador oficial, COPR, compilado | instalador oficial, apt oficial, compilado |
| Navegadores | só Firefox (padrão) | Firefox (padrão), Chrome (.rpm) | Firefox (padrão), Chrome (.deb) |
| Editores | Antigravity IDE e `agy`; Cursor (`cursor-bin`) e `cursor-agent` | os mesmos; Cursor pelo dnf oficial | os mesmos; Cursor pelo apt oficial |
| Claude | Claude Code e Claude Desktop (repositório do CachyOS) | Claude Code (dnf oficial) | Claude Code e Claude Desktop (apt oficial) |
| Slack | Flatpak | `.rpm` oficial | `.deb` oficial |
| Orca | sem pacote: não instalado | `.rpm` das releases | `.deb` das releases |
| Obsidian | Flatpak do Flathub | o mesmo | o mesmo |

## Instalação

```sh
git clone https://github.com/jeffersonxc22/dotfiles.git ~/Work/dotfiles && cd ~/Work/dotfiles
./install.sh
```

Rode dentro da sessão gráfica, como usuário normal (o sudo é pedido quando
precisa). Tudo é idempotente: rodar de novo só completa o que faltou.

| Comando | O que roda |
|---|---|
| `./install.sh` | distro, depois desktop, depois conferência |
| `./install.sh distro` | só `distro/<distro>/install.sh` |
| `./install.sh desktop` | só `desktop/<desktop>/install.sh` |
| `./install.sh verify` | só `common/verify.sh` (resultado em `common/verify.log`) |
| `./deploy.sh` | só os links do Stow (`home/` e, se existir, `desktop/<desktop>/home`) |

Se algo falhar, o script mostra a etapa e o código de erro; corrija e rode de
novo. Conflito no stow significa que já existe um arquivo real no lugar do
link: faça backup, remova e rode de novo (o deploy não usa `--adopt`).

### CachyOS

O CachyOS já entrega kernel, driver NVIDIA, mirrors, snapper e o fish
configurado. Nada disso é tocado:

- **fish:** o `~/.config/fish/config.fish` continua sendo o da distro (só faz
  `source` de `/usr/share/cachyos-fish-config/cachyos-config.fish`) e não é
  gerenciado pelo Stow. Os dotfiles entram ao lado, em
  `~/.config/fish/conf.d/dotfiles.fish` e `~/.config/fish/functions/`. Como o
  fish lê `conf.d/` antes do `config.fish`, os aliases (`ls`, `ll`, `lt`, `cat`)
  e o Starship são aplicados no primeiro prompt, para valer por cima dos da distro.
  Os demais aliases do CachyOS (`update`, `cleanup`, `mirror`, `..`) e o
  fastfetch na abertura continuam.
- **GNOME:** os padrões da distro ficam no dconf de sistema; o
  `desktop/gnome/apply.sh` só escreve no dconf do usuário.

`distro/cachyos/install.sh`, 10 etapas: atualização (`pacman -Syu`), pacotes,
NVIDIA Container Toolkit com CDI, conferência do fish e tema do bat, Stow,
`mise install`, programas, keyd (pacote da distro), pastas da home e Tailscale (serviço
e regra do `ufw`; o login, `sudo tailscale up`, é manual).
Depois `desktop/gnome/install.sh`, 5 etapas: pacotes do desktop, ícones e
cursor, `apply.sh`, extensões do Shell (com gaps e tiling) e GSConnect
(celular ↔ PC; ver `desktop/gnome/README.md`).

Ainda não rodado de ponta a ponta: os nomes de pacote foram conferidos no
pacman, as chaves do gsettings no GNOME 51 e a configuração do fish foi
testada isoladamente.

### Omarchy

O Omarchy já entrega kernel, driver NVIDIA, Hyprland, bash configurado, Neovim,
kitty, starship, Chrome e Obsidian. Nada disso é tocado:

- **nvim, kitty e starship:** ficam os da distro, que gera as cores deles a
  partir do tema ativo. Os pacotes `home/nvim`, `home/kitty` e `home/starship`
  não são ligados aqui (`home_packages` em `common/env.sh`): só `git`, `mise`,
  `fontconfig` e `bash`.
- **fish:** é o shell que o kitty abre. A configuração é a da distro, pelo
  pacote `omarchy-fish` (aliases e funções do Omarchy, fzf, mise, starship),
  com `home/fish` por cima e o que falta em
  `desktop/omarchy/home/.config/fish/conf.d/omarchy.fish`. O shell de login
  continua o bash: a sessão e os scripts do Omarchy dependem dele. O
  `omarchy-setup-fish` do pacote não é usado, porque troca o `~/.bashrc`.
- **bash:** o `~/.bashrc` continua sendo o da distro e só ganha uma linha que
  carrega `~/.config/bash/dotfiles.bash` (`home/bash`), com o PATH, o
  `ssh-agent`, os aliases e as funções que as outras máquinas têm no fish e no zsh.
- **Terminal:** o kitty no lugar do foot de fábrica, com a configuração que o
  Omarchy entrega para ele (fonte, cores do tema, atalhos). O `kitty.conf` só
  ganha uma linha que carrega o cursor beam com rastro
  (`desktop/omarchy/home/.config/kitty/dotfiles.conf`).
- **Navegador:** o padrão é o Chrome da distro; o Firefox não é instalado.
- **Contêineres:** o Docker da distro, com o runtime `nvidia` para a GPU; o
  Podman não é usado. O Docker roda sem sudo: o `install.sh` põe o usuário no
  grupo `docker` (o mesmo que `omarchy setup security sudoless docker`), o que
  vale depois de reiniciar. O grupo equivale a root sem senha, e por isso o
  Omarchy o deixa desligado de fábrica; para desfazer:
  `omarchy-remove-security-sudoless-docker`.
- **Atalhos:** os de fábrica do Omarchy mais os pessoais da tabela de atalhos
  abaixo, em `desktop/omarchy/home/.config/hypr/bindings.lua`; Meta+C, Meta+X e
  Meta+L ficam com o Omarchy (detalhes em `desktop/omarchy/README.md`).
- **Teclados Logitech:** layout por dispositivo no Hyprland
  (`desktop/omarchy/home/.config/hypr/input.lua`), sem keyd.
- **Atualização:** pelo `omarchy update` (snapshot e migrações); o instalador
  não roda `pacman -Syu`.
- **Home:** pastas padrão em inglês na raiz e código em `~/Work`; `~/Work/tries`
  (comando `try`) e `~/Games/vibes` (Game Vibes) têm o caminho fixo no Omarchy.

`distro/omarchy/install.sh`, 8 etapas: pacotes, NVIDIA Container Toolkit com
o runtime do Docker, linha do bash, Stow, `mise install`, programas (Slack, Claude Desktop e
Cursor pelo pacman; Antigravity pelo instalador; ZapZap pelo Flatpak do Flathub), pastas da home e Tailscale.
Depois `desktop/omarchy/install.sh`, 3 etapas: links dos overrides, pastas de
captura e conferência do Hyprland (ver `desktop/omarchy/README.md`).

### Fedora

- Instale o **Fedora KDE Plasma Desktop** e faça o primeiro login.
- Com GPU NVIDIA, **desative o Secure Boot** ou planeje assinar o módulo: com
  ele ativo, o driver é pulado.
- `sudo dnf install -y git` antes de clonar.

`distro/fedora/install.sh`, 14 etapas:

| # | Etapa | Detalhe |
|---|---|---|
| 1 | dnf paralelo | `max_parallel_downloads=20` |
| 2 | Atualização | `dnf upgrade --refresh` |
| 3 | Sistema | RPM Fusion, openh264, ffmpeg completo, `@multimedia`, vídeo Intel, `akmod-nvidia` (open) com confirmação |
| 4 | Pacotes | `common/packages.txt` + `distro/fedora/packages.txt` e a JetBrainsMono Nerd Font |
| 5 | NVIDIA/Podman | NVIDIA Container Toolkit pelo repositório oficial e CDI; só com GPU e driver NVIDIA |
| 6 | mise e starship | mise pelo COPR oficial `jdxcode/mise`; starship pelo instalador oficial |
| 7 | Shell | zsh como shell padrão |
| 8 | Plugins zsh | autosuggestions, syntax-highlighting, fzf-tab, completions e tema do bat |
| 9 | Dotfiles | `./deploy.sh` |
| 10 | Ferramentas | `mise install` |
| 11 | Terminal | kitty oficial como terminal padrão |
| 12 | Programas | Firefox padrão, Chrome, Slack, Claude Code, Antigravity IDE e CLI, Cursor e Cursor CLI, Obsidian, Orca |
| 13 | Teclado | keyd (teclados Logitech) |
| 14 | Pastas da home | pastas padrão em inglês e código em `~/Work` |

Depois `desktop/kde/install.sh`, 5 etapas: pacotes do KDE, kitty seguindo as
cores do KDE, tema (Layan + Catppuccin Mocha Sapphire, ícones, cursor, GTK,
Flatpak, papel de parede), tela de login, e Plasma (10 áreas de trabalho,
Krohnkite, atalhos do KWin, efeitos, painel e monitores).

Depois de terminar:
1. **Reinicie**: vale o zsh, o kernel novo e, se instalado, o driver NVIDIA
   (espere `modinfo -F version nvidia` mostrar a versão antes).
2. Confira `common/verify.log`: o ideal é 0 FAIL.
3. Ative o keyd (o install só cria o link, de propósito): `sudo systemctl enable --now keyd`.
4. Coloque o vault do Hivemind em `~/Work/IA/hivemind`.
5. Para atualizar o kitty: `./distro/fedora/kitty-official.sh`.

### Pop!_OS

Instale pela ISO **NVIDIA** (o driver já vem pronto) e `sudo apt install -y git`.

`distro/pop/install.sh`, 12 etapas: atualização, pacotes (com os atalhos `bat`
e `fd` para `batcat` e `fdfind`), Docker com NVIDIA Container Toolkit, mise e
starship, zsh, fonte, Stow, `mise install`, programas, editores, keyd e pastas da home.
Depois `desktop/cosmic/install.sh`, 2 etapas: pacotes do desktop e tema; no fim
ele lista o que aplicar uma vez pela tela de Configurações (ver
`desktop/cosmic/README.md`).

Ainda não validado numa instalação real.

### Atualizando uma máquina já instalada (depois da reorganização em camadas)

Os pacotes Stow saíram da raiz para `home/`, e os scripts mudaram de pasta.
Numa máquina instalada antes disso, depois do `git pull`:

1. `./deploy.sh`: remove os links quebrados dos caminhos antigos e recria.
2. `./common/keyd.sh`: refaz o link de `/etc/keyd/logitech.conf`.
3. No KDE: `./desktop/kde/theme.d/install-watch.sh` e
   `./desktop/kde/install-monitors.sh`, porque as units de usuário guardam o
   caminho antigo dos scripts.

## Tema fora do KDE

O Neovim usa Catppuccin e tenta acompanhar as cores de `kdeglobals`; o kitty
recebe as cores do KDE por um serviço de usuário. Fora do KDE não há
`kdeglobals`, e os dois ficam em Catppuccin Mocha + Sapphire fixo. O prompt é o preset `gruvbox-rainbow` do starship.
Aplicativos Flatpak e libadwaita podem não respeitar todos os aspectos do tema.

## Atalhos (mesmas teclas em todos os desktops)

No Plasma quem aplica é `desktop/kde/apply.sh` (e `desktop/kde/claude-shortcuts.sh`); no
GNOME, `desktop/gnome/apply.sh`; no Cinnamon, `desktop/cinnamon/apply.sh`, com as mesmas
teclas da coluna GNOME salvo o que está em `desktop/cinnamon/README.md`. No COSMIC os atalhos ficam em
`~/.config/cosmic/com.system76.CosmicSettings.Shortcuts/v1/custom`, ajustados
uma vez em Configurações → Teclado → Atalhos e depois guardados em `desktop/cosmic/home/`.
"Padrão" = já vem assim no COSMIC; "remapear" = trocar o padrão pela ação indicada.

| Tecla | O que faz | Plasma | COSMIC | GNOME |
|---|---|---|---|---|
| Meta+1…9 | ir para a área de trabalho | KWin | padrão | `apply.sh` (o padrão abre apps da dock) |
| Meta+0 | ir para a área 10 | KWin | remapear: `Workspace(0)` (padrão é "última área") | `apply.sh` |
| Meta+Shift+1…9 | mover a janela e seguir | script `workspace-move-follow` | padrão (`MoveToWorkspace`) | `apply.sh`; move mas **não segue** a janela |
| Meta+Shift+0 | mover para a área 10 e seguir | script `workspace-move-follow` | remapear: `MoveToWorkspace(0)` | `apply.sh`; move mas não segue |
| Meta | lançador | KRunner | padrão (Lançador) | padrão (visão geral) |
| Meta+Espaço | lançador | KRunner | remapear: `System(Launcher)` (padrão troca o layout de teclado) | `apply.sh`: visão geral (padrão troca o layout de teclado) |
| Meta+Q, Alt+F4 | fechar a janela | KWin | padrão | `apply.sh` |
| Meta+Enter | terminal | kitty | remapear: `System(Terminal)` (padrão é Meta+T) | `apply.sh`: kitty |
| Meta+B | navegador | Firefox | padrão (navegador padrão = Firefox) | `apply.sh`: navegador padrão |
| Meta+F | janela ocupa a área toda, mantendo os gaps (não é tela cheia) | Monocle do Krohnkite | remapear: `Maximize` (padrão abre Arquivos; Maximizar vem em Meta+M) | com o tiling ligado, alterna o Monocle do grupo (GMerry, também no Cinnamon); desligado, maximizar nativo com o gap do GMerry |
| Meta+T | liga e desliga o tiling | sem equivalente configurado | não usar: Meta+T é o terminal padrão de lá | GMerry (atalho próprio, nas preferências dele); no Cinnamon, fixo e com aviso na tela |
| Meta+Esquerda/Direita | troca a janela de lugar | não configurado aqui | não configurado aqui | GMerry, com o tiling ligado, também no Cinnamon; desligado, metade de tela |
| Meta+E | arquivos | Dolphin (padrão do KDE) | remapear: `System(HomeFolder)` | `apply.sh`: Arquivos |
| Meta+D | minimizar as janelas da área atual | KWin | sem equivalente confirmado | `apply.sh`: mostrar a área de trabalho |
| Meta+I | Herdr | unit `shortcut-herdr` | atalho personalizado: `herdr-app` | `apply.sh`: `herdr-app`, se instalado |
| Meta+C | Claude | `claude-shortcuts.sh` | atalho personalizado: `claude-desktop` | `apply.sh`: `claude-desktop` |
| Meta+S, Print | captura de tela | Spectacle | Print é padrão; Meta+S remapear: `System(Screenshot)` (padrão empilha janelas) | `apply.sh` (padrão de Meta+S são as configurações rápidas) |
| Meta+Shift+S | configurações | Configurações do Sistema | atalho personalizado: `cosmic-settings` | `apply.sh`: `gnome-control-center` |
| Meta+X | tela de encerrar sessão | KDE | remapear: `System(LogOut)` (padrão troca janelas; sair vem em Meta+Shift+Esc) | `apply.sh`: encerrar sessão |
| Meta+L | bloquear a tela | padrão do KDE | remapear: `System(LockScreen)` (padrão é foco à direita; bloquear vem em Meta+Esc) | padrão |

Diferenças de janelas que não têm ajuste no COSMIC: o tiling divide a janela
focada (não é o BTree balanceado do Krohnkite), a animação de encaixe é fixa em
200 ms, não há wobbly windows, as áreas de trabalho ficam em uma fileira só e
são dinâmicas (fixe as 10 para o Meta+1…0 funcionar) e o gap externo é igual
nos quatro lados.

## NVIDIA Container Toolkit + Podman

No Fedora e no CachyOS, a etapa de NVIDIA instala o `nvidia-container-toolkit` (repositório oficial da NVIDIA no Fedora, pacote da distro no CachyOS)
e configura o Podman via CDI, o modo recomendado pela NVIDIA: não usa o hook OCI
do Docker e funciona também com Podman rootless. O serviço `nvidia-cdi-refresh`
mantém `/var/run/cdi/nvidia.yaml` atualizado a cada boot e atualização do driver.

Para rodar um contêiner com todas as GPUs:

```sh
podman run --rm --device nvidia.com/gpu=all --security-opt=label=disable \
  docker.io/library/ubuntu:24.04 nvidia-smi -L
```

`--security-opt=label=disable` é necessário no Fedora com SELinux para o
contêiner acessar os dispositivos e as bibliotecas do driver. Os dotfiles já
definem a função `podman-gpu` (zsh e fish), que inclui as duas opções:

```sh
podman-gpu docker.io/library/ubuntu:24.04 nvidia-smi -L
```

Para listar os dispositivos CDI disponíveis:

```sh
nvidia-ctk cdi list
```

Se o dispositivo sumir depois de atualizar o driver ou o toolkit, regenere a
especificação:

```sh
sudo systemctl restart nvidia-cdi-refresh.service
```

O `./install.sh verify` confere o binário, o pacote, a especificação CDI e o
serviço quando o driver NVIDIA está carregado.

## Upgrade do Fedora

`./distro/fedora/upgrade.sh --check` mostra a próxima versão, calculada a
partir de `rpm -E %fedora`. Sem `--check`, o script atualiza pacotes, baixa a
próxima versão e pergunta antes de reiniciar. Verifique antes se ela foi lançada
 e faça backup; não é necessário atualizar o Fedora 44 agora.
