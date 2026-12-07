# Tiling automático em BTree no GNOME

*   **Author:** Jefferson Xenofonte
*   **Status:** Draft
*   **Date:** 2026-12-02

--------------------------------------------------------------------------------

## Overview

Este documento descreve como dar ao GNOME deste repositório o tiling automático
que o Krohnkite faz no Plasma. Com o tiling ligado, as janelas de cada área de
trabalho e de cada monitor são dispostas sozinhas pela regra do layout BTree, e
mudam de lugar com animação.

O alvo é uma máquina só, de uso pessoal: GNOME Shell 51.1 sobre Wayland, com
vários monitores. O código fica em `desktop/gnome/`, dentro da extensão local
`maximize-gaps@dotfiles`, que hoje já cuida dos gaps em volta da área de
trabalho e dos atalhos de metade de tela.

## The Problem

O autor trabalha com muitas janelas abertas ao mesmo tempo. No GNOME, hoje, cada
janela precisa ser posta no lugar à mão:

*   Super+F maximiza uma janela, com gaps.
*   Meta+Esquerda e Meta+Direita põem uma janela em cada metade.

Isso cobre uma e duas janelas e pede um atalho por janela. A partir da terceira
não há atalho que ajude: as janelas ficam sobrepostas, e a janela nova abre por
cima das outras em vez de ganhar um lugar.

No Plasma do mesmo autor esse problema não existe, porque o Krohnkite reparte a
tela a cada janela que abre ou fecha. No GNOME 51 nenhuma extensão pronta faz
isso: o Forge derrubou a sessão nesta máquina, o Pop Shell e o PaperWM não têm
versão para o 51, e as que têm versão não fazem divisão automática em árvore.

A solução proposta é a extensão local passar a repartir a tela sozinha, pela
mesma regra do BTree do Krohnkite, com animação nas mudanças.

## Goals

*   **Divisão automática.** Com o tiling ligado, toda janela comum que abre, fecha
    ou muda de área de trabalho ou de monitor faz as janelas daquela área e
    daquele monitor se repartirem de novo, sem atalho por janela.
*   **Mesma regra do BTree do Krohnkite.** O resultado para 1 a 8 janelas é o
    mesmo retângulo que o Krohnkite calcula, dentro de uma tolerância de poucos
    pixels:

    | Janelas | Divisão |
    |---|---|
    | 1 | a área toda |
    | 2 | duas metades lado a lado |
    | 3 | metade à esquerda, duas empilhadas à direita |
    | 4 | quatro quadrantes iguais |
    | 5 | esquerda com duas empilhadas; direita com uma em cima e duas lado a lado embaixo |

*   **Animação já na primeira versão.** Quando o layout muda, cada janela vai do
    lugar antigo ao novo com movimento visível, inclusive quando várias mudam
    juntas.
*   **Ligar e desligar.** Um atalho liga e desliga o tiling. Desligado, tudo se
    comporta como hoje.
*   **Não derrubar a sessão.** A extensão nunca maximiza nem desmaximiza janelas
    por conta própria, e usa só a API pública do Shell e do Mutter para o
    tiling. Um erro no tiling deixa as janelas onde estão; não encerra a sessão.
*   **Reordenar pelo teclado.** Dá para trocar a janela em foco de lugar com
    outra sem usar o mouse.

## Non-Goals

*   Mudar a proporção das divisões, definir uma janela "master" e arrastar com o
    mouse para trocar janelas de lugar.
*   Outros layouts do Krohnkite (Tile, Spiral, colunas). Só o BTree.
*   Os 500 ms de duração da animação e os 20 px de gap embaixo que o Plasma usa.
*   Foco que segue o mouse e ponteiro que segue o foco.
*   Servir a outras máquinas, outras versões do GNOME ou publicar a extensão.
*   Fazer um app aceitar um tamanho que ele recusa. No Wayland nem o KWin
    consegue isso.

## Open Questions

*   **Animação por posição e escala.** O autor escolheu este método, que usa só
    API pública, mas ele nunca rodou. É o primeiro item a provar na
    implementação, com quatro janelas no Shell isolado. Se falhar, a meta de
    animação precisa de outro método antes de o resto ser escrito. Também não
    se sabe como ele convive com a extensão de cantos, que aplica um efeito
    sobre a mesma janela.
*   **Critério de abandono.** Não definido. O autor considerou a pergunta
    irrelevante durante o brainstorm.

