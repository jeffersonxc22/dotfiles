# GNOME

Configuração da interface GNOME, independente da distro (hoje usada no CachyOS).
Nada aqui é pacote Stow: o GNOME guarda as preferências no dconf, então tudo é
aplicado com `gsettings` por `apply.sh`.

| Arquivo | O que faz |
|---|---|
| `install.sh` | chamado por `./install.sh desktop`: pacotes do desktop, ícones/cursor e `apply.sh` |
| `icons.sh` | baixa o Hatter e o Tela e monta o tema Hatter-Tela: o Hatter com as pastas do Tela (ver abaixo) |
| `../../common/cursor.sh` | instala o cursor Future (yeyushengfan258/Future-cursors, commit pinado) |
| `gtk-theme.sh` | instala o tema GTK Colloid-Dark-Catppuccin (vinceliuice/Colloid-gtk-theme com o tweak catppuccin, commit pinado; precisa do `sassc`) pelo instalador do projeto, que também grava `gtk.css` em `~/.config/gtk-4.0` (apps libadwaita); o GNOME não o usa mais (fica no Adwaita), só o Cinnamon |
| `login-cursor.sh` | com sudo, à parte: leva o tema para a tela de login do GDM: cursor Future, realce verde e papel de parede com blur (`--undo` desfaz) |
| `apply.sh --apply` | áreas de trabalho, atalhos, fontes, ícones, cursor, papel de parede, terminal padrão |
| `extensions.sh` | instala (extensions.gnome.org) e habilita as extensões do Shell listadas nele; as preferências de cada uma não são versionadas |
| `panel-text.sh` | texto e ícones pretos na barra superior, por uma extensão local só de CSS (`extensions/panel-black-text@dotfiles`) |
| `gmerry.sh` | gaps e tiling, pela extensão GMerry (`gmerry@jeffersonxc22`), que mora em repositório próprio: usa `~/Áreas/gmerry`, clonando se faltar, e roda o `install.sh` de lá; grava também as opções da Rounded Window Corners para a janela maximizada manter cantos e sombra. Testes e preferências estão no README do GMerry |
| `gsconnect.sh` | extensão GSConnect (KDE Connect), portas no ufw e área de transferência automática (ver abaixo) |
| `packages.<distro>.txt` | pacotes que só o GNOME precisa naquela distro |
| `verify.sh` | conferências, chamadas por `./install.sh verify` |

## Convivência com os padrões da distro

O CachyOS grava os padrões dele no dconf de **sistema**
(`/etc/dconf/db/local.d/00-cachyos.conf`: tema escuro, `adw-gtk3-dark`,
tap-to-click, apps favoritos). O `apply.sh` só escreve no dconf do **usuário**,
que fica por cima; o arquivo da distro não é editado e o que não é definido
aqui continua vindo dele. `gsettings reset <schema> <chave>` devolve qualquer
chave ao padrão da distro.

## O que o apply.sh muda

- 10 áreas de trabalho fixas (o padrão é dinâmico).
- Meta+1…0 vai para a área; Meta+Shift+1…0 move a janela. O padrão do GNOME
  usa Meta+1…9 para abrir apps da dock: esses atalhos são desligados.
- Os demais atalhos da tabela "Atalhos" do `README.md` da raiz.
- Fontes Inter e JetBrainsMono Nerd Font, ícones Hatter-Tela, cursor
  Future (só no GNOME; KDE e COSMIC seguem com o Catppuccin), accent verde, tema Adwaita escuro (o padrão da distro, sem tema de terceiros), papel de parede `common/wallpaper.jpg`.
- `~/.config/xdg-terminals.list` começando por `kitty.desktop`.

## GSConnect (celular ↔ PC)

