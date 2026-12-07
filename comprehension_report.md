# Estágio 6: Teste de compreensão

Alvo: `docs/designs/tiling-btree-gnome.md`, lido sozinho, sem nenhum outro arquivo.
Revisor: egm-comprehension. Nenhum Blocker; 15 Major; 12 Nit.

## Paráfrase do design (linhas 1-488)

O documento propõe tiling automático para o GNOME Shell 51.1 sobre Wayland, numa única máquina pessoal com vários monitores. O tiling repete o layout BTree do Krohnkite, que o autor usa no Plasma. Ninguém mais é atendido. O problema de hoje é que cada janela é arrumada à mão (Super+F maximiza com gaps, Meta+Esquerda/Direita põem em metades) e, a partir da terceira janela, elas se sobrepõem. As extensões prontas foram descartadas: o Forge derrubou a sessão, e as outras não têm versão para o 51 ou não dividem a tela em árvore.

A proposta estende a extensão local `maximize-gaps@dotfiles`. Hoje ela já encolhe a área de trabalho para criar os gaps e cuida dos atalhos de metade de tela. A extensão passa a ter duas partes:
- `btree.js`: uma função pura, portada do Krohnkite, que recebe a quantidade de janelas, a área e o gap e devolve os retângulos.
- `extension.js`: rastreia as janelas, aplica os retângulos com `move_resize_frame` e anima as mudanças.

Cada "divisão" é uma lista ordenada de janelas, identificada pelo par (área de trabalho, monitor). No monitor principal a chave usa o número da área; nos outros, "todas". Uma janela nova entra no fim da lista, e o foco nunca muda a ordem. Entram na divisão só janelas normais: sem janela-mãe, redimensionáveis, não minimizadas, fora de tela cheia e não fixadas pelo usuário em todas as áreas. Diálogos e as demais ficam soltos.

Eventos de estrutura (abrir, fechar, minimizar, maximizar, trocar de área ou monitor, fim de arrasto, mudança da área útil, troca pelo teclado, Monocle) marcam a divisão como suja. Um único recálculo antes do próximo quadro refaz só as divisões sujas. Uma janela mudar de tamanho nunca refaz a divisão: se o app aceita um tamanho menor que o lugar, a janela é só centralizada; se maior, fica presa ao canto superior esquerdo.

A animação dura 250 ms e usa translação e escala do ator da janela, que parte do retângulo antigo e vai ao novo. Esse método nunca foi testado e é a principal questão em aberto.

Atalhos com o tiling ligado:
- Super+F alterna o modo Monocle da divisão: todas as janelas ocupam a área inteira, sem maximizar.
- Meta+Esquerda/Direita trocam a janela em foco com a anterior ou a próxima da lista, dando a volta nas pontas.
- Super+T liga e desliga o tiling. A tecla vem de um schema de configuração.

O estado não é gravado: o tiling começa ligado a cada login. Com o tiling desligado, os atalhos voltam ao comportamento de hoje. As regras contra queda da sessão são:
- nunca maximizar nem desmaximizar;
- não pedir tamanho a uma janela que ainda não desenhou;
- não mover nada antes de o Shell terminar de iniciar;
- proteger todo tratador de evento contra erro.

O `auto-maximize` do Mutter é desligado de forma fixa no `apply.sh`.

## Paráfrase do plano de implementação (linhas 489-711)

A implementação segue esta ordem:
1. Provar primeiro a animação por posição e escala, com quatro janelas num GNOME Shell sem tela (o "Shell isolado"), usando um `extension.js` mínimo e o roteiro `headless.sh`. Se a prova falhar, o trabalho para e volta ao autor.
2. Escrever o cálculo (`btree.js`) e o teste dele, `btree.test.mjs`. O teste roda em `gjs -m` e compara 1 a 8 janelas numa área de 1896×1024 com gap 12 contra retângulos gerados uma vez a partir do código original do Krohnkite, com tolerância de 1 px. Também confere que não há sobreposição nem retângulo fora da área.
3. Escrever o rastreamento, a aplicação e os atalhos no `extension.js`, junto com o schema `toggle-tiling` e o `metadata.json`. O `metadata.json` inclui o modo da tela de bloqueio, para que a extensão não seja recarregada a cada bloqueio e não perca o estado.
4. Ajustar instalação e documentação:
   - `.gitignore` passa a ignorar o schema compilado;
   - `maximize-gaps.sh` compila o schema;
   - `apply.sh` desliga o `auto-maximize`;
   - `verify.sh` ganha três conferências;
   - `install.sh`, o README do GNOME e o README da raiz são atualizados.
