# Perfil Plasma 6

Este diretório guarda o perfil de janelas, painel e atalhos da sessão KDE
Plasma. Não substitui arquivos completos do Plasma: IDs de telas, atividades e
desktops são específicos de cada instalação.

## Aplicação

O `./install.sh desktop` (`desktop/kde/install.sh`) roda estes scripts na ordem
certa, em qualquer distro com Plasma; ver o [README](../../README.md) da raiz. À mão, dentro da sessão Plasma:
`./desktop/kde/prereqs.sh` instala Krohnkite **0.9.10.0**, o efeito
**Geometry Change 1.5** e o Layan, sem aplicar nada; `./desktop/kde/theme.sh` aplica
toda a aparência.

- https://codeberg.org/anametologin/Krohnkite/releases/tag/0.9.10.0
- https://github.com/peterfajdiga/kwin4_effect_geometry_change/releases/tag/v1.5

Depois revise e execute `./desktop/kde/apply.sh --apply`. Ele grava nas units o
caminho de `kitty` e `firefox` encontrado no seu PATH, e usa o
`LOGO` de `/etc/os-release` como ícone do lançador (`PLASMA_LAUNCHER_ICON`
sobrescreve). O script cria um backup
em `~/.local/state/dotfiles/`, instala os scripts e serviços deste diretório,
configura os gaps e o efeito, cria até dez espaços sem apagar outros existentes,
e ajusta o primeiro painel com bandeja. Os dez primeiros espaços recebem nomes
numéricos; os outros são preservados. O script altera atalhos existentes,
inclusive Meta+0, Meta+Q, Meta+Enter, Meta+I e Meta+B. Revise conflitos específicos da
máquina antes de rodar: não há detecção completa de todos os conflitos.

Atalhos de movimento foram configurados para o teclado brasileiro ABNT2:
Meta+Shift+2 é registrado como Meta+@, por exemplo. Outros layouts podem
precisar de ajustes. Meta+1…9 e Meta+0 mudam de espaço; acrescentar Shift move
a janela ativa e acompanha a janela. Meta sozinho abre KRunner; Meta+Espaço
também. Meta+Q fecha a janela, Meta+Enter abre Kitty
(o Set master do Krohnkite fica sem atalho), Meta+B abre uma nova janela
do Firefox, Meta+I abre o Herdr (`herdr-app`, opcional) e Meta+X abre a tela de sessão. Meta+E e Meta+L dependem dos atalhos
existentes do KDE. O possível conflito de Meta+L com foco do Krohnkite deve ser
verificado em cada instalação. Alt+F4 e Ctrl+Alt+Del são preservados.

Krohnkite usa BTree como layout padrão, com gaps de 12 px e 20 px embaixo;
Meta+F alterna entre Monocle sem maximização automática e o layout anterior.
Meta+D minimiza as janelas da área de trabalho atual; restaure-as pelo painel.
O foco segue o mouse (`FocusPolicy=FocusFollowsMouse`) e o ponteiro vai ao
centro da janela focada pelo teclado (`movePointerOnFocus` do Krohnkite).
Maxpadd fica desativado. Geometry Change anima o redimensionamento; confirme
visualmente a compatibilidade com a versão do KWin.

O script KWin `backlight-rescale` reinicia o PowerDevil quando a tela embutida
liga. Sem isso, o PowerDevil iniciado com ela desligada usa a escala 0-100 do
backlight `nvidia_0` no painel Intel (0-96000) e a tela fica quase apagada.

## Claude e Configurações

`./desktop/kde/claude-shortcuts.sh --apply` define Meta+C para abrir/focar o app
Claude. O quick entry do Claude não recebe atalho: Meta+I é do Herdr. As
Configurações do Sistema ficam em Meta+Shift+S; Krohnkite Increase fica sem atalho.
Meta+S (e Print) abre o Spectacle, definido em `apply.sh`.
Também cria a regra KWin `claude-focus` (prevenção de roubo de foco: nenhuma),
porque no Wayland o atalho via portal não envia token de ativação e a janela
abria atrás das outras.

## Layan

`appearance/` preserva o esquema Catppuccin Mocha Sapphire, a configuração Kvantum Dark e a
decoração Aurorae personalizada (transparência e botões coloridos), derivadas
do tema Layan de https://github.com/vinceliuice/Layan-kde e
https://github.com/vinceliuice/Layan-kvantum. `aurorae-Layan` foi modificado
em 2026-11-01; a licença GPL-3.0 do projeto
original está em `appearance/LICENSE-Layan-GPL-3.0`.
Instale os temas originais e o
Kvantum antes de aplicar essas personalizações. `desktop/kde/prereqs.sh` instala
o Layan upstream e copia estes arquivos por cima, com backup em
`~/.local/state/dotfiles/`. 
`./desktop/kde/theme.sh` aplica o perfil atual: estilo Layan com as cores
Catppuccin Mocha Sapphire. A tela de login é separada e requer sudo:
`sudo ./desktop/kde/theme.d/greeter.sh` (Plasma Login Manager), que também aplica o papel de
parede `common/wallpaper.jpg` na tela de login.
