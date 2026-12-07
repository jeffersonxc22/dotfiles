# Tiling automático em BTree no GNOME

* **Author:** Jefferson Xenofonte
* **Date:** 2026-12-02

## Overview

A ideia é ter no GNOME o tiling automático que o Krohnkite faz no Plasma: com o
tiling ligado, as janelas de cada área de trabalho e de cada monitor são
dispostas sozinhas pela regra do layout BTree. Uma janela ocupa tudo, duas ficam
em metades, três ficam com metade à esquerda e duas empilhadas à direita, quatro
ficam em quadrantes iguais, e cinco ou mais seguem a mesma árvore binária.

O usuário é uma pessoa só, em uso pessoal, no GNOME Shell 51.1 sobre Wayland com
vários monitores. O código viveria em `desktop/gnome/` deste repositório.

O problema, nas palavras do autor: ele trabalha com muitas janelas abertas e
precisa de um gerenciador de tiling para isso, com o efeito de animação quando
as janelas mudam de lugar. Maximizar com gaps e as duas metades já funcionam,
mas só cobrem uma e duas janelas e exigem um atalho por janela.

## Analysis

Sete revisores sem contexto da conversa leram a hipótese. O que segue é a
síntese, sem repetições.

**O problema ainda não foi declarado.** A hipótese descreve uma solução. Não há
uma situação concreta de trabalho em que o que existe hoje falha, nem critério
de sucesso, nem limite de manutenção aceito. "O mesmo comportamento do
Krohnkite" serve ao mesmo tempo de justificativa e de teste de aceite, e não diz
quando parar. O mesmo comportamento já existe de verdade no Plasma e no COSMIC
deste repositório.

**As 60 linhas do BTree são a parte barata.** A regra de retângulos é uma função
pura. O custo e o risco estão em rastrear janelas: criada, fechada, minimizada,
em tela cheia, maximizada, movida de área ou de monitor, monitor conectado ou
removido, arrasto e redimensionamento com o mouse. O Krohnkite recebe do KWin a
lista ordenada de janelas; no GNOME a extensão teria de manter essa lista
sozinha, por área e por monitor. Foi nessa camada que o Forge derrubou o Shell,
não no cálculo.

**"O KWin impõe, o GNOME só pede" está errado.** No Wayland o KWin também só
envia um pedido de tamanho e também respeita o tamanho mínimo do app. O usuário
já convive com isso no Plasma. O risco real é outro: quando e com quais chamadas
a extensão mexe no Mutter. Um erro em JavaScript só marca a extensão com erro.
Uma chamada ao Mutter num estado em transição (janela sem o primeiro quadro,
janela sendo fechada, maximizar ou desmaximizar no meio de uma animação) derruba
o Shell, e no Wayland isso encerra a sessão com tudo o que estava aberto.

**Choque com o que já existe.** A extensão `maximize-gaps@dotfiles` já é dona de
Meta+Esquerda/Direita, dos gaps externos e da animação, e o `apply.sh` liga
Super+F ao maximizar. Uma segunda extensão criaria dois donos:

- ao ser desligada, cada uma apagaria o handler de atalho da outra;
- as duas trocariam o mesmo método interno do Shell, e desligar uma desfaria a
  troca da outra;
- o gap externo já vem da área de trabalho encolhida; somado de novo viraria
  24 px, e não somado deixaria o tiling dependente da outra extensão em silêncio;
- o Mutter tem `auto-maximize` e `edge-tiling` ligados por padrão, que maximizam
  janelas grandes ao abrir e encaixam por arrasto por cima da árvore.

**Termos que a hipótese não define.** A ordem das janelas (criação, foco ou
empilhamento); onde entra a janela nova; se o atalho vale para tudo, por área ou
por monitor; se o estado ligado sobrevive ao logout; o que é "janela normal"; o
que o Monocle faz com as outras janelas. Além disso, `workspaces-only-on-primary`
está no padrão (ligado): nos monitores secundários as janelas aparecem em todas
as áreas, então "por área e por monitor" só vale no monitor principal.

