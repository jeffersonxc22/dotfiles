# Dotfiles — Fedora KDE e Pop!_OS COSMIC

Configuração para duas máquinas: Fedora com KDE Plasma 6 e Pop!_OS com COSMIC.
O que é comum (zsh, LazyVim, Starship, mise, git, fontes, keyd, ícones, cursor)
vale para as duas; cada sistema tem só as suas particularidades.
Cada diretório de configuração é um pacote GNU Stow; arquivos do KDE não são
stowados. O histórico está na tag `pre-fedora-reorg`; o arquivo local
`archive/pre-fedora-reorg.tar.gz` não é publicado, pois inclui estado de sessão
e histórico de terminal.

## Estado da implementação

A sessão atual usa Layan Dark, Krohnkite e Geometry Change. O perfil do Plasma
está documentado em [plasma/README.md](plasma/README.md); a aplicação em uma
instalação nova ainda precisa ser validada. A configuração anterior do mise foi preservada em
`~/.config/mise/config.toml.pre-dotfiles-20261101125604` e os links foram
implantados. O pacote `zsh` instala `~/.zshenv`, que define `ZDOTDIR` como
`~/.config/zsh`; a configuração interativa fica em `~/.config/zsh/.zshrc`.
O `~/.zshrc` que já exista não é usado quando esse `ZDOTDIR` está ativo e não
é substituído pelo deploy. Caso exista um `~/.zshenv` anterior, faça backup e
resolva o conflito antes de executar o Stow; o deploy não usa `--adopt`.

## Estrutura

| Pasta | Conteúdo |
|---|---|
| `zsh/ nvim/ starship/ git/ mise/ fontconfig/` | comum: pacotes Stow para `$HOME` |
| `keyd/` | comum: pacote Stow para `/etc` (ver `keyd/README.md`) |
| `theme/assets.sh` | comum: baixa os ícones Slot (bandeja Papirus) e o cursor Catppuccin |
| `kitty/` | Fedora: pacote Stow do terminal (no Pop!_OS o terminal é o do COSMIC) |
| `plasma/` | Fedora: perfil KDE (`prereqs.sh`, `theme.sh`, `apply.sh`, `monitors.sh`) |
| `theme/` (resto) | Fedora: GTK, kitty, Flatpak e tela de login seguindo o KDE |
| `cosmic/` | Pop!_OS: pacote Stow de `~/.config/cosmic` (ver `cosmic/README.md`) |
| `bootstrap/` | `install.sh` escolhe `fedora.sh` ou `pop.sh` pelo `/etc/os-release`; `common.sh` tem as etapas iguais; `verify.sh` confere o comum e chama `verify.<distro>.sh` |

| | Fedora | Pop!_OS |
|---|---|---|
| Desktop | KDE Plasma 6 (Layan, Krohnkite) | COSMIC (Catppuccin oficial) |
| Terminal | kitty oficial | COSMIC Terminal |
| Driver NVIDIA | `drivers.sh` (akmod, RPM Fusion) | já vem na ISO |
| Pacotes | dnf, COPR | apt, repositórios oficiais |
| Contêineres | Podman + NVIDIA via CDI (`podman-gpu`) | Docker oficial + runtime NVIDIA (`docker run --gpus all`) |
| Navegadores | Firefox (padrão) e Chrome | Firefox (padrão) e Chrome |
| Editores | Antigravity IDE 2.x (.tar.gz oficial, editor de texto padrão) e `agy`; Cursor (dnf oficial) e `cursor-agent` | os mesmos; Cursor pelo apt oficial |
| Orca | `.rpm` da release mais recente no GitHub | `.deb` da release mais recente no GitHub |
| Obsidian | Flatpak do Flathub (verificado pela Obsidian) | o mesmo |
| Claude Desktop | sem pacote oficial para Fedora | apt oficial da Anthropic |
| Leitor de PDF | o do KDE (JoPDF só tem .deb) | JoPDF (.deb do site), definido como padrão |

