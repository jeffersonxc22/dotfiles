# COSMIC

Configuração da interface COSMIC, independente da distro (hoje usada no
Pop!_OS). Os arquivos do COSMIC entram como pacote Stow em `home/` desta pasta;
ainda não há nenhum: eles entram depois do primeiro ajuste feito pela tela de Configurações, porque o
formato é o que o próprio COSMIC grava.

## 1. Ajustar uma vez pela interface

Depois de `./install.sh` (os caminhos aparecem no fim da instalação):

- Aparência → Importar: `catppuccin-mocha-sapphire+round.ron`
- Aparência → Ícones: `Slot-Dark-Tray`
- Terminal → Esquemas de cor → Importar: `catppuccin-mocha.ron`
- Terminal → Fonte: JetBrainsMono Nerd Font, tamanho 16
- Papel de parede: `common/wallpaper.jpg` deste repositório (o mesmo dos outros desktops).
- Teclado → layout **Português (Brasil)**: o `system/keyd/keyd/logitech.conf` foi escrito
  por cima do layout ABNT; com outro layout as teclas remapeadas saem trocadas.
- Teclado → Atalhos: a coluna COSMIC da tabela "Atalhos" do `README.md` da raiz.
  Confira se Meta+F (Maximizar) mantém os gaps; tela cheia é outra ação (Meta+F11).
- Área de trabalho → Gerenciamento de janelas: tiling automático, foco segue
  o mouse e cursor segue o foco.
- Áreas de trabalho: fixe 10 (sem isso o Meta+1…0 falha nas que não existem).

Cursor: `~/.local/share/icons/catppuccin-mocha-sapphire-cursors` já está
instalado. Se Configurações não tiver a opção, anote aqui como foi aplicado.

## 2. Trazer para o repositório

Veja o que mudou em `~/.config/cosmic` e mova só os arquivos de configuração
(não estado) para `desktop/cosmic/home/.config/cosmic/`, mantendo o caminho:

```sh
find ~/.config/cosmic -type f -mmin -30
```

Os que interessam (um arquivo por opção):

- `com.system76.CosmicComp/v1/`: `autotile`, `autotile_behavior`,
  `focus_follows_cursor`, `cursor_follows_focus`, `xkb_config`
- `com.system76.CosmicSettings.Shortcuts/v1/custom`
- `com.system76.CosmicTheme.Dark/v1/gaps` e os arquivos do tema importado
- os do COSMIC Terminal (`com.system76.CosmicTerm`)

Não traga `pinned_workspaces`: guarda a identificação do monitor, é de cada máquina.

Depois rode `./deploy.sh`: numa sessão COSMIC ele liga `desktop/cosmic/home` em `$HOME`.