## Critical User Journeys (CUJs)

### CUJ 1: A janela nova ganha lugar sozinha

*   **Given**: tiling ligado; duas janelas comuns na área de trabalho 1 do
    monitor principal, em metades.
*   **When**: o autor abre uma terceira janela comum.
*   **Then**: a primeira fica com a metade esquerda; a segunda e a nova dividem a
    metade direita, uma sobre a outra. As três vão ao lugar com animação. Há
    12 px entre elas e 12 px até a barra, a dock e as bordas.

### CUJ 2: Fechar uma janela devolve o espaço

*   **Given**: tiling ligado; quatro janelas em quadrantes.
*   **When**: o autor fecha uma delas.
*   **Then**: as três restantes passam para a divisão de três janelas, com
    animação. Nenhum espaço fica vazio.

### CUJ 3: Diálogo não entra na divisão

*   **Given**: tiling ligado; três janelas repartidas.
*   **When**: um app abre um diálogo (salvar arquivo, preferências) ou uma janela
    que não aceita redimensionar.
*   **Then**: o diálogo abre solto por cima, onde o GNOME o colocaria. As três
    janelas não se movem.

### CUJ 4: Monocle

*   **Given**: tiling ligado; quatro janelas em quadrantes.
*   **When**: o autor aperta Super+F.
*   **Then**: as quatro passam a ocupar a área inteira, uma sobre a outra, com a
    janela em foco na frente. Apertar Super+F de novo devolve os quadrantes.
    Outras áreas de trabalho e outros monitores não mudam.

### CUJ 5: Trocar de lugar pelo teclado

*   **Given**: tiling ligado; três janelas repartidas; foco na da esquerda.
*   **When**: o autor aperta Meta+Direita.
*   **Then**: a janela em foco troca de lugar com a próxima da ordem; as duas
    deslizam para os lugares novos. O foco continua na mesma janela.

### CUJ 6: Desligar

*   **Given**: tiling ligado; janelas repartidas.
*   **When**: o autor aperta o atalho do interruptor.
*   **Then**: as janelas ficam onde estão e deixam de ser reposicionadas. Super+F
    volta a maximizar e Meta+Esquerda/Direita voltam às metades, como hoje.
    Apertar o atalho de novo reparte as janelas outra vez.

### CUJ 7: App que não aceita o tamanho

*   **Given**: tiling ligado; um terminal entre as janelas repartidas.
*   **When**: a divisão muda e o terminal assume um tamanho um pouco menor que o
    lugar, por arredondar em caracteres.
*   **Then**: o terminal é centralizado dentro do lugar dele. A divisão não é
    refeita por causa disso.

## Technical Plan (Architecture)

### Escolhas do autor que este plano segue

| Pergunta | Escolha |
|---|---|
| Estado no login | sempre ligado; o interruptor vale até o fim da sessão |
| Super+F com o tiling ligado | Monocle próprio |
| App que não aceita o tamanho | fica no lugar, centralizado |
| Onde mora o código | dentro da `maximize-gaps@dotfiles` |
| Método de animação | posição e escala da própria janela |

### Partes

O tiling é dividido em dois arquivos dentro da extensão.

**`btree.js`: o cálculo.** Uma função pura: recebe a quantidade de janelas, o
retângulo da área e o gap, e devolve a lista de retângulos, na ordem das
janelas. É a regra do `btreelayout.ts` do Krohnkite portada (licença MIT, com o
aviso de direitos no arquivo). Não importa nada do GNOME, então roda e é testada
fora do Shell.

**`extension.js`: o resto.** Mantém o que já faz (faixas que encolhem a área de
trabalho, atalhos) e ganha três responsabilidades: saber quais janelas estão em
cada divisão, aplicar os retângulos e animar.

```text
 eventos do Mutter                      extension.js                    btree.js
 ─────────────────                      ────────────                    ────────
 janela criada / fechada      ┐
 minimizada / restaurada      │   marca a divisão        (uma vez
 tela cheia / maximizada      ├─► (área, monitor)  ───►  por quadro)
 mudou de área ou de monitor  │   como suja                  │
 fim de arrasto com o mouse   │                              ▼
 área de trabalho mudou       ┘                    lista ordenada de janelas
                                                   + área de trabalho do monitor
                                                             │
                                                             ├──────────────► retângulos
                                                             ◄──────────────
                                                             ▼
                                              pede o retângulo a cada janela
                                              (move_resize_frame) e anima
                                                             │
 a janela mudou de tamanho  ─────────────────────────────►  só centraliza no lugar;
 (resposta do app)                                           nunca refaz a divisão
```