5. Conferir à mão as sete jornadas numa sessão real.

O `extension.js` guarda em memória:
- o estado ligado/desligado;
- as listas de janelas por chave;
- o conjunto de divisões em Monocle;
- o conjunto de divisões sujas;
- o retângulo pedido a cada janela.

Com a variável `MAXIMIZE_GAPS_DEBUG`, a extensão registra no log os retângulos aplicados, e é isso que o roteiro isolado lê. A única API interna usada pelo tiling é um campo que diz se o Shell ainda está iniciando.

## Achados

Os achados estão agrupados por severidade, com o achado de maior impacto primeiro em cada grupo.

### Blocker

Nenhum. Consegui parafrasear as duas faixas.

### Major

1. **[Major] Animação, linhas 264-266 contra 272-275.** O passo 1 diz que translação e escala são aplicadas "logo depois de pedir o retângulo novo". O parágrafo seguinte diz que a escala só é aplicada quando a janela muda de tamanho de fato, e a translação imediatamente. As duas regras se contradizem. Também falta dizer:
   - o que acontece quando só a posição muda (não há mudança de tamanho para disparar a escala);
   - o que acontece quando o app nunca responde;
   - o que acontece quando o app assume um tamanho diferente do pedido (CUJ 7): qual é o alvo da escala, e a centralização é animada ou instantânea.

   **O que falta escrever:** uma única sequência de animação que cubra esses casos.

2. **[Major] Prova da animação, linha 275 e linhas 497-499 contra 630-645.** A linha 275 diz que a prova no Shell isolado precisa mostrar que a janela não aparece encolhida por um instante. Mas o Shell isolado não tem tela, e o critério da linha 497 só confere retângulos finais, escala e translação normais ao fim, e log limpo. Um defeito visual transitório não aparece nesses critérios.

   O Open Question da linha 85 também pede saber como a animação convive com a "extensão de cantos", e a linha 643 diz que o Shell isolado não tem essa extensão. Nenhuma das duas questões pode ser resolvida pela prova descrita.

   **O que falta escrever:** como esses dois pontos serão verificados (por exemplo, na sessão real) e qual é o critério de aceite.

3. **[Major] Interrupção da animação, linhas 251 e 269-270 contra o pseudocódigo das linhas 579-580.** O "retângulo atual" guardado é o retângulo lógico da janela ou o lugar onde ela aparece na tela durante a animação? A linha 270 diz que a nova animação parte "do ponto em que a janela está na tela", mas o passo 2 e o pseudocódigo usam o "retângulo atual".

   A condição "pula se já está em ret" também é ambígua no meio de uma animação.

   **O que falta escrever:** de onde vem o ponto de partida numa animação interrompida.

4. **[Major] Regra do BTree, linhas 46-56 e 526-528.** A meta fala em 1 a 8 janelas, mas a tabela só vai até 5. O pseudocódigo diz que "a parte primária de cada nó recebe a quantidade de janelas que o Krohnkite calcula", sem dizer qual é essa quantidade. Também não está dito:
   - qual é a parte primária: esquerda/cima ou a outra;
   - o que acontece com mais de 8 janelas.

   Sem o código do Krohnkite, o leitor não consegue reconstruir a divisão para 6, 7 ou 8 janelas, nem conferir a tabela.

   **O que falta escrever:** a fórmula da repartição em cada nó, ou a tabela completa até 8, e o comportamento acima de 8.

5. **[Major] Teste do cálculo, linhas 620-623.** Os retângulos esperados são "gerados uma vez, rodando o código original do Krohnkite". O documento não diz como rodar esse código fora do KWin, nem com quais parâmetros. Em particular, falta dizer se o Krohnkite foi configurado só com gap interno, já que a linha 331 diz que o cálculo aplica só o gap entre janelas.

   Há também uma diferença de tolerância: "poucos pixels" na linha 47 e 1 px na linha 621. A origem da área de 1896×1024 também não é informada.

   **O que falta escrever:** o procedimento e a configuração usados para gerar os valores esperados, e uma tolerância única.

