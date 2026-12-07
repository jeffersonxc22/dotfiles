# Revisão consolidada: Tiling automático em BTree no GNOME

*   **Alvo:** `docs/designs/tiling-btree-gnome.md` (design: linhas 1 a 488; plano de
    implementação: linhas 489 a 711)
*   **Data:** 2026-12-02
*   **Modo:** fluxo completo sem paradas, estágios 5 a 9
*   **Revisores:** 10 execuções, todas concluídas; nenhuma falhou

## Resultado

O design não está pronto para implementar. A direção geral não foi contestada:
nenhum revisor disse que o tiling não deve ser feito, nem que a arquitetura de
dois arquivos está errada. Os problemas se concentram em cinco pontos, cada um
apontado por três ou mais revisores independentes:

1.  o mecanismo da animação, como descrito, está errado no Wayland;
2.  a prova da animação não consegue observar o que precisa provar;
3.  a proteção contra queda não cobre o tipo de queda que motivou o projeto;
4.  o documento afirma que o Super+F já é interceptado, e não é;
5.  o modelo de listas por área e por monitor deixa o ciclo de vida das janelas
    sem regra.

O estágio 8 acrescenta uma leitura de conjunto: boa parte dos mais de 60 pedidos
nasce de cinco escolhas de escopo. Cortá-las elimina mais achados do que
especificá-las. Três dessas escolhas foram feitas pelo autor no draft, então
voltam a ele como decisões (seção "Decisões do autor").

| Estágio | Relatório | Blocker | Major | Nit |
|---|---|---|---|---|
| 5. Zoom out inicial | `zoom_out_report.md` | 0 | 10 | 8 |
| 6. Compreensão | `comprehension_report.md` | 0 | 15 | 12 |
| 7. Crítica do design | `critic_report.md` | 2 | 32 | 22 |
| 8. Zoom out intermediário | `intermediate_zoom_out_report.md` | 0 | 4 | 2 |
| 9. Prontidão para implementar | `implementation_readiness_report.md` | 1 | ~45 | ~30 |

Os números somam repetições: o mesmo problema aparece em vários estágios. As
tarefas abaixo já estão sem repetição.

## Ressalvas sobre a própria revisão

*   **Dois achados do estágio 7 são parcialmente falsos.** Os revisores de design
    e de estrutura leram só as linhas 1 a 488. O bloqueio da tela de bloqueio e
    "falta a lista de arquivos e a validação" já estavam respondidos no plano
    de implementação. O que sobra de verdadeiro é que o design não diz nada
    sobre a tela de bloqueio, e duas consequências que o plano não cobria (C2).
*   **O estágio 8 errou a regra do BTree.** Propôs "a parte primária recebe
    `floor(n/2)` janelas" e pediu conferência. Conferido contra o
    `btreelayout.ts`: com 6 janelas o Krohnkite põe 2 à esquerda e 4 à direita.
    A regra precisa ser a do cálculo original (C6).
*   **Um revisor do estágio 9 não pôde ler o código do Shell.** O que diz sobre
    nomes de funções internas do Shell e do Mutter está marcado como "não
    verificado" no relatório dele.

## Tarefas consolidadas

### 🔴 Blocker

**C1. Corrigir a afirmação sobre o Super+F e desenhar a troca do tratador.**
A linha 316 diz que os três atalhos "continuam sendo interceptados como hoje".
Hoje a extensão intercepta só `toggle-tiled-left` e `toggle-tiled-right`; o
Super+F é o `toggle-maximized` nativo. Interceptá-lo é trabalho novo. O design
precisa dizer: o tratador do Super+F é registrado ao ligar o tiling e removido
ao desligar, devolvendo o atalho ao Mutter; e `disable()` sempre o repõe. A meta
"nunca maximiza nem desmaximiza" também é falsa hoje, porque o código das
metades chama desmaximizar; reescrever para "o tiling nunca...", ou rever esse
código. Depende das decisões D1 e D2.

**C2. Tratar a tela de bloqueio e a inicialização no design.**
Levar para o plano técnico a decisão que hoje só está no arquivo 4 (a extensão
fica ativa na tela de bloqueio). Acrescentar o que o plano não cobre: se a
extensão for religada depois de o Shell já ter iniciado, o aviso de "iniciou"
não vem de novo, então a espera só vale quando o Shell ainda está iniciando;
dar o nome do campo e do sinal usados.

**C3. Criar a seção de riscos e mitigações.**
O padrão exige. Reunir ali o que está espalhado: queda de sessão, animação não
provada, convivência com a extensão de cantos, limite de janelas (o que
acontece acima de 8), e uma linha sobre segurança. Incluir o plano B da
animação e o critério de abandono (decisão D5).

### 🟡 Major