### Quais janelas entram na divisão

Uma janela entra se todas estas condições valem:

*   é do tipo normal (não é diálogo, menu, utilitária nem área de trabalho);
*   não tem janela-mãe (não é filha de outra janela);
*   aceita redimensionar;
*   não está marcada para ficar fora da lista de janelas;
*   não está minimizada nem em tela cheia;
*   não foi fixada pelo usuário em todas as áreas de trabalho.

As demais ficam soltas, onde o GNOME as põe. Uma janela maximizada de verdade
(por duplo clique no título ou pelo botão) continua contando como janela da
divisão e mantém o lugar dela, mas a extensão não mexe nela enquanto estiver
maximizada; ao ser desmaximizada, a divisão é reaplicada.

### Uma divisão por área de trabalho e por monitor

Cada divisão é uma lista ordenada de janelas, identificada por um par (área de
trabalho, monitor).

O GNOME desta máquina mantém as áreas de trabalho só no monitor principal. Nos
outros monitores as janelas aparecem em todas as áreas. Por isso a chave é:

*   monitor principal: (número da área, monitor);
*   demais monitores: ("todas", monitor).

O Mutter tem uma função que diz se a janela está em todas as áreas por causa do
monitor em que está, e é isso que separa esse caso da janela que o usuário fixou
de propósito.

A ordem da lista é a ordem em que as janelas entraram. Janela nova entra no fim.
O foco nunca muda a ordem. Ao ligar o tiling com janelas já abertas, a ordem
inicial é a ordem de criação das janelas.

### Quando a divisão é refeita

Só em mudanças de estrutura: janela criada, fechada, minimizada ou restaurada,
entrando ou saindo de tela cheia, maximizada ou desmaximizada, mudando de área
de trabalho ou de monitor, fim de um arrasto ou redimensionamento com o mouse,
mudança da área de trabalho do monitor (dock, barra, monitor conectado), troca
de lugar pelo teclado e alternância do Monocle.

Cada evento apenas marca a divisão afetada como suja. Um único recálculo roda
antes do próximo quadro e refaz só as divisões sujas. Vários eventos no mesmo
instante (um app que abre três janelas) geram um recálculo só.

A mudança de tamanho de uma janela nunca refaz a divisão. Isso evita o laço com
apps que arredondam o tamanho.

### Como um retângulo é aplicado

Para cada janela da divisão, em ordem:

1.  Pula a janela se ela está maximizada, se já está no retângulo pedido, ou se
    o usuário está arrastando-a neste momento.
2.  Guarda o retângulo atual da janela.
3.  Pede o retângulo novo com `move_resize_frame`.
4.  Inicia a animação do retângulo guardado até o novo.

A janela nova só recebe o primeiro pedido depois de desenhar seu primeiro
quadro. Pedir tamanho a uma janela que ainda não desenhou é um dos estados em
que uma chamada ao Mutter pode derrubar o Shell.

### Animação

O método escolhido usa duas propriedades públicas do ator da janela: translação
e escala.

1.  Logo depois de pedir o retângulo novo, o ator recebe uma translação e uma
    escala que fazem a janela aparecer exatamente no retângulo antigo.
2.  Translação e escala são levadas a zero e a um em 250 ms.

Não há cópia da janela, congelamento nem temporizador. Se a divisão mudar de
novo no meio de uma animação, a animação em curso é interrompida e a nova parte
do ponto em que a janela está na tela.

Ponto não resolvido: no Wayland o tamanho novo só vale quando o app responde. Se
a escala for aplicada antes da resposta, a janela aparece encolhida por um
instante. O plano é aplicar a escala no momento em que a janela muda de tamanho
de fato, e a translação imediatamente. É isso que a prova no Shell isolado
precisa mostrar.

O método atual de animação (que congela a janela com uma cópia) continua sendo
usado só onde já roda hoje: Meta+Esquerda/Direita com o tiling desligado.

### App que não aceita o tamanho

Quando uma janela da divisão muda de tamanho logo depois de um pedido da
extensão, a extensão compara o tamanho assumido com o lugar:

*   menor que o lugar: move a janela para o centro do lugar;
*   maior que o lugar: deixa presa ao canto de cima à esquerda do lugar.

É um movimento só de posição. Mover não muda o tamanho, então não gera outra
mudança de tamanho e não há laço. A divisão não é refeita.