**A primeira versão pode não ser usável.** Sem trocar janelas de lugar, a ordem
fica presa à ordem em que as janelas abriram, e não há como pôr uma janela
específica na metade esquerda. Um revisor sugere incluir "trocar com a vizinha"
e "promover para a primeira" pelo teclado já na primeira versão.

**Apps que não aceitam o tamanho.** Consenso: pedir o tamanho uma vez e aceitar
o resultado. Nunca recalcular o layout a partir da mudança de tamanho da própria
janela que a extensão acabou de redimensionar: terminais arredondam pela grade
de caracteres e isso vira um laço.

**Animação de várias janelas.** O método usado hoje congela cada janela com uma
cópia e depende de funções internas do Shell. Só foi validado com uma janela por
vez. Com várias, há uma cópia e um temporizador por janela disputando o mesmo
estado interno, e um segundo layout antes do fim do primeiro pode deixar uma
janela congelada. Consenso: fora da primeira versão, ou só o deslize de posição,
que usa API pública.

**Teste e recuperação.** Uma extensão que move todas as janelas ao ligar é o
cenário em que uma queda logo no login faz o GNOME desligar todas as extensões.
Proposta em três camadas: o cálculo dos retângulos num arquivo puro, testado
fora do Shell contra o original; um Shell isolado e sem tela com clientes reais,
em pasta de sessão própria; e a sessão real com o tiling desligado por padrão,
sem mover nada ao carregar.

**Manutenção.** A `maximize-gaps` já depende de seis a sete funções internas do
Shell. Se o tiling usar só API pública e nunca chamar maximizar ou
desmaximizar, ele não acrescenta nenhuma, e o custo estimado é de uma a duas
horas por versão semestral do GNOME. Com animação de várias janelas, o custo
passa a ser alto e recorrente.

**Resultado ideal.** As janelas se arrumam sozinhas como no Plasma, sem nenhuma
chamada ao Mutter que possa derrubar a sessão e sem nenhuma função interna nova
do Shell. O caminho para chegar perto disso é: cálculo puro, layout disparado só
por eventos estruturais e adiado para um único recálculo por quadro, e nenhuma
janela maximizada de verdade pela extensão.

*Limite da revisão:* um revisor não conseguiu ler o código do Shell 51 e o que
disse sobre o funcionamento interno da animação é inferência. A parte sobre
`_prepareAnimationInfo` foi conferida à parte no código do GNOME 51.1.

## Goals vs. Non-Goals

* **In-Scope Goals (as duas primeiras decididas pelo autor; as demais sugeridas):**
  * Tiling automático para muitas janelas, por área de trabalho e por monitor.
  * Animação quando as janelas mudam de lugar e de tamanho, já na primeira
    versão.
  * Mesma regra de retângulos do BTree do Krohnkite, conferida por casos de 1 a
    8 janelas.
  * Layout só em eventos estruturais, com um recálculo por quadro.
  * Ordem estável das janelas; o foco nunca reordena.
  * Regra escrita de quais janelas entram: janelas normais, sem janela-mãe, que
    aceitam redimensionar, fora de listas de exclusão.
  * Janela maximizada, em tela cheia ou minimizada sai do layout enquanto
    estiver assim; a extensão nunca maximiza nem desmaximiza.
  * Monocle aplicado por redimensionamento, não por maximizar.
  * Um único dono para Super+F, Meta+Esquerda/Direita, gaps e animação.
  * Tiling desligado por padrão no login, com interruptor e registro em log.
* **Out-of-Scope Non-Goals (sugeridas):**
  * Animar várias janelas com as funções internas do Shell usadas hoje.
  * Os 500 ms de animação e os 20 px embaixo do Plasma.
  * Foco que segue o mouse e ponteiro que segue o foco.
  * Arrastar com o mouse para trocar, mudar proporção e definir master.

## Alternatives Weighed

* **Não fazer; usar Plasma ou COSMIC quando quiser tiling.** Opção padrão de um
  revisor. Rejeitada pelo autor: ele usa muitas janelas no GNOME e quer o tiling
  nesta sessão.
