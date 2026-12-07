# Estágio 5: Zoom out inicial

Alvo: `docs/designs/tiling-btree-gnome.md` (arquivo inteiro). Dois revisores sem
contexto da conversa, em paralelo. Nenhum Blocker.

## Simplicidade e escopo (egm-zoom-out)

Veredito: aprovável com mudanças.

| # | Sev. | Onde | Problema | Mudança proposta |
|---|---|---|---|---|
| Z1 | Major | Goals "Ligar e desligar", CUJ 6, Atalhos, arquivos 3, 5, 8, 10 | O interruptor Super+T é o maior custo do plano que não vem do problema declarado: exige schema, compilação, `.gitignore`, conferência no `verify.sh` e dobra o comportamento de cada atalho. Já existe um jeito de voltar atrás (`gnome-extensions disable`). | Tirar o interruptor da primeira versão, ou a meta dizer qual uso real pede desligar no meio da sessão. |
| Z2 | Major | Animação, linhas 278-279 | O plano mantém dois métodos de animação; o antigo usa API interna e continuaria só para as metades com o tiling desligado. | Se a prova passar, as metades usam o método novo e o código da cópia congelada sai. |
| Z3 | Major | Open Questions e passo 1 da ordem de execução | A prova da animação trava o projeto inteiro e só olha o estado final. Não confere a janela encolhida antes de o app responder nem a convivência com a extensão de cantos. Pode passar no Shell isolado e falhar na sessão real. | Incluir conferência visual num Shell aninhado com a extensão de cantos, com critério escrito; declarar o plano B (só deslize de posição, que já roda) para a falha da animação não bloquear o resto. |
| Z4 | Major | "Ajustes fora da extensão" (`edge-tiling`) e aplicação do retângulo | Falta dizer o que acontece com a janela que o Mutter encaixou na borda pelo arrasto (meia maximização). Se é pulada, fica por cima das outras; se não é, a extensão mexe numa janela em estado de maximização, onde o Forge derrubou o Shell. | Desligar `edge-tiling` no `apply.sh`, como o `auto-maximize`. |
| Z5 | Major | Goals "Animação" e "Não derrubar a sessão"; Open Questions "Critério de abandono" | As duas metas não têm como ser conferidas, e a pergunta do critério de abandono foi descartada, não respondida. | Trocar por critério de aceite e de saída (período sem queda atribuída à extensão; o que fazer após uma queda) e critério visual da animação. |
| Z6 | Nit | Goals "Mesma regra do BTree" e arquivo 6 | Meta fala de 1 a 8 janelas, tabela vai até 5; "poucos pixels" contra 1 px do teste. | Tabela como ilustração; a meta remete ao teste, com 1 px. |
| Z7 | Nit | Divisão por área e por monitor | A chave depende de `workspaces-only-on-primary`, que o `apply.sh` não fixa. | Fixar no `apply.sh`, ou tirar a chave da própria janela. |
| Z8 | Nit | App que não aceita o tamanho, "maior que o lugar" | No Wayland a janela maior já fica ancorada ao canto; o ramo não faz nada. | Escrever "maior: nada a fazer". |
| Z9 | Nit | Arquivo 2 e "Como um retângulo é aplicado" | O laço de aplicar está escrito duas vezes, em prosa e em pseudocódigo. | Deixar um só. |
| Z10 | Nit | Arquivo 14 e "Arquivos que não mudam" | O documento lista a si mesmo como arquivo a criar; `design_draft.md` duplica o conteúdo na raiz. | Tirar o item 14; dizer que os rascunhos são apagados ou ficam fora do commit. |
| Z11 | Nit | Alternativas H, I, J, K | O motivo "escolheu X" repete a escolha sem dar a razão. | Uma frase de razão em cada. |

## Contradições aceitas sem necessidade (egm-inventive-catalyst)

Veredito: cinco compromissos Major com saída conhecida.

| # | Sev. | Onde | Contradição | Saída proposta | Efeito colateral |
|---|---|---|---|---|---|
| I1 | Major | NFR "Queda de sessão", "Ligar, desligar e iniciar", Alt. J | Sempre ligado no login sem estado, contra não repetir uma queda. A proteção contra erro só pega erro de JavaScript; a queda descrita (a do Forge) é nativa do Mutter e nada a pega. | Marcador de queda: a extensão grava um arquivo em `~/.cache` enquanto a sessão está em curso e o apaga ao sair limpo; se achar o marcador da sessão anterior, começa desligada. Mais um disjuntor: após N erros na sessão, o tiling se desliga. | Falso positivo após falta de energia ou logout forçado; um caminho de código a mais. |
| I2 | Major | "Como voltar atrás", Alt. E, schema | Um dono só, contra poder desligar o tiling de vez sem perder os gaps. | Uma segunda chave no schema que já vai existir, lida só ao carregar: `tiling-at-login`. O Super+T continua só em memória. | Duas fontes de "ligado" a documentar. |
| I3 | Major | Open Questions, passo 1 | Animação como requisito, contra o risco de não funcionar: o projeto inteiro fica preso ao método. | Animação atrás de uma costura com implementações trocáveis (posição e escala; só deslize; nenhuma). A prova escolhe a implementação, não decide se o resto continua. | Uma interface a mais; a implementação em uso precisa aparecer no log. |
| I4 | Major | Aplicação do retângulo, Animação, CUJ 1 e 2 | A extensão anima translação e escala do ator da janela, que são as propriedades que o Shell usa nas animações dele (abrir, desminimizar). A janela nova recebe o pedido no primeiro quadro, quando o Shell está animando o mesmo ator. Pode terminar com escala errada. O roteiro do passo 1 só testa janelas já abertas. | Janela recém-aberta ou recém-desminimizada não é animada pela extensão: recebe o retângulo direto e fica só com a animação nativa. Só as outras janelas da divisão são animadas. Incluir abrir e desminimizar no roteiro. | A janela nova não desliza, só aparece no lugar. |
| I5 | Major | Atalhos (linha 316), Goal "Não derrubar a sessão", arquivo 2 | O documento diz que Super+F "continua sendo interceptado como hoje", mas hoje só as metades são interceptadas. E o código atual das metades já chama desmaximizar, o que torna falsa a meta "nunca maximiza nem desmaximiza". | O interruptor registra o tratador do Super+F ao ligar e o remove ao desligar, devolvendo o atalho ao Mutter. Reescrever a meta para "no caminho do tiling", ou rever o desmaximizar das metades. | Estado dos atalhos passa a depender do interruptor. |
| I6 | Nit | `auto-maximize` fixo, contra "desligado, tudo como hoje" | Com o tiling desligado o comportamento não é o de hoje. | A extensão desliga ao ligar o tiling e restaura ao desligar. | A extensão passa a escrever no dconf. |
| I7 | Nit | Troca pela ordem da lista, contra troca geométrica | Aceita a ordem da lista para evitar código geométrico. | Buscar o retângulo mais próximo na direção pedida, sobre a lista que `btreeRects` já devolve. | Regra de desempate; o CUJ 5 muda. |

Inconsistências de passagem:

*   I8: o texto diz que a centralização vale "logo depois de um pedido"; o
    pseudocódigo diz "sempre que existe pedido". Dão comportamentos diferentes
    quando o app muda de tamanho sozinho mais tarde.
*   I9: uma janela centralizada nunca está "no retângulo pedido", então
    receberia o mesmo pedido a cada evento. Comparar com o pedido guardado, não
    com o retângulo real.