### Monocle

Cada divisão tem um modo: BTree ou Monocle. Super+F, com o tiling ligado,
alterna o modo da divisão da janela em foco. No Monocle, todas as janelas da
divisão recebem o retângulo da área inteira, e a janela em foco é trazida para a
frente. Trocar entre elas é pelo foco normal do GNOME (Alt+Tab, clique). O
Monocle usa `move_resize_frame`; nenhuma janela é maximizada.

O modo de cada divisão vive só na memória e volta a BTree no login.

### Atalhos

Um único lugar decide o que cada atalho faz:

| Atalho | Tiling ligado | Tiling desligado |
|---|---|---|
| Super+F | alterna Monocle na divisão da janela em foco | maximizar nativo (como hoje) |
| Meta+Esquerda | troca a janela em foco com a anterior da lista | metade esquerda (como hoje) |
| Meta+Direita | troca a janela em foco com a próxima da lista | metade direita (como hoje) |
| Super+T | desliga o tiling | liga o tiling |

A troca é com a anterior ou a próxima da ordem da lista, não com a vizinha
geométrica. Na primeira e na última posição a troca dá a volta.

Os três primeiros já são atalhos do Mutter e continuam sendo interceptados como
hoje. Super+T é um atalho novo (a combinação estava livre), e atalho novo no GNOME exige um schema de
configuração na extensão. Esse schema tem uma chave só: a tecla do interruptor,
com Super+T como padrão.
O estado ligado ou desligado não é gravado.

### Arrasto com o mouse

Durante um arrasto ou redimensionamento com o mouse a extensão não mexe na
janela. Ao soltar, a divisão é reaplicada e a janela volta ao lugar. Se ela foi
solta em outro monitor, sai de uma divisão e entra no fim da outra.

### Gaps

O gap externo continua vindo da área de trabalho encolhida, como hoje. O cálculo
recebe a área de trabalho do monitor e aplica só o gap entre janelas. Os dois
usam a mesma constante de 12 px.

### Ajustes fora da extensão

*   `auto-maximize` do Mutter é desligado no `apply.sh`. Ligado, ele maximiza
    janelas grandes ao abrir, por cima da divisão.
*   `edge-tiling` fica como está. O encaixe por arrasto à borda continua
    existindo, e a divisão é reaplicada ao soltar.

### Ligar, desligar e iniciar

*   Ao carregar, a extensão não move nenhuma janela antes de o Shell avisar que
    terminou de iniciar. Só então monta as listas e reparte.
*   Desligar não move nada: as janelas ficam onde estão e a extensão para de
    escutar eventos de janela.
*   Todo tratador de evento roda dentro de uma proteção: um erro é registrado no
    log, com um prefixo fixo, e a divisão daquela vez é abandonada. As janelas
    ficam onde estavam.

## Alternatives Considered

### Alternativa A: Não fazer; usar Plasma ou COSMIC quando quiser tiling

*   **Pros**: nenhum código; o comportamento já existe de verdade nas duas
    sessões deste repositório.
*   **Cons**: o autor trabalha no GNOME e continuaria arrumando janelas à mão.
*   **Reason for Rejection**: Rejeitada pelo autor: ele usa muitas janelas no
    GNOME e quer o tiling nesta sessão.

### Alternativa B: Quadrantes por atalho dentro da `maximize-gaps`

*   **Pros**: cerca de 30 linhas; reaproveita o que já existe; não rastreia
    janelas e não aumenta o risco de queda.
*   **Cons**: um atalho por janela; a janela nova não ganha lugar sozinha.
*   **Reason for Rejection**: Rejeitada pelo autor: não serve para muitas
    janelas, que é o problema a resolver.

### Alternativa C: Forge

*   **Pros**: tiling em árvore pronto, com gaps; o repositório declara suporte ao
    GNOME 51.
*   **Cons**: não anima as janelas; está sem mantenedor.
*   **Reason for Rejection**: Rejeitada pelo autor: testada nesta máquina,
    derrubou o Shell 51 com falha de segmentação ao desmaximizar uma janela.

### Alternativa D: Pop Shell, PaperWM, Tiling Assistant e Tiling Shell

*   **Pros**: extensões prontas e mantidas por terceiros.
*   **Cons**: Pop Shell e PaperWM não têm versão publicada para o GNOME 51.
    Tiling Assistant e Tiling Shell têm, mas não fazem divisão automática em
    árvore; a Tiling Shell não foi testada.
