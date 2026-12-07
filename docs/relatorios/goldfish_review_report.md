# Goldfish Annotated Review Report

**Status: resolved** (2026-12-02): o autor aceitou todas as correções propostas e as sugestões do agente em D1 (b), D2 (b), D3 (b), D4 (b), D5 (aceitar os dois) e D6 (a). 15 correções aplicadas ao documento, que foi reescrito; 3 achados contestados e 7 recusados ficaram sem mudança.

**Target:** `docs/designs/tiling-btree-gnome.md` (`full file`)

Fonte dos achados: `consolidated_review_report.md` (tarefas C1 a C18, já sem
repetição, e a lista de pedidos a recusar), com os relatórios dos estágios 5 a 9
como detalhe. Quem classifica é o mesmo agente que escreveu o documento; por
isso só há contestação onde existe evidência que o revisor podia ler.

Contagem: 15 PROPOSE FIX, 3 CONTEST, 6 ESCALATE, 7 DECLINE.

## Decisões que precisam do autor (ESCALATE)

Estas não são erros do documento: têm mais de uma resposta defensável, e a
correção de vários achados depende delas. A sugestão do agente está indicada,
mas a escolha é do autor.

### [D1] [`egm-zoom-out`, `egm-inventive-catalyst`] - Severity: Major
*   **Affected Scope:** Goals ("Ligar e desligar"), CUJ 6, Atalhos, arquivos 3, 5, 8, 10
*   **Discrepancy Description:** O interruptor Super+T é o maior custo que não vem do problema declarado. Mantê-lo como está mantém as metades com o tiling desligado, e com elas a animação que usa funções internas do Shell e a única chamada a desmaximizar.
*   **Rationale:** Estágio 5 (Z1, Z2, I2) e estágio 8.
*   ***AI Suggestion:*** ESCALATE
*   ***Justification:*** O autor pediu o tiling "se estiver ativado", então o interruptor veio dele. Há três formas:
    *   **(a) Cortar o interruptor.** Sem schema, sem comportamento duplo. Para desligar, desabilita-se a extensão, e os gaps vão junto.
    *   **(b) Manter o interruptor, e com o tiling desligado os três atalhos voltam ao GNOME puro.** Super+T passa a reaproveitar um atalho do Mutter que o repositório não usa, ligado a `<Super>t` no `apply.sh`, o que dispensa o schema, a compilação e o `.gitignore`. O código atual das metades com gap no meio e a animação antiga são apagados; com o tiling desligado, Meta+Esquerda/Direita ficam com a metade nativa (gap de fora sim, do meio não).
    *   **(c) Manter como no draft.** Schema próprio, e as metades atuais continuam existindo com o tiling desligado.
    *   Sugestão do agente: (b). Mantém o que o autor pediu e apaga mais código do que acrescenta. Falta confirmar qual atalho do Mutter está livre.
*   ***Proposed Edit:***
    *   Location: Goals, CUJ 6, Atalhos, arquivos 2, 3, 5, 8, 9, 10
    *   Change: conforme a opção escolhida.

### [D2] [`egm-zoom-out`] - Severity: Major
*   **Affected Scope:** CUJ 4, seção Monocle, Atalhos
*   **Discrepancy Description:** O Monocle próprio não é pedido pelo problema declarado e traz a interceptação do Super+F, um modo por divisão e vários casos de borda.
*   **Rationale:** Estágio 8 (cortar em vez de especificar).
*   ***AI Suggestion:*** ESCALATE
*   ***Justification:*** O autor escolheu o Monocle próprio no draft. As opções: **(a)** manter na primeira versão; **(b)** adiar para uma segunda versão, com o Super+F seguindo como maximizar nativo, que já ocupa a área toda com gaps e cantos. Acrescentar depois não muda a arquitetura. Sugestão do agente: (b), porque tira trabalho do ponto mais arriscado antes de a animação estar provada.
*   ***Proposed Edit:***
    *   Location: Goals, CUJ 4, Monocle, Atalhos, Alternativa F
    *   Change: conforme a opção escolhida.