6. **[Major] Janela nova, linhas 255-257 contra o diagrama das linhas 177-182 e a lista das linhas 232-236.** A regra "só recebe o primeiro pedido depois de desenhar seu primeiro quadro" não tem evento correspondente: "primeiro quadro desenhado" não está na lista de eventos que marcam a divisão como suja. O pseudocódigo `aplica` (linhas 578-583) também não tem essa guarda.

   Não está dito se a janela entra na lista ao ser criada e é pulada, ou se só entra após o primeiro quadro. Também não está dito quando a divisão é refeita para ela.

   **O que falta escrever:** o evento que dispara a entrada da janela nova e onde fica a guarda.

7. **[Major] Minimizadas e em tela cheia, linhas 203 e 232-233 contra a linha 573.** Os critérios de entrada dizem que janelas minimizadas ou em tela cheia não entram na divisão. O pseudocódigo filtra essas janelas no recálculo, o que sugere que elas continuam na lista.

   A consequência não está escrita: ao restaurar, a janela volta à posição antiga na ordem ou entra no fim?

   **O que falta escrever:** se essas janelas saem da lista ou só são filtradas, e qual posição recuperam.

8. **[Major] "Logo depois de um pedido", linha 283 contra as linhas 585-587.** O texto restringe a centralização à mudança de tamanho que vem "logo depois" de um pedido da extensão. O pseudocódigo centraliza sempre que existe `pedidos[janela]`, e `pedidos` nunca é limpo.

   Fica indefinido o que acontece se o app muda de tamanho sozinho mais tarde, por exemplo quando o terminal troca de fonte. Também não está dito se a centralização ocorre durante o Monocle.

   **O que falta escrever:** a janela de tempo considerada "logo depois", ou a condição exata, e quando `pedidos` é limpo.

9. **[Major] Janela que não aceita o tamanho contra a regra "pula se já está no retângulo pedido", linhas 249 e 579.** Uma janela centralizada nunca fica "no retângulo pedido". A cada recálculo da divisão ela será pedida e animada de novo.

   **O que falta escrever:** se isso é intencional ou se a comparação deve usar outro critério.

10. **[Major] Chaves da divisão, linhas 216-220 e 235.** Duas situações não estão cobertas:
    - **Número da área de trabalho.** Não está dito o que acontece quando uma área é removida e as seguintes mudam de número.
    - **Identidade do monitor.** Não está dito se o monitor é identificado por índice ou por conector. Também falta o que acontece com a lista de um monitor desconectado: as janelas vão para o fim de qual divisão, e em que ordem.

    O documento cita "monitor conectado" como evento, mas não descreve a migração das janelas.

    **O que falta escrever:** a regra de identidade e de migração das listas.

11. **[Major] API pública, linha 64 contra as linhas 316 e 391.** A meta diz "usa só a API pública do Shell e do Mutter para o tiling", e a linha 556 admite um único campo interno. Mas:
    - Super+F e Meta+Esquerda/Direita "continuam sendo interceptados como hoje";
    - a Alternativa E revela que isso envolve trocar "o mesmo método interno do Shell";
    - a Alternativa I diz que o método de animação atual usa três funções internas.

    Os atalhos do tiling passam por essa interceptação.

    **O que falta escrever:** como os atalhos são interceptados e se isso conta como API interna usada pelo tiling.

12. **[Major] Encaixe por arrasto à borda, linhas 337-339.** O `edge-tiling` continua ligado e "a divisão é reaplicada ao soltar". Não está dito se uma janela encaixada numa metade pelo Mutter conta como "maximizada" para a regra de pular (linha 249). Se não contar, também falta dizer se aplicar `move_resize_frame` nela a desencaixa, o que seria o tipo de desmaximização implícita que a meta da linha 63 proíbe.

    **O que falta escrever:** o tratamento de janelas encaixadas pelo `edge-tiling`.