*   **Reason for Rejection**: Rejeitadas pelo autor: nenhuma entrega BTree
    automático no GNOME 51.

### Alternativa E: Extensão nova, separada da `maximize-gaps`

*   **Pros**: dá para desligar o tiling pelo gerenciador de extensões sem perder
    os gaps.
*   **Cons**: as duas disputariam Super+F e Meta+Esquerda/Direita, e cada uma, ao
    ser desligada, apagaria o que a outra registrou; trocariam o mesmo método
    interno do Shell; o gap interno dependeria da outra estar ligada. O
    isolamento é parcial, porque as duas rodam no mesmo processo.
*   **Reason for Rejection**: Rejeitada pelo autor: escolheu um dono só para
    atalhos e gaps.

### Alternativa F: Super+F como maximizar nativo, sem Monocle próprio

*   **Pros**: nenhum código de Monocle; reaproveita o maximizar com gaps e cantos
    que já funciona. Foi o corte proposto pela escada do Ponytail.
*   **Cons**: só a janela em foco ocupa a área toda; difere do Plasma; depende da
    extensão de cantos; um caso extra ao desmaximizar depois de a divisão mudar.
*   **Reason for Rejection**: Rejeitada pelo autor: escolheu o Monocle próprio,
    igual ao do Krohnkite.

### Alternativa G: Monocle por maximizar de verdade

*   **Pros**: menos código que redimensionar todas as janelas.
*   **Cons**: a extensão passaria a maximizar e desmaximizar janelas, que é o
    caminho em que o Forge derrubou o Shell.
*   **Reason for Rejection**: Rejeitada por decisão de design: contraria a meta
    de a extensão nunca maximizar nem desmaximizar por conta própria.

### Alternativa H: Primeira versão sem animação, ou só com deslize de posição

*   **Pros**: o deslize de posição usa API pública e já roda hoje; menor risco.
    Foi o consenso da revisão do brainstorm.
*   **Cons**: o tamanho muda de uma vez; o efeito é mais pobre que o do Plasma.
*   **Reason for Rejection**: Rejeitada pelo autor: o efeito é requisito, e
    escolheu animar posição e escala.

### Alternativa I: Animar várias janelas com o método atual

*   **Pros**: é a transição nativa do Shell, com passagem suave entre o conteúdo
    antigo e o novo.
*   **Cons**: depende de três funções internas do Shell; só foi validada com uma
    janela por vez; com várias há uma cópia e um temporizador por janela sobre o
    mesmo estado interno, e uma janela pode ficar congelada.
*   **Reason for Rejection**: Rejeitada pelo autor: escolheu o método por
    posição e escala.

### Alternativa J: Estado do tiling que sobrevive ao logout, ou sempre desligado ao entrar

*   **Pros**: lembrar o estado evita religar; começar desligado impede que uma
    queda causada pelo tiling se repita no login seguinte.
*   **Cons**: lembrar exige uma chave de configuração a mais; começar desligado
    pede um atalho a cada login.
*   **Reason for Rejection**: Rejeitadas pelo autor: escolheu sempre ligado ao
    entrar, sem estado gravado.

### Alternativa K: App que não aceita o tamanho sai da divisão, ou fica preso ao canto

*   **Pros**: sair da divisão evita sobreposição; ficar preso ao canto não exige
    código nenhum.
*   **Cons**: sair da divisão refaz a divisão duas vezes e reage à mudança de
    tamanho, com risco de laço; preso ao canto deixa a sobra toda de um lado.
*   **Reason for Rejection**: Rejeitadas pelo autor: escolheu manter no lugar,
    centralizado.

### Alternativa L: Recalcular a divisão quando uma janela muda de tamanho

*   **Pros**: a divisão se ajustaria ao tamanho real de cada app.
*   **Cons**: terminais arredondam o tamanho em caracteres; cada ajuste geraria
    outra mudança de tamanho e a divisão entraria em laço.
*   **Reason for Rejection**: Rejeitada por decisão de design: a mudança de
    tamanho só centraliza a janela no lugar dela.

### Cortes da escada do Ponytail aceitos neste plano

*   **Quatro módulos viraram dois arquivos**: o cálculo puro e o `extension.js`.
*   **A extensão não é renomeada**: mantém `maximize-gaps@dotfiles`, com a
    documentação dizendo que passou a incluir o tiling.