* **Quadrantes por atalho dentro da `maximize-gaps` (cerca de 30 linhas).**
  Recomendada por dois revisores. Rejeitada pelo autor: exige um atalho por
  janela e não encaixa a janela nova sozinha, o que não serve para muitas
  janelas.
* **Primeira versão sem animação, ou só com deslize de posição.** Consenso dos
  revisores. Rejeitada pelo autor: o efeito é requisito.
* **Tiling Shell com layouts fixos.** Tem versão para o GNOME 51. Não tem árvore
  automática. Não foi testada. Em aberto.
* **Forge.** Rejeitada pelo autor: testada nesta máquina, derrubou o Shell 51
  com falha de segmentação ao desmaximizar uma janela; também não anima.
* **Pop Shell e PaperWM.** Rejeitadas pelo autor: sem versão publicada para o
  GNOME 51.
* **Tiling Assistant.** Rejeitada pelo autor: não faz tiling automático em
  árvore.
* **Extensão nova, separada da `maximize-gaps`.** Era a hipótese inicial.
  Rejeitada por seis dos sete revisores: dois donos dos mesmos atalhos e do
  mesmo método interno, e nenhum isolamento real, porque as duas rodam no mesmo
  processo. Um revisor mantém as duas, para uma falha do tiling não levar os
  gaps. Em aberto.
* **Monocle por maximizar de verdade.** Rejeitada na revisão: passa pelo mesmo
  caminho da queda do Forge.
* **Animar várias janelas com o método atual já na primeira versão.** Rejeitada
  na revisão: só validado com uma janela e dependente de funções internas.
* **Recalcular o layout quando uma janela muda de tamanho.** Rejeitada na
  revisão: laço com apps que arredondam o tamanho.

## Key Decisions & Staging for Next Steps

**Decididas pelo autor**

1. **Fazer.** Motivo: uso diário com muitas janelas.
2. **Com animação na primeira versão.** O efeito é requisito.

**Propostas para o draft (recomendação da revisão e do assistente; o autor ainda
não confirmou uma a uma)**

3. **Como animar sem o risco apontado.** A objeção dos revisores era ao método
   atual, que congela a janela e depende de funções internas do Shell. A saída
   proposta é animar com API pública: depois de redimensionar, a janela é
   desenhada por um instante com a posição e a escala do retângulo antigo e
   desliza até o novo. Não há cópia da janela, nem congelamento, nem
   temporizador por janela, e funciona igual para uma ou para dez. O conteúdo
   aparece esticado durante a transição. Isto ainda não foi testado; o primeiro
   passo da implementação é prová-lo no Shell isolado com quatro janelas, antes
   de escrever o resto.
4. **Uma extensão só.** O tiling entra na extensão que já é dona dos gaps e dos
   atalhos, em módulos: cálculo puro dos retângulos, rastreamento de janelas,
   gaps e animação.
5. **App que não aceita o tamanho.** Pede-se uma vez; a janela fica no lugar
   reservado, presa ao canto, e o layout não é refeito por causa dela.
6. **Alcance e estado.** Uma lista de janelas por área de trabalho e por
   monitor. O interruptor vale para tudo e o estado sobrevive ao logout. Ao
   carregar, a extensão não move nada antes de o Shell terminar de iniciar.
7. **Atalhos com o tiling ligado.** Super+F alterna Monocle; Meta+Esquerda e
   Meta+Direita trocam a janela em foco com a vizinha, o que resolve a falta de
   reordenação. Com o tiling desligado, os três continuam como hoje.
   `auto-maximize` fica desligado enquanto o tiling está ligado. Janela
   arrastada com o mouse volta ao lugar ao ser solta.
8. **Gaps.** 12 px uniformes, uma constante só.
9. **Manutenção.** O tiling usa só API pública e nunca maximiza nem
   desmaximiza janelas. Em cada versão nova do GNOME, fica desligado até o
   teste no Shell isolado passar.
10. **Critério de abandono.** Em aberto: o autor considerou a pergunta
    irrelevante. A revisão sugere registrar pelo menos que uma queda de sessão
    causada pelo tiling o desliga até a causa ser achada.