**C4. Reescrever a animação como uma regra única.**
*   No Wayland o Mutter aplica a posição nova junto com o tamanho novo, quando o
    app responde. Aplicar a translação antes disso faz a janela saltar para
    longe durante a espera. Translação e escala devem ser aplicadas juntas, no
    momento em que a moldura muda de fato.
*   O ator da janela inclui sombra e decoração; o cálculo precisa converter
    entre o retângulo da moldura e o do ator, e fixar o ponto de pivô da
    escala.
*   Ponto de partida de uma animação interrompida: o retângulo visível na tela,
    calculado a partir da translação e da escala em curso.
*   A extensão não anima janelas que o próprio Shell está animando: a que
    acabou de abrir, de desminimizar, de desmaximizar ou de sair da tela cheia.
    Essas recebem o retângulo direto.
*   Ao desligar (Super+T, `disable()`, bloqueio), repor translação zero e escala
    um em toda janela e cancelar as transições.
*   Casos a escrever: só a posição muda; o app nunca responde; o app assume
    tamanho diferente do pedido.

**C5. Refazer a prova da animação.**
*   Um Shell sem tela não mostra um defeito visual de um instante. A prova
    precisa de um Shell visível e isolado, com critério escrito.
*   O critério atual ("escala e translação normais ao fim") não tem de onde ser
    lido: o log só registra os retângulos pedidos.
*   Cobrir: app Wayland, app X11, app que desenha a própria barra, abrir e
    desminimizar uma janela, e a extensão de cantos ligada.
*   Dizer quais clientes são usados, onde mora o protótipo (o `extension.js` do
    repositório está ligado por symlink à sessão real; substituí-lo deixaria a
    sessão sem gaps), e os parâmetros do roteiro.
*   Depende da decisão D6.

**C6. Escrever a regra do BTree no documento.**
A meta fala de 1 a 8 janelas, a tabela vai até 5, e para o resto o texto remete
ao "que o Krohnkite calcula". Escrever o cálculo original (não a simplificação
`floor(n/2)`), com o repositório e o commit de origem, a tabela completa de 1 a
8, o que acontece acima de 8, como o gap é descontado, o arredondamento para
inteiros, e uma tolerância única de 1 px. Com a regra escrita, os valores
esperados do teste saem dela, sem precisar rodar o código do Krohnkite fora do
KWin.

**C7. Corrigir a recuperação após erro e após queda.**
*   A proteção contra erro só pega erro de JavaScript. A queda do Forge foi
    dentro do Mutter. A meta "um erro no tiling não encerra a sessão" promete
    mais do que o plano entrega.
*   `gnome-extensions disable` fala com o Shell em execução; se o Shell não
    abre, não funciona. O comando certo num terminal de texto é
    `gsettings set org.gnome.shell disable-user-extensions true`.
*   Calcular todos os retângulos antes de aplicar o primeiro, para não deixar a
    divisão meio aplicada.
*   Depois de um erro, limpar a marca de pendente, para o erro não se repetir a
    cada quadro.
*   Depende da decisão D4.

**C8. Trocar o modelo de listas por uma ordem por janela e recálculo completo.**
O índice do monitor muda quando um monitor é conectado ou removido, e a lista de
um passaria a valer para outro. O evento de mudança de monitor não informa a
divisão de origem. Minimizar e tela cheia não têm regra de volta. A saída
proposta pelos estágios 7 e 8: uma ordem única por janela (começando pela ordem
de criação, alterada só pela troca por teclado) e, a cada recálculo, agrupar as
janelas pela chave atual de cada uma e reavaliar quem entra. Com isso:
*   a janela nova entra no primeiro quadro desenhado, não na criação;
*   janelas que já existem quando a extensão liga contam como desenhadas;
*   a chave vem da própria janela (o Mutter diz se ela está em todas as áreas
    por causa do monitor), sem depender de uma configuração que o `apply.sh`
    não fixa;
*   o estado por janela é liberado quando a janela é fechada.

**C9. Desligar o encaixe por arrasto à borda.**
O plano deixa `edge-tiling` ligado. A janela encaixada fica num estado de meia
maximização: ou é pulada e fica por cima das outras, ou a extensão mexe nela,
que é onde o Forge derrubou o Shell. Uma linha no `apply.sh`, como o
`auto-maximize`.

**C10. Fechar os casos de borda dos atalhos.**
O que Super+F e Meta+Esquerda/Direita fazem, com o tiling ligado, quando o foco
está num diálogo, numa janela solta ou em lugar nenhum; quando a janela em foco
está maximizada; e, se o Monocle ficar, o que a troca de lugar faz dentro dele e
o que acontece ao desligar o tiling com uma divisão em Monocle.