O `gsconnect.sh` instala a extensão [GSConnect](https://github.com/GSConnect/gnome-shell-extension-gsconnect)
pelo extensions.gnome.org (não há pacote nos repositórios do CachyOS), libera
as portas 1714-1764 no `ufw`, cria `~/.ssh/known_hosts` (o plugin de arquivos
falha sem ele) e liga a área de transferência automática, que vem desligada.

O que fica manual:

1. **Login no Tailscale** (PC: `sudo tailscale up`; celular: app do Tailscale
   na mesma conta). Na mesma rede Wi-Fi o Tailscale é dispensável.
2. **Adicionar por IP:** a descoberta do KDE Connect é por broadcast e não
   atravessa o Tailscale. No KDE Connect do celular, ⋮ → "Adicionar dispositivos
   por IP" com o IP do PC (`tailscale ip -4`).
3. **Parear** pelo celular e aceitar a notificação no GNOME.
4. **Rodar `./desktop/gnome/gsconnect.sh` de novo:** a opção da área de
   transferência é por aparelho e só existe depois do pareamento.
5. **Celular → PC automático:** o Android não deixa o app ler a área de
   transferência em segundo plano. Com o celular no cabo e depuração USB:
   `adb shell pm grant org.kde.kdeconnect_tp android.permission.READ_LOGS`.
   Vale enquanto o app não for desinstalado; sem isso, toque em "Enviar área de
   transferência" na notificação do KDE Connect.

Se a janela do GSConnect ficar em "Aguardando serviço…" logo após instalar a
extensão, o `dbus-broker` ainda não leu o arquivo de serviço dela: o script
recarrega o broker (ou basta sair e entrar na sessão).

## Ícones

O GNOME e o Cinnamon usam `Hatter-Tela`, que une dois temas: os ícones do
[Hatter](https://www.gnome-look.org/p/2146096) (GPL-3.0, feito para o GNOME
Shell) com as pastas do [Tela](https://github.com/vinceliuice/Tela-icon-theme)
(GPL-3.0). É uma camada fina, cujos `places/` são links para os do Tela, que
herda `Hatter,Tela-dark,Adwaita,Papirus-Dark,hicolor`:

- pastas e demais ícones de lugares (home, rede, lixeira): Tela;
- apps, tipos de arquivo, dispositivos e simbólicos: Hatter;
- o que o Hatter não tiver: Tela, depois Adwaita e Papirus-Dark. Para isso o
  `icons.sh` troca o `Inherits` da cópia do Hatter para começar por `Tela-dark`.

O `icons.sh` baixa o `Hatter.zip` pela API do gnome-look (os links são
temporários) e confere o sha256 fixado no script; quando sair versão nova do
Hatter, atualize `hatter_version` e `hatter_sha` lá.

O `Slot-Dark-Tray` (bandeja do Papirus) continua sendo o tema do KDE e do COSMIC.

## Diferenças em relação ao Plasma e ao COSMIC

- **Tiling:** a extensão GMerry (`gmerry.sh`) reparte as janelas de
  cada área de trabalho e monitor em BTree, pela mesma regra do Krohnkite, com
  animação. Diálogos e janelas que não redimensionam ficam soltos.
  **Meta+T** ou o ícone do barco na barra ligam e desligam até o fim da sessão
  (no login começa ligado). Gap, duração da animação e o atalho ficam nas
  preferências da extensão. Com o
  tiling ligado, **Meta+Esquerda/Direita** trocam a janela em foco com a
  anterior ou a próxima; desligado, voltam a ser as metades nativas do GNOME.
  Com o tiling ligado, **Meta+F** alterna o Monocle do grupo (todas as janelas
  na área útil inteira, sobrepostas); numa janela maximizada de verdade, ele a
  desmaximiza. Desligado, é o maximizar nativo. Ficaram de fora mudar a
  proporção das divisões e a janela master.
- **Recuperação:** se o Shell cair a cada login por causa da extensão, num
  terminal de texto (Ctrl+Alt+F3) rode
  `gsettings set org.gnome.shell disable-user-extensions true`. A extensão só
  declara suporte a um GNOME novo depois de a conferência no Shell isolado
  (`tests/devkit.sh`, no repositório do GMerry) ser repetida nele.
- **Meta+Shift+N não segue a janela:** o GNOME move a janela para a área mas
  continua na atual. Seguir a janela também depende de extensão.
- **Gaps:** o GMerry encolhe a área de trabalho pelo gap das preferências dele (12 px por padrão) de cada lado, então todo maximizar (**Meta+F** com o tiling desligado, duplo clique no título, botão da janela) fica com folga. O gap entre as janelas repartidas é o mesmo. `auto-maximize` e `edge-tiling` do Mutter ficam desligados (`apply.sh`), com o tiling ligado ou não: o GNOME não maximiza sozinho janelas grandes ao abrir nem encaixa por arrasto à borda.
- **Meta+D** é o "mostrar área de trabalho" do GNOME.
- **Tema:** o GNOME (libadwaita) não aceita esquema de cores completo como o
  KDE. Fica o Adwaita escuro puro com accent verde (temas de terceiros sobrescrevem `~/.config/gtk-4.0/gtk.css` e quebram a cada versão); kitty e Neovim usam
  Catppuccin Mocha + Sapphire fixo, sem seguir o desktop.
- **Tela de login (GDM):** cursor Future, realce verde e papel de parede com blur, e só se você rodar
  `sudo ./desktop/gnome/login-cursor.sh`; o instalador não faz isso sozinho.
  Sem ele o login fica no padrão (cursor Adwaita, realce azul, fundo cinza).