*   **`auto-maximize` é desligado por uma linha fixa no `apply.sh`**, em vez de
    ligar e desligar junto com o tiling.
*   **A troca de lugar é com a anterior ou a próxima da lista**, em vez da
    vizinha geométrica.
*   **Nenhum estado gravado**: o schema da extensão tem só a tecla do
    interruptor.

--------------------------------------------------------------------------------

## Non-Functional Requirements

*   **Queda de sessão.** No Wayland, uma queda do Shell encerra a sessão com
    tudo aberto, e uma queda logo ao iniciar faz o GNOME desligar todas as
    extensões. As regras que reduzem esse risco são parte do design: nunca
    maximizar nem desmaximizar; não pedir tamanho a janela que ainda não
    desenhou; não mover nada antes de o Shell terminar de iniciar; todo tratador
    de evento protegido contra erro.
*   **Como voltar atrás.** Super+T desliga o tiling até o fim da sessão. Para
    desligar de vez sem editar código: `gnome-extensions disable
    maximize-gaps@dotfiles`, que leva os gaps junto. Se o Shell não abrir, o
    mesmo comando roda num terminal de texto (Ctrl+Alt+F3).
*   **Versões do GNOME.** A extensão declara só o GNOME 51. Em cada versão nova,
    ela só passa a declarar suporte depois de o teste no Shell isolado passar.

--------------------------------------------------------------------------------

## Detailed Implementation Plan

### Ordem de execução

A ordem importa, porque a meta de animação depende de um método que nunca rodou.

1.  **Prova da animação.** Escrever o roteiro do Shell isolado (arquivo 7) e uma
    versão mínima do `extension.js` que só repõe quatro janelas de teste em
    quadrantes e as anima por posição e escala. Critério para seguir: as quatro
    chegam aos retângulos pedidos, nenhuma fica com escala ou translação
    diferente do normal ao fim, e o log do Shell não mostra erro. Se não passar,
    parar e voltar ao autor com o que foi observado, antes de escrever o resto.
2.  **Cálculo.** Arquivos 1 e 6, com o teste passando fora do Shell.
3.  **Rastreamento, aplicação e atalhos.** Arquivos 2, 3 e 4, testados no Shell
    isolado com clientes reais.
4.  **Instalação e documentação.** Arquivos 5 e 8 a 13.
5.  **Sessão real.** Um logout e login, e as sete jornadas de uso conferidas à
    mão pelo autor.

### Target Files to Create/Modify

#### 1. `desktop/gnome/extensions/maximize-gaps@dotfiles/btree.js` (Create)

*   **Type / Scope**: módulo JavaScript puro, sem imports do GNOME.
*   **O que muda**: uma função exportada que recebe a quantidade de janelas, o
    retângulo da área e o gap, e devolve a lista de retângulos na ordem das
    janelas. É a regra de `src/layouts/btreelayout.ts` e da divisão em duas
    metades de `src/layouts/layoutpart.ts` do Krohnkite, com a proporção fixa em
    meio a meio. Leva no topo o aviso de direitos e a licença MIT do Krohnkite.
*   **Por quê**: é a única parte que dá para testar sem o Shell, e separá-la
    mantém a regra igual à do Plasma verificável.

```text
btreeRects(count, area, gap) -> [ {x, y, width, height}, ... ]   // count itens
  count 0 -> []
  count 1 -> [area]
  count 2 -> metade esquerda, metade direita
  count >= 3 -> árvore binária: o primeiro nível divide lado a lado, o seguinte
                em cima e embaixo, alternando; a parte primária de cada nó
                recebe a quantidade de janelas que o Krohnkite calcula
```

#### 2. `desktop/gnome/extensions/maximize-gaps@dotfiles/extension.js` (Modify)

*   **Type / Scope**: extensão do GNOME Shell.
*   **O que muda**: mantém as faixas que encolhem a área de trabalho e os
    atalhos de metade. Ganha o tiling:
    *   estado em memória: ligado ou desligado (começa ligado); uma lista
        ordenada de janelas por divisão; o conjunto de divisões em Monocle; o
        conjunto de divisões sujas; o retângulo pedido a cada janela;
    *   escuta dos eventos de estrutura listados no plano técnico, todos ligados
        e desligados juntos;
    *   o recálculo único antes do próximo quadro;
    *   a aplicação dos retângulos e a animação por posição e escala;
    *   a centralização da janela que assumiu um tamanho menor que o lugar;
    *   a tabela de atalhos: com o tiling ligado, Super+F alterna Monocle e
        Meta+Esquerda/Direita trocam a janela de lugar na lista; com o tiling
        desligado, Super+F volta ao tratador nativo do Mutter e
        Meta+Esquerda/Direita voltam às metades de hoje;
    *   o registro de Super+T pelo schema (arquivo 3);
    *   proteção contra erro em todo tratador, com registro no log sob o prefixo
        `maximize-gaps:`;
    *   quando a variável de ambiente `MAXIMIZE_GAPS_DEBUG` existe, uma linha de
        log por divisão aplicada, com os retângulos pedidos. É o que o roteiro
        do Shell isolado lê.