### [D3] [`egm-zoom-out`] - Severity: Major
*   **Affected Scope:** CUJ 7, "App que não aceita o tamanho"
*   **Discrepancy Description:** Centralizar exige guardar o pedido de cada janela e reagir à mudança de tamanho, e é a origem de cinco achados. Deixar no canto é o que o Wayland já faz, sem código.
*   **Rationale:** Estágio 8; estágio 5 (Z8, I8, I9).
*   ***AI Suggestion:*** ESCALATE
*   ***Justification:*** O autor escolheu "centralizado" no draft. As opções: **(a)** manter a centralização, com as correções de C11; **(b)** deixar a janela presa ao canto de cima à esquerda. A sobra num terminal é menor que um caractere. Sugestão do agente: (b).
*   ***Proposed Edit:***
    *   Location: tabela de escolhas, CUJ 7, "App que não aceita o tamanho", Alternativa K
    *   Change: conforme a opção escolhida.

### [D4] [`egm-inventive-catalyst`, `egm-design`] - Severity: Major
*   **Affected Scope:** Non-Functional Requirements, "Ligar, desligar e iniciar", Alternativa J
*   **Discrepancy Description:** Com o tiling sempre ligado e sem estado, uma queda do Shell causada pelo tiling logo após o login se repete a cada login.
*   **Rationale:** Estágio 5 (I1), estágio 7 (design). Estágio 8 recomenda recusar.
*   ***AI Suggestion:*** ESCALATE
*   ***Justification:*** **(a)** Marcador de sessão: a extensão grava um arquivo enquanto a sessão está em curso e o apaga ao sair limpo; se achar o marcador da sessão anterior, o tiling começa desligado. Custa um caminho de código a mais e dá alarme falso depois de falta de energia. **(b)** Sem marcador: fica só o comando de recuperação, corrigido (C7). Sugestão do agente: (b), numa máquina pessoal.
*   ***Proposed Edit:***
    *   Location: Riscos e mitigações (seção nova), Alternativa J
    *   Change: conforme a opção escolhida.

### [D5] [`egm-zoom-out`, `egm-structural`, `egm-design`] - Severity: Blocker
*   **Affected Scope:** Open Questions, ordem de execução (passo 1)
*   **Discrepancy Description:** A peça de maior risco não tem plano B, e o critério de abandono foi descartado em vez de respondido.
*   **Rationale:** Estágios 5 (Z3, Z5, I3), 7 e 8.
*   ***AI Suggestion:*** ESCALATE
*   ***Justification:*** O autor rejeitou "só deslize de posição" como plano principal e considerou irrelevante o critério de abandono. O que a revisão pede é diferente: aceitar o deslize de posição **como plano B**, só se a prova da animação por posição e escala falhar, para o tiling não ficar preso a ela. E registrar uma linha de critério: uma queda de sessão atribuída ao tiling desliga a extensão até haver diagnóstico. Sugestão do agente: aceitar os dois.
*   ***Proposed Edit:***
    *   Location: Riscos e mitigações (seção nova), Open Questions, ordem de execução
    *   Change: plano B e critério escritos; a prova deixa de bloquear o resto.

### [D6] [`egm-zoom-out`, `egm-implementation-readiness`] - Severity: Major
*   **Affected Scope:** Arquivo 7 (`headless.sh`), ordem de execução (passo 1)
*   **Discrepancy Description:** O defeito a provar é visual, e um Shell sem tela não o mostra. O roteiro automatizado carrega variável de depuração, leitura de log e clientes de teste sem conseguir observar o que importa.
*   **Rationale:** Estágio 8 (achado novo), estágio 9.
*   ***AI Suggestion:*** ESCALATE
*   ***Justification:*** **(a)** Um roteiro curto que só sobe um Shell visível e isolado (pastas e barramento próprios), com a conferência feita à mão por um critério escrito. **(b)** Manter a automação e estendê-la para registrar escala e translação e comparar retângulos. Sugestão do agente: (a). Falta verificar qual modo de Shell visível e isolado o GNOME 51 oferece.
*   ***Proposed Edit:***
    *   Location: arquivo 7, passo 1 da ordem de execução, arquivo 2 (variável de depuração)
    *   Change: conforme a opção escolhida.