**C11. Resolver as inconsistências da janela que recusa o tamanho.**
A tabela de escolhas diz "centralizado", o texto diz "preso ao canto se maior".
"Logo depois de um pedido" não tem prazo e o registro de pedidos nunca é limpo.
Uma janela centralizada nunca está "no retângulo pedido" e seria pedida de novo
a cada recálculo: comparar com o pedido guardado. Excluir janelas maximizadas,
em tela cheia ou em arrasto. Avaliar por eixo. Depende da decisão D3.

**C12. Completar o plano de implementação.**
*   Ordem: o schema e o `.gitignore` são usados no passo 3 mas só entram no
    passo 4.
*   Arquivo 2: listar o que entra em `disable()`; nomear a forma de agendar o
    recálculo e como é cancelado; reescrever o cabeçalho do arquivo, que hoje
    diz "sem tiling".
*   Reusar o que já existe no código: a tolerância e a função de comparação, a
    duração e a curva da animação; e dizer se as metades atuais passam a usar o
    cálculo novo, para não haver duas regras de "metade".
*   Dar os nomes e valores exatos: campo do metadata, modos de sessão, caminho e
    tipo do schema, chamada de registro do atalho, padrão do `.gitignore`,
    linhas novas do `apply.sh` e do `verify.sh`, comando de compilação do
    schema e a conferência dos comandos no `maximize-gaps.sh`.
*   Documentação: os arquivos de teste na tabela do README do GNOME; o conteúdo
    das colunas Plasma e COSMIC nas linhas novas do README da raiz (no COSMIC,
    Meta+T abre o terminal); a contagem de etapas do instalador no README da
    raiz, que já está errada.
*   Critério de pronto para os passos 3 e 4, com os cenários a testar.

**C13. Calibrar a meta de "só API pública".**
A extensão já depende de sete funções internas do Shell (as faixas e a animação
atual), e o tiling usa a área útil que vem delas. Escrever o que é verdade: o
código novo do tiling usa API pública, com as exceções nomeadas.

**C14. Dar o motivo técnico de cada alternativa rejeitada.**
Oito alternativas dizem só "o autor escolheu X". O padrão pede a troca que
decidiu a escolha. A lista de cortes do Ponytail está dentro de "Alternativas"
sem ser uma alternativa, e usa um termo que o documento não define.

### 🟢 Nit

**C15. Termos.** "Área de trabalho" tem três sentidos (espaço virtual, área útil
do monitor, tipo de janela); "divisão" tem dois (o grupo de janelas e o arranjo);
"uma sobre a outra" tem dois (empilhadas e sobrepostas); a mesma tecla é chamada
de Super e de Meta. Definir "Shell isolado", "extensão de cantos" (Rounded
Window Corners Reborn), Krohnkite e os termos do processo.

**C16. Frases que deixaram de ser verdade.** "Desligado, tudo se comporta como
hoje" não vale com `auto-maximize` desligado de vez. "O foco nunca muda a ordem"
precisa dizer que a troca por teclado muda.

**C17. Estrutura do documento.** Ordem das seções; títulos em dois idiomas;
links para o código do Krohnkite e do Forge; o pseudocódigo que repete a prosa;
o arquivo 14, que é o próprio documento marcado como "criar"; os rascunhos e
relatórios na raiz do repositório, que o plano precisa dizer se são apagados ou
ficam fora do commit.

**C18. Detalhes menores.** Critério numérico para "movimento visível"; o
non-goal dos 500 ms e dos 20 px, que não diz o que fica fora; a curva da
animação; o recálculo quando a dock some e reaparece.

## Decisões do autor

Estas têm mais de uma resposta defensável. Cada uma muda o tamanho do design.

| # | Decisão | O que os revisores disseram |
|---|---|---|
| D1 | Manter ou cortar o interruptor Super+T | Estágios 5 e 8: cortar; é o maior custo que não vem do problema, e mantê-lo mantém as metades com a animação antiga e a chamada a desmaximizar. Estágio 5 (outro revisor): manter e acrescentar uma chave para desligar de vez sem perder os gaps. Estágio 8: se ficar, dá para evitar o schema reaproveitando um atalho do Mutter que o repositório não usa. |
| D2 | Monocle próprio na primeira versão, ou depois | Estágio 8: adiar; o problema declarado não pede, e acrescentar depois não muda a arquitetura. Mantê-lo exige C1 inteiro e os casos de C10. |
| D3 | Janela que recusa o tamanho: centralizar ou deixar no canto | Estágio 8: deixar no canto, que é o que o Wayland já faz sem código; elimina C11. A sobra num terminal é menor que um caractere. |
| D4 | Defesa contra queda repetida no login | Estágios 5 e 7: um marcador de sessão; se a anterior não terminou limpa, o tiling começa desligado. Estágio 8: recusar; numa máquina pessoal o comando de recuperação basta, e o marcador dá alarme falso após falta de energia. |
| D5 | Plano B da animação e critério de abandono | Estágios 5, 7 e 8: se a prova falhar, fica só o deslize de posição, e isso não bloqueia o resto. Critério de abandono sugerido: uma queda de sessão atribuída ao tiling desliga a extensão até haver diagnóstico. |
| D6 | Prova da animação: roteiro automatizado sem tela, ou Shell visível conferido à mão | Estágio 8: Shell visível, conferência à mão, e cortar a automação. Estágio 9: se o roteiro ficar, precisa registrar escala e translação e comparar retângulos. |