*   **Por quê**: é aqui que o tiling acontece, e é a extensão que já é dona dos
    atalhos e dos gaps.
*   **Uso de API interna**: o tiling lê um único campo interno do Shell, para
    saber se o Shell ainda está iniciando no momento em que a extensão carrega.
    Se o campo não existir numa versão futura, a extensão trata como "já
    iniciou". O restante do tiling usa só API pública.

```text
estado
  tiling: bool = true
  listas: Map<chave, janela[]>        chave = (área | "todas", monitor)
  monocle: Set<chave>
  sujas: Set<chave>
  pedidos: Map<janela, retângulo>

evento de estrutura -> sujas.add(chave); agenda um recálculo (se não há um)

recálculo
  para cada chave suja:
    janelas = listas[chave] sem as minimizadas e sem as em tela cheia
    rets = monocle.has(chave) ? área inteira para todas
                              : btreeRects(janelas.length, área, GAP)
    para cada janela: aplica(janela, ret)

aplica(janela, ret)
  pula se maximizada, se em arrasto, ou se já está em ret
  antigo = retângulo atual
  pedidos[janela] = ret
  move_resize_frame(ret)
  anima de antigo até ret

janela mudou de tamanho
  se há pedidos[janela]: centraliza ou prende ao canto dentro do pedido
  (nunca marca a divisão como suja)
```

#### 3. `desktop/gnome/extensions/maximize-gaps@dotfiles/schemas/org.gnome.shell.extensions.maximize-gaps.gschema.xml` (Create)

*   **Type / Scope**: schema de configuração do GNOME.
*   **O que muda**: uma chave, `toggle-tiling`, do tipo lista de atalhos, com
    `<Super>t` como padrão.
*   **Por quê**: o Shell só registra um atalho novo de extensão a partir de uma
    chave de schema.

#### 4. `desktop/gnome/extensions/maximize-gaps@dotfiles/metadata.json` (Modify)

*   **Type / Scope**: metadados da extensão.
*   **O que muda**: a descrição passa a citar o tiling; entra o nome do schema;
    entra a lista de modos de sessão com a tela de bloqueio incluída.
*   **Por quê**: sem o modo da tela de bloqueio, o GNOME desliga a extensão a
    cada bloqueio de tela e a religa ao desbloquear. Isso apagaria a ordem das
    janelas e os modos Monocle, e religaria o tiling mesmo se o autor o tivesse
    desligado com Super+T. Com o modo incluído, a extensão continua carregada
    durante o bloqueio. Ela não mostra nada na tela de bloqueio.

#### 5. `.gitignore` (Modify)

*   **Type / Scope**: configuração do Git.
*   **O que muda**: ignora `gschemas.compiled` dentro de `desktop/gnome/extensions/`.
*   **Por quê**: a extensão é instalada por symlink, então o schema compilado é
    gerado dentro do repositório e não deve ser versionado.

#### 6. `desktop/gnome/tests/btree.test.mjs` (Create)

*   **Type / Scope**: teste do cálculo, rodado com `gjs -m`, sem o Shell.
*   **O que muda**: para 1 a 8 janelas, numa área de 1896×1024 com gap de 12,
    compara o resultado de `btreeRects` com os retângulos esperados, com
    tolerância de 1 px. Os retângulos esperados são gerados uma vez, rodando o
    código original do Krohnkite sobre a mesma área, e ficam escritos no próprio
    arquivo. Confere também, para cada caso, que nenhum retângulo se sobrepõe a
    outro e que nenhum sai da área.
*   **Por quê**: é a prova de que a regra é a mesma do Plasma, e é o que pega um
    erro de porte sem precisar de logout.

#### 7. `desktop/gnome/tests/headless.sh` (Create)

