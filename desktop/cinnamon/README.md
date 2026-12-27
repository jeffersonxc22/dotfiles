# Cinnamon

Configuração da interface Cinnamon, independente da distro (hoje usada no
CachyOS, ao lado do GNOME). Nada aqui é pacote Stow: as preferências ficam no
dconf, nos schemas `org.cinnamon.*`, e são aplicadas com `gsettings` por `apply.sh`.

| Arquivo | O que faz |
|---|---|
| `install.sh` | chamado por `./install.sh desktop`: pacotes, ícones e cursor (scripts de `desktop/gnome`), `spices.sh`, `gmerry.sh` e `apply.sh` |
| `apply.sh --apply` | áreas de trabalho, atalhos, fontes, ícones, cursor, papel de parede, terminal padrão |
| `spices.sh` | baixa do cinnamon-spices.linuxmint.com a extensão Rounded Corners; o `apply.sh` a habilita e configura |
| `gmerry.sh` | clona `~/Work/gmerry` (no Linux Mint, `~/Projetos/gmerry`) se faltar e roda o `cinnamon/install.sh` de lá: gaps e tiling pelo GMerry |
| `packages.<distro>.txt` | pacotes que só o Cinnamon precisa naquela distro |
| `verify.sh` | conferências, chamadas por `./install.sh verify` |

GNOME e Cinnamon dividem o mesmo dconf, mas em schemas diferentes
(`org.gnome.*` e `org.cinnamon.*`): aplicar um não muda o outro. Rode
`./install.sh desktop` uma vez dentro de cada sessão.

## O que o apply.sh muda

- 10 áreas de trabalho fixas (o padrão são 4).
- Os atalhos da tabela "Atalhos" do `README.md` da raiz, com as diferenças abaixo.
- Duas opções de applet, gravadas no JSON de `~/.config/cinnamon/spices`:
  a lista de janelas deixa de usar Meta+1…9 para abrir apps, e o menu (quando
  não há Vicinae) abre também em Meta+Espaço (no lugar do Super direito).
- **Vicinae no lugar do menu** (CachyOS, `vicinae-bin` do AUR): Meta sozinho ou
  Meta+Espaço chamam `vicinae toggle`, o serviço `vicinae` sobe com a sessão e o
  menu sai do painel. O `vicinae.json` desta pasta vira `~/.config/vicinae/settings.json`
  e desliga o layer-shell (o Muffin não tem; ligado, o servidor cai ao abrir a
  janela) e a telemetria. Sem layer-shell não há histórico de clipboard.
  Desligar e reiniciar: Meta+X. Voltar ao menu: `paru -R vicinae-bin` e `apply.sh --apply`.
- Fonte Inter, ícones Hatter-Tela e cursor Future (os mesmos do GNOME), papel
  de parede `common/wallpaper.jpg`, kitty como terminal padrão.

## Painel, cantos e Nemo

Seguem o vídeo "Making Linux Mint (Cinnamon) Smarter!" (NH Soft,
youtube.com/watch?v=ogzg8oXMmqE), aplicados pelo `apply.sh`:

- **Cantos arredondados** em todas as janelas (extensão Rounded Corners, raio
  18 px) e borda de 2 px na cor de acento do tema na janela em foco.
- **Painel:** sem menu quando há Vicinae (sem ele, o menu padrão do Cinnamon, só o logo,
  com a foto de perfil no topo; o Cinnamenu do vídeo não mostra a foto); à esquerda o uso de CPU, memória, disco
  e GPU, cada um num anel que se enche com a porcentagem, com o número e o nome no meio (applet `applets/usage@dotfiles`, lido a cada 2 s) e
  janelas abertas no centro, de todas as áreas; áreas de trabalho em grade 2×5
  à direita, antes da bandeja e dos demais applets (applet `applets/workspace-grid@dotfiles`,
  1–5 em cima e 6–10 embaixo; o Muffin usa a mesma grade, então da 2 para a 6
  a tela inteira, com papel de parede e janelas, desliza na diagonal, em 400 ms,
  e o aviso na tela mostra a grade com a área atual marcada; painel com 56 px); ao lado
  dela o applet Inibir (`inhibit@cinnamon.org`, o "Caffeine" do próprio Cinnamon: um clique
  impede suspensão e protetor de tela); sem o
  botão "mostrar área de trabalho" do canto (é o Meta+D); relógio com dia da
  semana e hora. Os demais applets da direita ficam como estiverem.
  Voltar ao painel padrão: `gsettings reset org.cinnamon enabled-applets`.
- **Janelas:** rolar sobre a barra de título muda a opacidade.
- **Nemo:** datas informais ("Ontem") e os botões Abrir no terminal, Mostrar
  miniaturas e Painel extra na barra de ferramentas.
- **Web Apps** (`webapp-manager`) entra pelos pacotes.

Do vídeo ficaram de fora, por já haver escolha nos dotfiles: ícones Tela
(aqui Hatter-Tela: Hatter com as pastas do Tela), cursor WhiteSur (aqui Future) e o papel de parede e o tema Agata Nord (aqui Colloid Catppuccin).
O foco de janela pelo mouse também não é ligado.
Se o Cinnamon cair por causa da extensão:
`gsettings set org.cinnamon enabled-extensions "[]"` num terminal de texto.

## Diferenças em relação aos outros desktops

- **Tiling pelo GMerry** (`gmerry.sh`), com gap de 12 px e sem tela de preferências.
  **Meta+T** liga e desliga, com aviso na tela. Com o tiling ligado,
  **Meta+Esquerda/Direita** trocam a janela de lugar e **Meta+F** alterna o
  Monocle; desligado, voltam o maximizar nativo e as metades de tela.
  Meta+Cima/Baixo e o encaixe ao arrastar até a borda continuam do Cinnamon.
  Recuperação e limitações no README do GMerry.
- **Meta+arrastar** em qualquer ponto da janela: o botão esquerdo move, o
  direito redimensiona (`mouse-button-modifier`, no lugar do Alt padrão).
- **Meta+Shift+N não segue a janela**, como no GNOME.
- **Meta+S** captura uma área da tela; **Print** captura a tela inteira.
- **Meta+L** bloqueia a tela. O padrão dessa tecla é o Melange (depurador do
  Cinnamon), que perde o atalho e segue em Alt+F2 → `lg`.
- **Tema:** Colloid-Dark-Catppuccin (`desktop/gnome/gtk-theme.sh`) nos apps GTK, no
  painel e menus do Cinnamon e nas bordas de janela; apps libadwaita (GTK4) pelo
  `gtk.css` em `~/.config/gtk-4.0`, que o `gtk-theme.sh` grava e vale para os dois desktops.
- **Papel de parede:** o Cinnamon 6.8 guarda o fundo em `picture-uri-list` e
  esvazia `picture-uri` depois de migrar o valor; o `apply.sh` grava a chave
  antiga, que as duas versões entendem.