## Matriz de rastreabilidade

| Tarefa | Estágio 5 | Estágio 6 | Estágio 7 | Estágio 8 | Estágio 9 |
|---|---|---|---|---|---|
| C1 Super+F | I5 | #17 | design (atalhos); estrutura (l. 316) | indispensável 6 | código (Blocker); prontidão (arq. 2) |
| C2 Bloqueio de tela | | | design (Blocker) | indispensável 12; falso positivo parcial | código (campo sem nome) |
| C3 Riscos | Z3, Z5 | #21 | estrutura (Blocker); design (plano B) | indispensável 1 | |
| C4 Animação | I4 | #1, #3 | design (4 achados) | indispensável 2, 3 | prontidão (animação); código (disable) |
| C5 Prova | Z3 | #2, #15 | | achado novo (arq. 7) | prontidão (passo 1, arq. 7); código; escrita #4, #5 |
| C6 Regra do BTree | Z6 | #4, #5 | estrutura; escrita #2 | indispensável 9 (com erro) | prontidão (arq. 1, 6); código (arq. 6); escrita #8 |
| C7 Recuperação | I1 | #20 | design (2 achados); escrita #7 | indispensável 8 | |
| C8 Modelo de listas | I8, Z7 | #6, #7, #10, #19 | design (3 achados) | indispensável 4, 5; achado novo | prontidão (arq. 2); código (WeakMap, chave); escrita #1 |
| C9 `edge-tiling` | Z4 | #12 | design | indispensável 7 | |
| C10 Atalhos | | #13 | design (Monocle e troca) | indispensável 10 | prontidão (arq. 2) |
| C11 Tamanho recusado | I8, I9, Z8 | #8, #9 | escrita #5; design (nit) | cortar | prontidão; código (tolerância); escrita #2, #3 |
| C12 Plano de implementação | Z9, Z10 | #25, #26 | estrutura (arquivos) | | prontidão (todos os arquivos); código (reuso); escrita #6, #10 |
| C13 API pública | | #11 | design (nit); escrita #15 | achado novo | código; escrita #7 |
| C14 Alternativas | Z11 | #14 | design; estrutura (2 achados); escrita #9 | adiar | |
| C15 Termos | | #14, #16, #22, #23 | escrita #1, #3, #4, #8, #11, #12, #20 | indispensável 11 | escrita #9, #12, #15 |
| C16 Frases | I6 | #18 | design (nit); escrita #16 | | código (nit) |
| C17 Estrutura | Z9, Z10 | #25, #26 | estrutura (nits) | cortar (no documento) | código (nits); escrita #11 |
| C18 Detalhes | | #24, #27 | escrita #13, #14 | adiar | escrita #13, #14 |
| D1 Super+T | Z1, Z2, I2 | | | cortar; achado novo | |
| D2 Monocle | | | | cortar | |
| D3 Tamanho recusado | Z8 | | | cortar | |
| D4 Queda repetida | I1 | | design | recusar | |
| D5 Plano B | Z3, Z5, I3 | | design; estrutura | indispensável 1 | |
| D6 Prova | Z3 | #2 | | cortar; achado novo | prontidão (arq. 7) |

## Pedidos que a revisão recomenda recusar ou adiar

Do estágio 8, com o motivo:

*   **Costura com várias implementações de animação** (estágio 5): uma decisão
    de plano B resolve o mesmo risco sem acrescentar interface.
*   **A extensão ligar e desligar o `auto-maximize` sozinha** (estágio 5):
    basta corrigir a frase "como hoje".
*   **Troca de lugar pela vizinha geométrica** (estágio 5): a ordem da lista
    serve.
*   **Número de pedido e prazo por janela** (estágio 7): a regra única de C4 os
    dispensa.
*   **Renumeração das áreas quando uma é removida** (estágio 6): o `apply.sh`
    fixa 10 áreas, sem áreas dinâmicas.
*   **Escutar a mudança das propriedades que decidem se a janela entra**
    (estágio 7): o recálculo completo de C8 já reavalia no evento seguinte.
*   **Rodar o teste do cálculo no `verify.sh`** (plano, arquivo 10): o
    `verify.sh` confere o estado da instalação, não roda testes.