O `./deploy.sh` aplica os pacotes comuns e soma `kitty` no Fedora ou `cosmic` no Pop!_OS.

Para adicionar um pacote, acrescente uma linha em `bootstrap/packages.txt` (mesmo nome
nas duas distros) ou em `bootstrap/packages.<distro>.txt`.

## Guia de instalação (Fedora KDE do zero)

### 1. Antes de começar
- Instale o **Fedora KDE Plasma Desktop** (ISO em https://fedoraproject.org/kde/)
  e faça o primeiro login. O script precisa da sessão Plasma ativa.
- Conecte-se à internet. Se a máquina tiver GPU NVIDIA, **desative o Secure
  Boot** na BIOS ou planeje assinar o módulo: com ele ativo, o driver é pulado.
- Tenha a senha do seu usuário à mão: o sudo pode pedir mais de uma vez.

### 2. Baixar e rodar
Abra o Konsole e rode:

```sh
sudo dnf install -y git
git clone https://github.com/jeffersonxc22/dotfiles.git ~/Áreas/dotfiles && cd ~/Áreas/dotfiles
./bootstrap/install.sh
```

A tela mostra a barra de progresso, a etapa atual e o tempo de cada uma, além
da saída real dos comandos. O script só para para perguntar duas coisas: a
senha do sudo e se você quer instalar o driver NVIDIA.

### 3. O que cada etapa faz
Tudo é instalado pela forma oficial: pacote do Fedora, repositório do
fabricante ou, quando não há rpm, o instalador do próprio projeto.

| # | Etapa | Detalhe |
|---|---|---|
| 1 | dnf paralelo | `max_parallel_downloads=20` |
| 2 | Atualização | `dnf upgrade --refresh` |
| 3 | Sistema | RPM Fusion, openh264, ffmpeg completo, `@multimedia`, vídeo Intel, `akmod-nvidia` (open) com confirmação |
| 4 | Pacotes | `bootstrap/packages.txt` + `packages.fedora.txt`: zsh, zoxide, fzf, eza, stow, neovim, bat, ripgrep, fd, podman… |
| 5 | NVIDIA/Podman | NVIDIA Container Toolkit pelo repositório oficial e CDI (`nvidia.com/gpu=all`); só roda se houver GPU e driver NVIDIA |
| 6 | mise e starship | mise pelo COPR oficial `jdxcode/mise`; starship pelo instalador oficial |
| 7 | Shell | zsh como shell padrão |
| 8 | Plugins zsh | autosuggestions, syntax-highlighting, fzf-tab, completions e tema do bat |
| 9 | Dotfiles | `./deploy.sh`: stow sem `--adopt` (para em conflito) |
| 10 | Ferramentas | `mise install`: go, node 24, python 3, java, rust, gcloud, usage, maven |
| 11 | Terminal | kitty oficial como terminal padrão, com cores seguindo o KDE |
| 12 | Tema | Layan + Catppuccin Mocha Sapphire, Slot Icons com bandeja Papirus, cursor Catppuccin, GTK, Flatpak, papel de parede (`plasma/appearance/wallpaper.jpg`) na área de trabalho e no bloqueio |
| 13 | Login | Plasma Login Manager com o mesmo esquema, fontes, ícones, cursor e papel de parede |
| 14 | Programas | Firefox como navegador padrão, Chrome (.rpm oficial do Google), Slack (.rpm oficial), Claude Code (repositório dnf oficial), Antigravity IDE e CLI, Cursor (repositório dnf oficial), Cursor CLI, Obsidian (Flatpak) e Orca (.rpm das releases) |
| 15 | Plasma | keyd (teclados Logitech), 10 áreas de trabalho, tiling Krohnkite, atalhos do KWin, efeitos e painel; monitores (DP-1 primária, notebook desligada) |
| 16 | Home PARA | só `Projetos`, `Áreas`, `Recursos`, `Arquivados`; Público em `~/Projetos`, Desktop e Documentos em `~/Áreas` e Downloads/Imagens/Músicas/Vídeos/Modelos em `~/Recursos` |
| 17 | Conferência | `bootstrap/verify.sh`, com o resultado em `bootstrap/verify.log` |

### 4. Se algo falhar
O script para e mostra a etapa que falhou e o código de erro. Corrija o que a
mensagem acima do quadro indicar e rode `./bootstrap/install.sh` de novo: as
etapas já feitas são puladas. Casos comuns:
- **Conflito no stow (etapa 9):** já existe um arquivo no lugar do link, por
  exemplo `~/.zshenv`. Faça backup, remova o arquivo e rode de novo.
- **Slack não encontrado:** a página da Slack mudou. Baixe o .rpm em
  https://slack.com/downloads/linux e rode `sudo dnf install ./slack-*.rpm`.

### 5. Depois de terminar
1. **Reinicie**: vale o zsh, o kernel novo e, se instalado, o driver NVIDIA.
   No caso do NVIDIA, espere `modinfo -F version nvidia` mostrar a versão
   antes de reiniciar.
2. Confira `bootstrap/verify.log`: o ideal é 0 FAIL.
3. Ative o keyd (o install só cria o link, de propósito): `sudo systemctl enable --now keyd`.
4. Coloque o vault do Hivemind em `~/Projetos/IA/hivemind` (`gh repo clone jeffersonxc22/hivemind ~/Projetos/IA/hivemind`).
5. Para atualizar o kitty ou o Slack no futuro, rode o script de novo, ou só
   `./bootstrap/kitty-official.sh`.

O Neovim usa Catppuccin e tenta acompanhar as cores de `kdeglobals`; sem cores
válidas usa Mocha. O kitty recebe cores do KDE por um serviço de usuário e usa
paletas ANSI Catppuccin. Aplicativos Flatpak e libadwaita podem não respeitar
todos os aspectos do tema do host.

## Guia de instalação (Pop!_OS do zero)

1. Instale o Pop!_OS pela ISO **NVIDIA** (o driver já vem pronto) e faça o primeiro login.
2. No terminal:

```sh
sudo apt install -y git
git clone https://github.com/jeffersonxc22/dotfiles.git ~/Áreas/dotfiles && cd ~/Áreas/dotfiles
./bootstrap/install.sh
```

3. O `bootstrap/pop.sh` roda 14 etapas: atualização, pacotes (com os atalhos
   `bat` e `fd` para `batcat` e `fdfind`), Docker com NVIDIA Container Toolkit, mise e
   starship, zsh, fonte JetBrainsMono Nerd Font, Stow, ferramentas do mise, ícones,
   cursor e tema Catppuccin, Firefox/Chrome/JoPDF/Slack/Claude Code/Claude Desktop,
   Antigravity IDE e CLI, Cursor e Cursor CLI, Obsidian, Orca, keyd, PARA e conferência.
4. No fim ele lista o que aplicar uma vez pela tela de Configurações do COSMIC
   (tema, ícones, terminal). Depois siga `cosmic/README.md` para trazer esses
   arquivos para o repositório.

Ainda não validado numa instalação real: só os nomes de pacote e os
repositórios foram conferidos fora do Pop!_OS.

## Atalhos (mesmas teclas nos dois sistemas)

No Fedora quem aplica é `plasma/apply.sh` (e `plasma/claude-shortcuts.sh`). No
Pop!_OS os atalhos ficam em
`~/.config/cosmic/com.system76.CosmicSettings.Shortcuts/v1/custom`, ajustados
uma vez em Configurações → Teclado → Atalhos e depois guardados em `cosmic/`.
"Padrão" = já vem assim no COSMIC; "remapear" = trocar o padrão pela ação indicada.

| Tecla | O que faz | Plasma (Fedora) | COSMIC (Pop!_OS) |
|---|---|---|---|
| Meta+1…9 | ir para a área de trabalho | KWin | padrão |
| Meta+0 | ir para a área 10 | KWin | remapear: `Workspace(0)` (padrão é "última área") |
| Meta+Shift+1…9 | mover a janela e seguir | script `workspace-move-follow` | padrão (`MoveToWorkspace`) |
| Meta+Shift+0 | mover para a área 10 e seguir | script `workspace-move-follow` | remapear: `MoveToWorkspace(0)` |
| Meta | lançador | KRunner | padrão (Lançador) |
| Meta+Espaço | lançador | KRunner | remapear: `System(Launcher)` (padrão troca o layout de teclado) |
| Meta+Q, Alt+F4 | fechar a janela | KWin | padrão |
| Meta+Enter | terminal | kitty | remapear: `System(Terminal)` (padrão é Meta+T) |
| Meta+B | navegador | Firefox | padrão (navegador padrão = Firefox) |
| Meta+F | janela ocupa a área toda, mantendo os gaps (não é tela cheia) | Monocle do Krohnkite | remapear: `Maximize` (padrão abre Arquivos; Maximizar vem em Meta+M) |
| Meta+E | arquivos | Dolphin (padrão do KDE) | remapear: `System(HomeFolder)` |
| Meta+D | minimizar as janelas da área atual | KWin | sem equivalente confirmado |
| Meta+I | Herdr | unit `shortcut-herdr` | atalho personalizado: `herdr-app` |
| Meta+C | Claude | `claude-shortcuts.sh` | atalho personalizado: `claude-desktop` |
| Meta+S, Print | captura de tela | Spectacle | Print é padrão; Meta+S remapear: `System(Screenshot)` (padrão empilha janelas) |
| Meta+Shift+S | configurações | Configurações do Sistema | atalho personalizado: `cosmic-settings` |
| Meta+X | tela de encerrar sessão | KDE | remapear: `System(LogOut)` (padrão troca janelas; sair vem em Meta+Shift+Esc) |
| Meta+L | bloquear a tela | padrão do KDE | remapear: `System(LockScreen)` (padrão é foco à direita; bloquear vem em Meta+Esc) |

Diferenças de janelas que não têm ajuste no COSMIC: o tiling divide a janela
focada (não é o BTree balanceado do Krohnkite), a animação de encaixe é fixa em
200 ms, não há wobbly windows, as áreas de trabalho ficam em uma fileira só e
são dinâmicas (fixe as 10 para o Meta+1…0 funcionar) e o gap externo é igual
nos quatro lados.

## NVIDIA Container Toolkit + Podman

A etapa 5 instala o `nvidia-container-toolkit` pelo repositório oficial da NVIDIA
e configura o Podman via CDI, o modo recomendado pela NVIDIA: não usa o hook OCI
do Docker e funciona também com Podman rootless. O serviço `nvidia-cdi-refresh`
mantém `/var/run/cdi/nvidia.yaml` atualizado a cada boot e atualização do driver.

Para rodar um contêiner com todas as GPUs:

```sh
podman run --rm --device nvidia.com/gpu=all --security-opt=label=disable \
  docker.io/library/ubuntu:24.04 nvidia-smi -L
```

`--security-opt=label=disable` é necessário no Fedora com SELinux para o
contêiner acessar os dispositivos e as bibliotecas do driver. O dotfiles já
define a função `podman-gpu`, que inclui as duas opções:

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

O `./bootstrap/verify.sh` confere o binário, o pacote, a especificação CDI e o
serviço quando o driver NVIDIA está carregado.

## Upgrade do Fedora

`./bootstrap/fedora-upgrade.sh --check` mostra a próxima versão, calculada a
partir de `rpm -E %fedora`. Sem `--check`, o script atualiza pacotes, baixa a
próxima versão e pergunta antes de reiniciar. Verifique antes se ela foi lançada
 e faça backup; não é necessário atualizar o Fedora 44 agora.