*   **Type / Scope**: roteiro de teste no Shell isolado.
*   **O que muda**: sobe um GNOME Shell sem tela, com um ou dois monitores
    virtuais, numa sessão de barramento própria e com pastas próprias de sessão
    e de configuração, só com esta extensão habilitada e a variável de depuração
    ligada. Abre N janelas de teste, espera, e imprime os retângulos que a
    extensão pediu e os que as janelas assumiram. Sai com erro se o log do Shell
    tiver erro da extensão. Encerra o Shell ao fim.
*   **Por quê**: cada mudança no `extension.js` exigiria logout e login para ser
    testada na sessão real. Este roteiro também é o teste a repetir em cada
    versão nova do GNOME. A pasta de sessão própria é obrigatória: sem ela o
    Shell de teste deixa um marcador na sessão real e o GNOME desliga todas as
    extensões no login seguinte, como aconteceu durante o desenvolvimento dos
    gaps.
*   **Limite**: o Shell isolado não tem a dock, o Blur my Shell nem a extensão
    de cantos, e não reproduz monitores físicos. Esses casos ficam para a
    conferência à mão na sessão real.

#### 8. `desktop/gnome/maximize-gaps.sh` (Modify)

*   **Type / Scope**: script de instalação da extensão.
*   **O que muda**: compila o schema da extensão antes de habilitá-la; o
    cabeçalho passa a descrever o tiling e o Super+T.
*   **Por quê**: sem o schema compilado a extensão falha ao carregar. Foi o erro
    que impediu o Forge de ligar na primeira tentativa nesta máquina.

#### 9. `desktop/gnome/apply.sh` (Modify)

*   **Type / Scope**: script de preferências do GNOME.
*   **O que muda**: desliga `auto-maximize` do Mutter; o comentário da linha do
    Super+F passa a dizer que, com o tiling ligado, ele alterna o Monocle.
*   **Por quê**: com `auto-maximize` ligado, o Mutter maximiza janelas grandes
    ao abrir, por cima da divisão.

#### 10. `desktop/gnome/verify.sh` (Modify)

*   **Type / Scope**: conferências chamadas por `./install.sh verify`.
*   **O que muda**: três conferências novas: o schema da extensão está
    compilado; `auto-maximize` está desligado; o teste do cálculo (arquivo 6)
    passa. O título da conferência existente da extensão deixa de dizer só
    "Meta+F com gaps".
*   **Por quê**: são as três condições sem as quais o tiling não funciona numa
    instalação nova.

#### 11. `desktop/gnome/install.sh` (Modify)

*   **Type / Scope**: instalador do GNOME.
*   **O que muda**: o título do passo 4 cita o tiling; a mensagem final deixa de
    dizer que o tiling não está configurado.
*   **Por quê**: as duas frases ficariam erradas.

#### 12. `desktop/gnome/README.md` (Modify)

*   **Type / Scope**: documentação do GNOME.
*   **O que muda**: a linha do `maximize-gaps.sh` na tabela de scripts; o item
    "Tiling" da seção de diferenças, que hoje diz "não configurado"; o item
    "Gaps"; uma nota curta sobre como desligar (Super+T e o comando de
    desabilitar) e sobre o teste no Shell isolado antes de declarar suporte a
    uma versão nova do GNOME.
*   **Por quê**: é onde o repositório descreve o que cada script faz e em que o
    GNOME difere do Plasma e do COSMIC.

#### 13. `README.md` (Modify)

*   **Type / Scope**: documentação da raiz, tabela de atalhos.
*   **O que muda**: a coluna GNOME da linha do Meta+F; linhas novas para Meta+T
    e para Meta+Esquerda/Direita.
*   **Por quê**: a tabela é a referência dos atalhos nos três desktops.

#### 14. `docs/designs/tiling-btree-gnome.md` (Create)

*   **Type / Scope**: documento de design.
*   **O que muda**: este documento, na forma final.
*   **Por quê**: é onde as regras do autor pedem que a spec fique.

### Arquivos que não mudam

*   `desktop/gnome/extensions.sh` e `desktop/gnome/panel-text.sh`: o tiling não
    acrescenta extensão de terceiros nem mexe na extensão de texto da barra.
*   `deploy.sh` e o `install.sh` da raiz: quem instala extensões do GNOME é o
    `desktop/gnome/install.sh`.
*   `concepts_brief.md` e `design_draft.md`: são rascunhos de trabalho, fora do
    escopo da implementação.