## Prioritized Findings & AI Suggestions

### [C1] [`egm-codebase-details`, `egm-design`, `egm-structural`, `egm-inventive-catalyst`] - Severity: Blocker
*   **Affected Scope:** Atalhos (l. 316), Goals (l. 63-65), arquivo 2
*   **Discrepancy Description:** O documento diz que Super+F "continua sendo interceptado como hoje". O código só intercepta `toggle-tiled-left/right`. A meta "nunca maximiza nem desmaximiza" é falsa hoje, porque o código das metades chama desmaximizar.
*   **Rationale:** `extension.js` linhas 26, 45-46 e 178-180; `apply.sh` linha 46.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Justification:*** O erro é do documento; conferido no código.
*   ***Proposed Edit:***
    *   Location: Atalhos; Goals "Não derrubar a sessão"; arquivo 2
    *   Change: dizer que hoje só Meta+Esquerda/Direita são interceptados. Descrever a troca de tratadores: registrados ao ligar o tiling, removidos ao desligar e em `disable()`. Reescrever a meta como "o código do tiling nunca maximiza nem desmaximiza". O texto final depende de D1 e D2.

### [C2] [`egm-design`] - Severity: Blocker
*   **Affected Scope:** "Ligar, desligar e iniciar"; arquivo 4
*   **Discrepancy Description:** O design não trata o fato de o GNOME desligar e religar a extensão a cada bloqueio de tela.
*   **Rationale:** Estágio 7, design.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Justification:*** Parte do achado já estava respondida no arquivo 4 (linhas 598-607), que o revisor não leu. Mas quem lê só o design não encontra a decisão, e duas consequências não estavam cobertas em lugar nenhum.
*   ***Proposed Edit:***
    *   Location: "Ligar, desligar e iniciar"
    *   Change: acrescentar que a extensão fica ativa na tela de bloqueio (`session-modes` com `unlock-dialog`), e por quê; que a espera pelo fim da inicialização só vale quando o Shell ainda está iniciando, com o nome do campo e do sinal; e que, se a extensão for desligada no meio de uma animação, as janelas voltam a translação zero e escala um.

### [C3] [`egm-structural`] - Severity: Blocker
*   **Affected Scope:** estrutura do documento
*   **Discrepancy Description:** Falta a seção de riscos e mitigações que o padrão exige. Os riscos estão espalhados em Open Questions, Animação e Non-Functional Requirements.
*   **Rationale:** `feature-spec-standard.md`.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Justification:*** Válido. Um leitor hoje precisa juntar três seções para saber o que pode dar errado.
*   ***Proposed Edit:***
    *   Location: nova seção `## Risks & Mitigations`, entre o plano técnico e as alternativas
    *   Change: reunir queda de sessão, animação não provada, convivência com a Rounded Window Corners Reborn, limite de janelas e uma linha de segurança ("sem superfície nova: só API local do Shell, sem rede"). Incluir o que sair de D4 e D5. Non-Functional Requirements e Open Questions encolhem.