13. **[Major] Atalhos sem janela de divisão em foco, linhas 294-295 e 308-310.** Não está dito o que Super+F e Meta+Esquerda/Direita fazem com o tiling ligado quando:
    - o foco está num diálogo ou numa janela solta;
    - não há foco;
    - a divisão está em Monocle (e qual é o efeito visível de trocar posição na lista nesse caso).

    **O que falta escrever:** o comportamento nesses três casos.

14. **[Major] Termos do projeto sem definição.** Nenhum destes termos é definido no documento:
    - "extensão de cantos" (linhas 86 e 402);
    - "escada do Ponytail" (linhas 400 e 458, onde dá título a uma seção);
    - "Blur my Shell" (linha 643);
    - "faixas que encolhem a área de trabalho" (linha 170), sem dizer como funcionam;
    - "brainstorm" e "revisão do brainstorm" (linhas 89 e 417).

    **O que falta escrever:** uma frase de definição para cada um, ou uma referência.

15. **[Major] Janelas de teste, linhas 496, 503 e 634.** O documento fala em "janelas de teste", "N janelas" e "clientes reais", mas não diz quais programas são usados. Também não diz como o roteiro escolhe N ou mede o "espera".

    Isso afeta o critério do passo 1, porque o comportamento de resposta de tamanho no Wayland depende do cliente.

    **O que falta escrever:** quais clientes são usados e quais parâmetros o roteiro recebe.

### Nit

16. **[Nit] Super e Meta, linhas 26-27, 311, 669 e 694-695.** Os nomes se alternam: Super+F e Meta+F, Super+T e Meta+T. O documento não diz que Super e Meta são a mesma tecla.

17. **[Nit] Super+F hoje, linha 26 contra as linhas 308, 316 e 546.** O Super+F de hoje é descrito como "maximiza com gaps", como "maximizar nativo" e como atalho "interceptado como hoje". Não está claro se a extensão intercepta o Super+F hoje ou se o maximizar nativo só respeita a área encolhida.

18. **[Nit] "Desligado, tudo se comporta como hoje", linhas 61-62 contra as linhas 336 e 463.** O `auto-maximize` continua desligado mesmo com o tiling desligado, então o comportamento desligado não é idêntico ao de hoje.

19. **[Nit] Religar, linhas 138 e 227-228.** Ao religar o tiling, não está dito se a ordem anterior e os modos Monocle são descartados e a ordem volta a ser a de criação. Também não está dito de onde vem a "ordem de criação".

20. **[Nit] Erro no tratador, linha 348.** "A divisão daquela vez é abandonada": não está dito se a marca de suja é limpa ou se a divisão é tentada de novo.

21. **[Nit] Open Questions, linhas 88-89.** O "critério de abandono" aparece como pergunta em aberto, mas marcado como irrelevante. Não está claro se ainda é uma questão aberta.

22. **[Nit] Termos usados antes da definição.** "Shell isolado" aparece na linha 84 e só é descrito na linha 630. Krohnkite e BTree não são apresentados: o documento não diz que o Krohnkite é um script de tiling do KWin, nem dá um link.

23. **[Nit] Função do Mutter sem nome, linhas 222-224.** A função que distingue "em todas as áreas por causa do monitor" não é nomeada. A configuração do GNOME que mantém áreas só no monitor principal é tratada como fixa, sem dizer o que acontece se ela mudar.

24. **[Nit] Duração sem curva, linha 266.** A curva de aceleração dos 250 ms não é especificada.

25. **[Nit] Ordem de execução, linhas 495-505.** O arquivo 14 não aparece em nenhum passo, e ele está marcado como "Create" (linha 698) embora seja o próprio documento, que já existe.

26. **[Nit] Arquivos citados sem caminho.**
    - `./install.sh verify` (linha 665): não está claro se é o `install.sh` da raiz ou o de `desktop/gnome/`.
    - `concepts_brief.md` e `design_draft.md` (linha 710) aparecem sem caminho e sem explicação.
    - O `gjs`, de que o teste e o `verify.sh` dependem, não aparece como pré-requisito da instalação.

27. **[Nit] Non-Goals, linha 74.** A redação "Os 500 ms de duração da animação e os 20 px de gap embaixo que o Plasma usa" não deixa explícito que o objetivo é não reproduzir esses valores.