### [C4] [`egm-design`, `egm-comprehension`, `egm-inventive-catalyst`, `egm-implementation-readiness`] - Severity: Major
*   **Affected Scope:** "Como um retângulo é aplicado", "Animação"
*   **Discrepancy Description:** A seção se contradiz sobre quando a escala é aplicada. No Wayland a posição nova só vale junto com o tamanho novo; a translação imediata faria a janela saltar para longe. Falta a conversão entre moldura e ator, o ponto de partida de uma animação interrompida, e a convivência com as animações do próprio Shell no mesmo ator.
*   **Rationale:** Estágios 5 (I4), 6 (#1, #3), 7 (quatro achados), 9.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Justification:*** É o erro de mecanismo mais sério do documento. A afirmação sobre o Wayland não foi verificada pelo agente no código do Mutter; entra no texto como hipótese que a prova confirma.
*   ***Proposed Edit:***
    *   Location: "Animação" (reescrita) e passo 4 de "Como um retângulo é aplicado"
    *   Change: uma regra só. Nada é aplicado ao ator no momento do pedido. Quando a moldura muda de fato, translação e escala são aplicadas juntas, a partir do retângulo que estava visível na tela, e levadas a zero e a um em 250 ms com a curva já usada no código. A extensão não anima a janela que o Shell está animando (recém-aberta, recém-desminimizada, recém-desmaximizada, recém-saída da tela cheia). Ao desligar, toda janela volta a translação zero e escala um.

### [C5] [`egm-zoom-out`, `egm-comprehension`, `egm-implementation-readiness`, `egm-style`] - Severity: Major
*   **Affected Scope:** Open Questions, ordem de execução (passo 1), arquivo 7
*   **Discrepancy Description:** A prova não consegue observar o que precisa provar; o critério não tem de onde ser lido; o protótipo substituiria o `extension.js` ligado à sessão real.
*   **Rationale:** Estágios 5, 6, 8 e 9.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Justification:*** Válido. Depende de D6.
*   ***Proposed Edit:***
    *   Location: passo 1 da ordem de execução; arquivo 7
    *   Change: critério escrito (nenhum quadro com a janela menor que o retângulo antigo; ao fim, escala um e translação zero); casos a cobrir (app Wayland, app X11, app que desenha a própria barra, abrir e desminimizar, extensão de cantos ligada); os clientes usados; o protótipo fica numa cópia fora do caminho ligado por symlink.

### [C6] [`egm-comprehension`, `egm-implementation-readiness`, `egm-style`, `egm-structural`] - Severity: Major
*   **Affected Scope:** Goals (tabela), arquivos 1 e 6
*   **Discrepancy Description:** A meta fala de 1 a 8 janelas, a tabela vai até 5, e a regra remete ao "que o Krohnkite calcula". Tolerância de "poucos pixels" contra 1 px.
*   **Rationale:** Estágios 5, 6, 7 e 9.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Justification:*** Válido. O documento precisa conter a regra.
*   ***Proposed Edit:***
    *   Location: Goals; arquivo 1; arquivo 6
    *   Change: escrever o cálculo original (quantas janelas vão para a parte primária de cada nó, a alternância de direção, o desconto do gap, o arredondamento), com o repositório e o commit de origem; tabela de 1 a 8; o que acontece acima de 8 (a mesma regra continua); tolerância única de 1 px. Os valores esperados do teste passam a sair da regra escrita.

### [C7] [`egm-design`, `egm-inventive-catalyst`, `egm-style`] - Severity: Major
*   **Affected Scope:** Goals (l. 65), "Ligar, desligar e iniciar", Non-Functional Requirements
*   **Discrepancy Description:** A proteção só pega erro de JavaScript; o comando de recuperação não funciona se o Shell não abrir; a divisão pode ficar meio aplicada; o erro pode se repetir a cada quadro.
*   **Rationale:** Estágios 5 e 7.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Justification:*** Válido. O próprio `maximize-gaps.sh` (linhas 18-21) registra que `gnome-extensions` falha sem o Shell.
*   ***Proposed Edit:***
    *   Location: Goals; Riscos e mitigações
    *   Change: a meta passa a dizer que só exceções de JavaScript são capturadas. O comando de recuperação passa a ser `gsettings set org.gnome.shell disable-user-extensions true`, num terminal de texto. Todos os retângulos são calculados antes de o primeiro ser aplicado. Depois de um erro, a marca de pendente é limpa.

### [C8] [`egm-design`, `egm-comprehension`, `egm-zoom-out`, `egm-codebase-details`] - Severity: Major
*   **Affected Scope:** "Quais janelas entram", "Uma divisão por área de trabalho e por monitor", "Quando a divisão é refeita", arquivo 2
*   **Discrepancy Description:** O índice do monitor não é estável; o evento não informa a divisão de origem; minimizar e tela cheia não têm regra de volta; a elegibilidade é avaliada uma vez só; "primeiro quadro" não tem evento.
*   **Rationale:** Estágios 6 (#6, #7, #10), 7, 8 e 9.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Justification:*** Válido, e a causa é uma só: guardar listas por divisão. A troca de modelo resolve os sintomas juntos e é menos código.
*   ***Proposed Edit:***
    *   Location: as três seções e o arquivo 2
    *   Change: uma ordem única por janela (ordem de criação, alterada só pela troca por teclado). A cada recálculo, agrupar as janelas pela chave atual de cada uma e reavaliar quem entra. A chave vem da própria janela. A janela nova entra no primeiro quadro desenhado; as que já existem ao ligar contam como desenhadas. Minimizada ou em tela cheia sai do agrupamento e, ao voltar, retoma a posição da ordem. O estado por janela é liberado quando ela é fechada.

### [C9] [`egm-zoom-out`, `egm-design`, `egm-comprehension`] - Severity: Major
*   **Affected Scope:** "Ajustes fora da extensão", arquivo 9
*   **Discrepancy Description:** O encaixe por arrasto à borda deixa a janela num estado de meia maximização que o design não trata.
*   **Rationale:** Estágios 5 (Z4), 6 (#12), 7.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Justification:*** Válido. A divisão já é reaplicada ao soltar; o encaixe nativo não acrescenta nada.
*   ***Proposed Edit:***
    *   Location: "Ajustes fora da extensão"; arquivo 9; arquivo 10
    *   Change: `edge-tiling` desligado por uma linha no `apply.sh`, ao lado do `auto-maximize`, com conferência no `verify.sh`.

### [C10] [`egm-comprehension`, `egm-design`, `egm-implementation-readiness`] - Severity: Major
*   **Affected Scope:** Atalhos, Monocle
*   **Discrepancy Description:** Falta o que os atalhos fazem quando a janela em foco não está em nenhuma divisão, quando está maximizada, e dentro do Monocle.
*   **Rationale:** Estágios 6 (#13), 7 e 9.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Justification:*** Válido.
*   ***Proposed Edit:***
    *   Location: Atalhos
    *   Change: com o tiling ligado, atalho sem janela repartida em foco não faz nada; com a janela em foco maximizada, a troca de lugar também não faz nada. Os casos do Monocle dependem de D2.

### [C11] [`egm-style`, `egm-comprehension`, `egm-inventive-catalyst`, `egm-codebase-details`] - Severity: Major
*   **Affected Scope:** tabela de escolhas, "App que não aceita o tamanho", arquivo 2
*   **Discrepancy Description:** "Centralizado" na tabela contra "preso ao canto se maior" no texto; "logo depois" sem prazo; o registro de pedidos nunca é limpo; a janela centralizada seria pedida de novo a cada recálculo.
*   **Rationale:** Estágios 5, 6, 7 e 9.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Justification:*** Válido. Se D3 for (b), a seção quase toda some e o achado se resolve por corte.
*   ***Proposed Edit:***
    *   Location: "App que não aceita o tamanho"
    *   Change: conforme D3. Em qualquer caso, a comparação "já está no lugar" passa a usar a tolerância que o código já tem.

### [C12] [`egm-implementation-readiness`, `egm-codebase-details`, `egm-style`] - Severity: Major
*   **Affected Scope:** plano de implementação (l. 489-711)
*   **Discrepancy Description:** Ordem dos passos (schema usado antes de ser compilado); `disable()` não descrito; forma de agendar o recálculo sem nome; nomes e valores exatos ausentes; código existente não reusado; células do README sem conteúdo; passos 3 e 4 sem critério de pronto.
*   **Rationale:** Estágio 9, três revisores.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Justification:*** Válido. O plano prometia não deixar decisões para quem implementa.
*   ***Proposed Edit:***
    *   Location: ordem de execução e arquivos 2 a 13
    *   Change: reescrita do plano depois de D1 a D6, com: o que entra em `disable()`; o agendamento e seu cancelamento; reuso da tolerância, da duração e da curva; nomes exatos de campos, chaves e comandos; o cabeçalho do `extension.js`; os arquivos de teste na tabela do README do GNOME; as colunas Plasma e COSMIC das linhas novas; a contagem de etapas do instalador no README da raiz; critério de pronto por passo.

### [C13] [`egm-codebase-details`, `egm-style`, `egm-comprehension`] - Severity: Major
*   **Affected Scope:** Goals (l. 63-64), arquivo 2
*   **Discrepancy Description:** "Usa só a API pública" não vale: a extensão já depende de sete funções internas, e o tiling usa a área útil que vem delas.
*   **Rationale:** `extension.js` linhas 52, 62, 101 e 144-153.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Justification:*** Válido.
*   ***Proposed Edit:***
    *   Location: Goals; arquivo 2
    *   Change: "o código novo do tiling usa só API pública, com uma exceção nomeada (o campo que diz se o Shell ainda está iniciando); os gaps continuam dependendo das funções internas listadas no cabeçalho do arquivo".

### [C14] [`egm-structural`, `egm-design`, `egm-zoom-out`] - Severity: Major
*   **Affected Scope:** Alternatives Considered
*   **Discrepancy Description:** Oito alternativas dizem só "o autor escolheu X". A lista de cortes do Ponytail está na seção errada e usa um termo não definido.
*   **Rationale:** Regra das alternativas do padrão.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Justification:*** Válido em parte. Onde o autor deu um motivo, ele entra. Onde não deu (F, J, K), o agente não inventa um: o texto passa a dizer que a escolha foi feita sem motivo técnico registrado, e a troca que ela implica.
*   ***Proposed Edit:***
    *   Location: Alternativas A, B, E, F, H, I, J, K; subseção dos cortes
    *   Change: uma frase de troca em cada rejeição. A lista de cortes vai para o plano técnico com o título "Simplificações adotadas", sem o termo "escada do Ponytail".

### [C15] [`egm-style`, `egm-comprehension`] - Severity: Nit
*   **Affected Scope:** documento inteiro
*   **Discrepancy Description:** "Área de trabalho" com três sentidos, "divisão" com dois, "uma sobre a outra" com dois, Super e Meta para a mesma tecla; termos sem definição.
*   **Rationale:** Estágios 6 e 7.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Justification:*** É um Nit, mas vale a correção: três revisores leram "área de trabalho mudou" de formas diferentes, e um implementador também leria.
*   ***Proposed Edit:***
    *   Location: documento inteiro
    *   Change: "área de trabalho" só para o espaço virtual; "área útil" para a tela menos a barra, a dock e o gap; "grupo" para o conjunto de janelas e "divisão" para o arranjo; "Super" em todos os atalhos; uma frase de definição para Krohnkite, Shell isolado e Rounded Window Corners Reborn.

### [C16] [`egm-inventive-catalyst`, `egm-comprehension`, `egm-style`] - Severity: Nit
*   **Affected Scope:** Goals, CUJ 6, "Uma divisão por área..."
*   **Discrepancy Description:** "Desligado, tudo se comporta como hoje" e "o foco nunca muda a ordem" deixaram de ser exatos.
*   **Rationale:** Estágios 5, 6, 7 e 9.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Justification:*** Uma frase cada; evita uma promessa falsa.
*   ***Proposed Edit:***
    *   Location: Goals; CUJ 6; ordem das janelas
    *   Change: dizer o que não volta ao estado de hoje (`auto-maximize` e `edge-tiling` desligados); "só a troca por teclado muda a ordem; o foco não".

### [C17a] [`egm-zoom-out`, `egm-codebase-details`, `egm-style`] - Severity: Nit
*   **Affected Scope:** arquivo 14; "Arquivos que não mudam"
*   **Discrepancy Description:** O documento lista a si mesmo como arquivo a criar; os rascunhos e relatórios na raiz não têm destino declarado.
*   **Rationale:** Estágios 5 e 9.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Justification:*** Barato, e evita commitar oito arquivos de trabalho por engano.
*   ***Proposed Edit:***
    *   Location: arquivo 14; "Arquivos que não mudam"
    *   Change: retirar o item 14. Dizer que `concepts_brief.md`, `design_draft.md` e os `*_report.md` da raiz ficam fora do commit.

### [C17b] [`egm-structural`] - Severity: Nit
*   **Affected Scope:** ordem das seções, idioma dos títulos, links
*   **Discrepancy Description:** Open Questions antes do plano; títulos em inglês e em português; faltam links externos.
*   **Rationale:** Estágio 7, estrutura.
*   ***AI Suggestion:*** DECLINE
*   ***Justification:*** A ordem e os títulos vêm do modelo do EGM. O link do Krohnkite entra por C6; os demais não mudam a implementação.

### [C18] [`egm-style`, `egm-comprehension`] - Severity: Nit
*   **Affected Scope:** Goals, Non-Goals
*   **Discrepancy Description:** "Movimento visível" sem número; o non-goal dos 500 ms e 20 px não diz o que fica fora.
*   **Rationale:** Estágios 6 e 7.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Justification:*** Duas frases.
*   ***Proposed Edit:***
    *   Location: Goals; Non-Goals
    *   Change: "com uma animação de 250 ms"; "reproduzir os 500 ms e os 20 px de gap inferior do Plasma; aqui são 250 ms e 12 px em todos os lados".

## Contestados

### [X1] [`egm-structural`] - Severity: Major
*   **Affected Scope:** plano técnico
*   **Discrepancy Description:** "Falta a lista de arquivos afetados" e "falta como a entrega é verificada".
*   ***AI Suggestion:*** CONTEST
*   ***Justification:*** As duas estão no mesmo documento, nas linhas 489 a 711 ("Target Files to Create/Modify", arquivos 6, 7 e 10). O revisor recebeu só as linhas 1 a 488. O que sobra de válido (critério de pronto por passo) está em C12.

### [X2] [`egm-zoom-out`, estágio 8] - Severity: Major
*   **Affected Scope:** Goals (tabela), arquivo 1
*   **Discrepancy Description:** "A regra do BTree em uma frase: a parte primária recebe `floor(n/2)` janelas."
*   ***AI Suggestion:*** CONTEST
*   ***Justification:*** O próprio revisor pediu conferência contra o `btreelayout.ts`. No código do Krohnkite (`create_parts`), com 6 janelas a parte primária recebe 2, não 3. A regra simplificada só coincide para 3, 4, 5 e 7. O porte segue o cálculo original (C6).

### [X3] [`egm-design`] - Severity: Blocker
*   **Affected Scope:** "Ligar, desligar e iniciar"
*   **Discrepancy Description:** "O `metadata.json` não declara `session-modes`", como se o design não contasse com o bloqueio de tela.
*   ***AI Suggestion:*** CONTEST
*   ***Justification:*** Contestada só nessa parte: o arquivo 4 do mesmo documento (linhas 598-607) declara o modo da tela de bloqueio e explica o motivo. O restante do achado é válido e está em C2.

## Recusados (DECLINE)

Todos com a recomendação do estágio 8.

*   **Costura com várias implementações de animação** (`egm-inventive-catalyst`, I3): o plano B de D5 resolve o mesmo risco sem interface nova.
*   **A extensão ligar e desligar o `auto-maximize` sozinha** (`egm-inventive-catalyst`, I6): basta corrigir a frase (C16).
*   **Troca de lugar pela vizinha geométrica** (`egm-inventive-catalyst`, I7): a ordem da lista serve; reordenar é o objetivo, não a geometria.
*   **Número de pedido e prazo por janela** (`egm-design`): a regra única de C4 os dispensa.
*   **Renumeração das áreas quando uma é removida** (`egm-comprehension`, #10): o `apply.sh` fixa 10 áreas, sem áreas dinâmicas.
*   **Escutar a mudança das propriedades de elegibilidade** (`egm-design`): o recálculo de C8 reavalia no evento seguinte.
*   **Chave `tiling-at-login`** (`egm-inventive-catalyst`, I2): segunda fonte de estado para uma necessidade que ninguém declarou; se D1 for (c), pode voltar.
