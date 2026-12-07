# Estágio 7: Crítica do design

Alvo: `docs/designs/tiling-btree-gnome.md`, linhas 1 a 488. Três revisores sem contexto da conversa, em paralelo.
Totais: 2 Blocker (bloqueio de tela; falta a seção de riscos), 32 Major, 22 Nit.

---

# Arquitetura e design (egm-design)

## Revisão de design: `docs/designs/tiling-btree-gnome.md`, linhas 1 a 488

Li o alvo, o `feature-spec-standard.md` e os sete arquivos de contexto. Encontrei 1 Blocker, 14 Major e 7 Nits. Os achados estão agrupados pelos temas pedidos.

### Inicialização, tela de bloqueio e recuperação

- **[Blocker] Linhas 154, 300, 320 e 341–344.** O bloqueio de tela desliga e religa a extensão, e o design não conta com isso.
  - **Cenário:** o `metadata.json` não declara `session-modes`. Por isso o Shell chama `disable()` ao bloquear a tela e `enable()` ao desbloquear.
  - **O que dá errado:**
    - Super+T deveria valer "até o fim da sessão", mas o tiling volta ligado a cada desbloqueio.
    - O modo Monocle de cada divisão se perde.
    - A ordem trocada pelo teclado volta à ordem de criação.
    - A regra "não move nada antes de o Shell avisar que terminou de iniciar" quebra. Se `enable()` esperar o sinal `startup-complete`, o sinal já passou e o tiling nunca mais começa depois do primeiro desbloqueio.
    - Toda animação em curso no momento do bloqueio fica parada no meio.
  - **Mudança:**
    - Para iniciar, checar `Main.layoutManager._startingUp` e só esperar o sinal se ainda estiver iniciando.
    - Escolher de forma explícita entre duas saídas. Uma é declarar `session-modes: ["user","unlock-dialog"]` e tratar os atalhos durante o bloqueio. A outra é guardar o interruptor, o Monocle e a ordem fora de `disable()`, num estado do módulo que dure a sessão.
    - Descrever o que acontece a cada desbloqueio. As faixas de gap são removidas e recriadas, então a área de trabalho muda duas vezes e todas as janelas são reanimadas.

- **[Major] Linhas 480–483.** O comando de recuperação não funciona no caso em que é mais necessário.
  - **Cenário:** o Shell não abre e o autor roda `gnome-extensions disable` num terminal de texto. O `gnome-extensions` fala por D-Bus com o Shell em execução, e não há Shell nenhum rodando.
  - **Prova no repositório:** o próprio `maximize-gaps.sh` (linhas 18–21) registra que `gnome-extensions enable` falha quando o Shell não carregou a extensão.
  - **Mudança:** documentar `gsettings set org.gnome.shell disable-user-extensions true`, ou retirar o uuid de `enabled-extensions` por `gsettings` ou `dconf`. Melhor ainda: um arquivo-interruptor (por exemplo em `~/.config`) que `enable()` lê antes de ligar o tiling.

- **[Major] Linhas 63–65, 347–349 e 474–479.** A proteção contra erros não cobre a falha que motivou o projeto.
  - **Por que não cobre:** `try/catch` em JS só pega exceções de JS. A queda do Forge foi uma falha de segmentação dentro do Mutter, que nenhum `try` captura.
  - **Aplicação parcial:** se o erro vier depois de mover 2 de 4 janelas, a divisão fica meio aplicada. "As janelas ficam onde estavam" é falso nesse caso.
  - **Erro repetido:** não está dito se a divisão continua marcada como suja depois do erro. Se continuar, o erro se repete a cada quadro e enche o log.
  - **Queda em todo login:** com o tiling sempre ligado e a Alternativa J rejeitada, uma queda logo depois do início se repete a cada login. A defesa do GNOME só desliga as extensões quando a queda acontece durante a inicialização.
  - **Mudança:**
    - Limpar a marca de suja mesmo quando houver erro.
    - Depois de N erros na sessão, desligar o tiling sozinho.
    - Gravar um marcador "tiling iniciado / sessão encerrada limpa". Se, ao entrar, o marcador mostrar que a sessão anterior caiu, começar com o tiling desligado.
    - Calcular todos os retângulos antes de aplicar o primeiro.

### Ciclo de vida das janelas e das listas por (área, monitor)

- **[Major] Linhas 211–228 e 238.** A chave das listas usa o número do monitor, e esse número não é estável.
  - **Ao conectar ou desconectar um monitor:** os números mudam e o monitor principal pode mudar.
    - Uma lista guardada com a chave de um monitor que saiu passa a valer para o monitor que herdou o número, com janelas que não estão lá.
    - O modo Monocle passa para outro monitor.
  - **Ao mudar uma janela de área ou de monitor:** o evento não informa a chave antiga. "Marca a divisão afetada" (no singular) deixa a divisão de origem sem refazer.
  - **Minimizar e tela cheia:** não está dito se a janela sai da lista ou continua nela, só filtrada.
    - Se sair, voltar de minimizada ou de tela cheia a põe no fim da lista e embaralha o layout.
    - O mesmo vale para o interruptor: religar descarta as trocas feitas pelo teclado.
  - **Mudança:**
    - Guardar uma ordem global por janela: um número sequencial, começando por `get_stable_sequence()`.
    - Em cada recálculo, montar as divisões filtrando as janelas pelo estado atual de cada uma.
    - Guardar por janela a última chave, para sujar a divisão antiga e a nova.
    - A troca pelo teclado troca os números de ordem.
    - O Monocle fica guardado pela área de trabalho mais um identificador estável do monitor (o conector), não pelo número.

- **[Major] Linhas 197–204.** A elegibilidade de cada janela só é avaliada uma vez.
  - **Cenário:** apps Electron, a Steam e janelas de abertura ("splash") às vezes nascem sem aceitar redimensionar, ou com `skip-taskbar`, e liberam isso depois.
  - **O que dá errado:** nenhum dos eventos da linha 232 cobre essa mudança. A janela fica solta para sempre, ou continua na divisão depois de virar filha de outra janela.
  - **Mudança:** reavaliar os filtros a cada recálculo. Também escutar `notify::` das propriedades relevantes, ou pelo menos `size-changed` com nova checagem de `allows_resize()`.

- **[Major] Linhas 255–257.** A regra do "primeiro quadro" está incompleta.
  - **Janelas já abertas:** não está definido como tratar janelas que já desenharam quando o tiling liga (ao iniciar, ao desbloquear, pelo Super+T). Elas não emitem `first-frame` de novo.
  - **Lugar na lista:** não está dito se a janela nova entra na lista ao ser criada ou no primeiro quadro.
    - Se entrar ao ser criada, as outras se reorganizam e deixam um buraco até o app desenhar.
    - Em `window-created`, `get_workspace()` pode ainda estar nulo, e aí a chave é desconhecida.
  - **Janela que nunca desenha:** não há prazo nem plano para uma janela aberta numa área de trabalho escondida, ou que nunca desenha.
  - **Mudança:**
    - A janela entra na lista no primeiro quadro.
    - Ao ligar, as janelas que já existem são tratadas como desenhadas.
    - Desconectar os sinais de cada janela em `unmanaging`, e nunca chamar uma janela depois de `unmanaged`.

- **[Major] Linhas 206–209 e 232.** Desmaximizar e sair da tela cheia disputam a janela com o Mutter e com o Shell.
  - **Cenário:** no instante de desmaximizar, o Mutter restaura o retângulo salvo e o Shell inicia a animação própria de mudança de tamanho, com uma cópia e ajustes de escala no mesmo ator.
  - **O que dá errado:** o recálculo do próximo quadro chama `move_resize_frame` e inicia a translação e a escala da extensão no mesmo ator. São duas animações brigando pela mesma janela.
  - **Risco maior:** é exatamente a situação em que o Forge derrubou o Shell (Alternativa C, linha 375).
  - **Mudança:** nesse caso, esperar o fim do efeito do Shell (`size-changed` mais o fim do efeito em `global.window_manager`) antes de pedir o retângulo, e não animar essa janela.

- **[Major] Linhas 337–339 e 322–326.** O encaixe por arrasto à borda (`edge-tiling`) prende a janela.
  - **Cenário:** a janela solta na borda lateral fica no estado de encaixe do Mutter, maximizada só na vertical.
  - **O que dá errado:**
    - A checagem de maximizada não pula essa janela.
    - As regras de encaixe do Mutter anulam o `move_resize_frame`.
    - A janela fica com meia tela, e a extensão a trata como "app que não aceita o tamanho".
    - Sair desse estado exigiria desmaximizar, o que a meta da linha 63 proíbe.
  - **Mudança:** desligar `edge-tiling` com o tiling ligado. Se não, tratar o estado de encaixe de forma explícita. Arrastar para o topo maximiza de verdade, e esse caso já está coberto.

### Animação por translação e escala

- **[Major] Linhas 264–276.** No Wayland, a translação imediata desenha a janela no lugar errado.
  - **Cenário:** no Wayland, o Mutter só aplica a nova posição junto com o novo tamanho, quando o app responde. Até lá o ator continua no lugar antigo.
  - **O que dá errado:** a translação `antigo − novo` aplicada já desloca a janela para `antigo + (antigo − novo)`. Ela salta para longe durante a espera.
  - **Detalhes que faltam:**
    - Janelas do XWayland mudam de lugar na hora, então os dois casos precisam de tratamento diferente.
    - O ator inclui a sombra e a margem invisível das decorações desenhadas pelo app, então tem outro tamanho que a moldura. O ponto fixo da escala precisa ficar na origem da moldura dentro do ator.
  - **Mudança:** aplicar translação e escala juntas no momento em que posição e tamanho mudam de fato (`size-changed` ou `position-changed`), calculadas a partir do retângulo da moldura e do retângulo do buffer.

- **[Major] Linhas 268–270.** Falta estado para pedidos que se sobrepõem.
  - **Cenário:** a divisão muda de novo antes de o app responder ao primeiro pedido.
  - **O que dá errado:**
    - A resposta atrasada ao primeiro pedido dispara a animação e o ajuste ao centro com o alvo errado.
    - Um app travado deixa o pedido pendente para sempre.
    - "Parte do ponto em que a janela está na tela" exige compor a moldura, a translação e a escala atuais, e isso não está descrito.
  - **Mudança:** guardar por janela `{alvo, número do pedido, prazo}`, ignorar respostas antigas e definir um prazo para desistir. A linha 283 ("logo depois") também precisa de um valor.

- **[Major] Linhas 255–266.** A extensão anima a janela nova por cima da animação de abertura do Shell.
  - **Cenário:** a janela nova recebe o retângulo no primeiro quadro, que é quando o Shell anima a abertura alterando a escala, o ponto fixo e a opacidade do mesmo ator.
  - **O que dá errado:** a escala da extensão interrompe essa animação, ou o fim dela devolve a escala a 1 no meio da animação da extensão.
  - **O mesmo vale** para a animação de minimizar.
  - **Mudança:** não animar a janela nova pela extensão, ou esperar o fim do efeito de abertura do Shell. Para as outras, cancelar as transições da extensão antes dos efeitos do Shell.

- **[Major] Linhas 345–346.** Desligar no meio de uma animação deixa janelas tortas.
  - **Cenário:** Super+T, `disable()` ou o bloqueio de tela durante uma animação.
  - **O que dá errado:** o ator fica com translação e escala parciais. A janela aparece num lugar e recebe cliques em outro.
  - **Mudança:** ao desligar, chamar `remove_all_transitions()` e repor translação 0 e escala 1 em toda janela da divisão. Também desconectar os sinais de cada janela, por exemplo com `connectObject` e `disconnectObject`.

- **[Major] Linhas 82–89.** A peça de maior risco não tem plano B.
  - **Cenário:** a prova da animação por translação e escala no Shell isolado falha.
  - **O que dá errado:** a Alternativa H, o único plano B viável, foi rejeitada, e o critério de abandono não está definido. O padrão de documento exige riscos e formas de reduzi-los.
  - **Mudança:** definir antes de implementar que, se a prova falhar, o plano B é só o deslize de posição. Fixar também um critério objetivo de abandono (por exemplo, uma queda atribuída ao tiling ou X dias sem a prova passar).

### Monocle e troca dos handlers de atalho

- **[Major] Linhas 316–317 e 308.** "Os três primeiros já são atalhos do Mutter e continuam sendo interceptados como hoje" não confere com o código.
  - **O que o código faz:** o `extension.js` só intercepta `toggle-tiled-left/right` (linhas 26 e 45–46). Super+F é o `toggle-maximized` nativo (`apply.sh`, linha 46), e nada o intercepta.
  - **O que isso implica:** interceptar `toggle-maximized` com `keybindings_set_custom_handler` substitui o comportamento nativo. Com o tiling desligado, há dois caminhos, e nenhum está descrito:
    - a extensão chama `maximize()` e `unmaximize()`, o que contraria a linha 63;
    - ou o handler é trocado para `null` a cada Super+T, o que contraria "um único lugar decide".
  - **Mudança:**
    - Corrigir a afirmação.
    - Definir a troca: registrar o handler ao ligar o tiling e passar `null` ao desligar.
    - Em `disable()`, sempre repor também `toggle-maximized`.

- **[Major] Linhas 292–300 e 306–314.** Faltam vários casos de borda do Monocle e da troca de lugar.
  - **Super+F sem janela da divisão em foco:** sem foco, foco num diálogo ou numa janela solta. Não está definido.
  - **Meta+Esquerda/Direita no Monocle:** só troca a ordem, sem efeito visível. O Krohnkite troca o foco nesse caso.
  - **Meta+Esquerda/Direita numa janela maximizada:** com o tiling desligado, o `_toggle` atual (linha 179) desmaximiza a janela, o que contraria "nunca maximizar nem desmaximizar" da linha 63. Com o tiling ligado, não está definido.
  - **Desligar no Monocle:** deixa todas as janelas empilhadas em tela inteira. Não está dito se isso é aceito.
  - **Mudança:** especificar cada um desses casos e ajustar a redação da meta da linha 63 para o que o código continua fazendo.

### Conformidade com o padrão

- **[Major] Linhas 351–456.** Os motivos de rejeição das alternativas não cumprem a Regra das Alternativas.
  - **Cenário:** A, B, E, F, H, I, J e K dizem só "Rejeitada pelo autor: escolheu X". O padrão pede um motivo técnico ou de escopo concreto.
  - **Caso mais grave:** a Alternativa J rejeita, sem motivo técnico, a defesa mais barata contra queda em todo login.
  - **Mudança:** escrever para cada uma a troca técnica que decidiu a escolha.

### Nits

- **[Nit] Linhas 46–56.** A meta diz "1 a 8 janelas", mas a tabela vai só até 5. Completar até 8 ou mudar a meta.
- **[Nit] Linhas 61–62 e 136–137, contra 336.** O `auto-maximize` desligado de vez no `apply.sh` muda o comportamento com o tiling desligado. Então "desligado, tudo como hoje" não é verdade, e a meta e o CUJ 6 precisam dizer isso.
- **[Nit] Linhas 216–217.** A chave "todas" depende de `workspaces-only-on-primary`, que nem o `apply.sh` nem o `verify.sh` fixam.
  - Fixar a chave no `apply.sh`, ou derivar a chave de cada janela por `is_always_on_all_workspaces()` em vez de usar uma regra por monitor.
- **[Nit] Linhas 316–320.** O schema novo precisa de `glib-compile-schemas` e de `settings-schema` no metadata. O `maximize-gaps.sh` hoje só cria o link.
  - O `verify.sh`, a linha 15 do `verify.sh`, o README (linhas 90–94) e o `ui_done` do `install.sh` também precisam ser atualizados.
- **[Nit] Linhas 182 e 235.** "Área de trabalho mudou" não diz qual divisão fica suja. Se a dock esconder e mostrar mudando a área de trabalho, todas as janelas daquele monitor são reanimadas a cada vez.
  - Definir quais divisões ficam sujas e se há um intervalo mínimo entre recálculos.
- **[Nit] Linhas 283–290.** O ajuste ao centro só acontece na resposta a um pedido. Um app que muda de tamanho sozinho depois disso fica desalinhado até o próximo evento de estrutura.
  - Também falta dizer o que acontece quando o ajuste chega no meio de uma animação (salto).
- **[Nit] Linha 64.** "Só a API pública para o tiling" não vale por inteiro. A área de trabalho usada no cálculo depende de `_updateRegions` e `_trackedActors`, que são internos (`extension.js`, linhas 13–15). Registrar isso como dependência.

**Veredito:** reprovado. O design precisa de revisão antes da implementação, por causa do Blocker do bloqueio de tela e dos Majors de animação no Wayland, ciclo de vida das listas, troca do handler de Super+F e recuperação após queda.

---

# Estrutura (egm-structural)

## Revisão estrutural do design: `/home/jefferson/Áreas/dotfiles/docs/designs/tiling-btree-gnome.md` (linhas 1–488)

Li o documento, o padrão `/home/jefferson/.claude/plugins/cache/egm/egm/0.1.1/resources/document_standards/feature-spec-standard.md` e os seis arquivos de contexto. A revisão está completa.

Estrutura atual: H1 → Overview → The Problem → Goals → Non-Goals → Open Questions → CUJs → Technical Plan (13 H3) → Alternatives Considered (12 H3, o último não é alternativa) → `---` → Non-Functional Requirements → `---`.

### Achados

- **[Blocker] Falta uma seção de riscos (o padrão exige "Risks & Mitigations" e a seção "Risks & Limits")** — Não existe essa seção. Os riscos estão espalhados por Open Questions (l. 82–89), "Ponto não resolvido" em Animação (l. 272–276) e Non-Functional Requirements (l. 474–479). O padrão pede, de forma explícita, implicações de segurança e limites de escala, e nenhum dos dois aparece. Os Goals falam em 1 a 8 janelas, mas o documento não diz o que acontece com 9 ou mais. Também não diz o que acontece se a animação por posição e escala falhar: l. 84–86 só afirma que "precisa de outro método", e a alternativa H, que seria esse plano B, foi rejeitada. — **Mudança:** criar `## Risks & Mitigations` entre o Technical Plan e as Alternatives. Mover para lá a queda de sessão (hoje na NFR l. 474), o risco da animação não provada (l. 82–87 e 272–276), a convivência com a extensão de cantos (l. 85–87), o limite de janelas, uma linha sobre segurança (mesmo que seja "sem superfície nova: só API local do Shell, sem rede nem arquivos") e um plano B explícito caso a prova da animação falhe.

- **[Major] Alternatives Considered: as rejeições não trazem o trade-off técnico (Alternatives Rule)** — As alternativas A, B, E, F, H, I, J e K terminam em "Rejeitada pelo autor: escolheu X". Isso registra uma preferência, não o motivo técnico ou de escopo que a regra exige. Em F, H e I o próprio texto lista prós a favor da opção rejeitada ("menor risco", "consenso da revisão do brainstorm") e não diz por que o custo compensa. — **Mudança:** em cada "Reason for Rejection", trocar "Rejeitada pelo autor" pelo trade-off concreto. Exemplos: H, "o requisito de efeito visual igual ao Plasma vale mais que o risco extra de X"; E, "a disputa por Super+F e Meta+Setas exigiria coordenação entre extensões".

- **[Major] l. 458–468, "Cortes da escada do Ponytail aceitos neste plano", na seção errada** — É um H3 dentro de Alternatives Considered, mas não é uma alternativa: lista decisões de escopo e de simplificação já tomadas. Também usa um termo nunca definido ("escada do Ponytail", que aparece ainda na l. 400). — **Mudança:** levar a lista para o Technical Plan (perto de "Escolhas do autor", l. 150) ou para Non-Goals. Definir o termo ou apontar para o documento de origem.

- **[Major] l. 46–57, Goals: a tabela não cobre o que a meta afirma** — O texto promete o mesmo resultado do Krohnkite "para 1 a 8 janelas", mas a tabela vai só até 5. A "tolerância de poucos pixels" também não tem número. — **Mudança:** completar a tabela até 8 linhas (ou reduzir a meta a 1–5) e fixar a tolerância em px.

- **[Major] l. 316, Atalhos: a referência ao código atual está errada** — O texto diz que "Os três primeiros já são atalhos do Mutter e continuam sendo interceptados como hoje". No `extension.js` só `toggle-tiled-left/right` são interceptados (`BINDINGS`, l. 26 e 46). Hoje Super+F é só o `toggle-maximized` nativo, configurado no `apply.sh` (l. 46), sem interceptação. Interceptar o Super+F é trabalho novo e não está descrito. — **Mudança:** corrigir para "Meta+Esquerda/Direita já são interceptados; Super+F (`toggle-maximized`) passa a ser interceptado" e dizer como é restaurado quando o tiling é desligado.

- **[Major] Technical Plan: falta a lista de arquivos afetados** — Fora do `apply.sh` (l. 336) e do texto genérico da l. 461–462, o plano não diz o que muda fora do `extension.js` e do `btree.js`. Pelo contexto, ficariam desatualizados ou precisariam de mudança: a mensagem de `ui_done` do `install.sh` l. 43 ("Tiling ainda não configurado"), o `README.md` l. 90–91 e l. 94 ("Não há tiling"), o cabeçalho do `maximize-gaps.sh` e do `extension.js` (l. 1, "Gaps no GNOME sem tiling"), o `verify.sh` l. 15 (não há conferência de `auto-maximize` nem do schema) e a instalação ou compilação do schema novo (l. 317–319), que o `maximize-gaps.sh` hoje não faz. — **Mudança:** acrescentar um H3 "Arquivos alterados" no Technical Plan, com uma tabela arquivo → mudança.

- **[Major] Falta como a entrega é verificada** — Os Goals e as Open Questions citam um "Shell isolado" e testes do `btree.js` fora do Shell (l. 167–168), mas nenhuma seção diz como isso roda, quais casos são cobertos e qual conferência vai para o `verify.sh`. O Goal "Não derrubar a sessão" não tem CUJ nem critério verificável. O Goal "muda de área de trabalho ou de monitor" (l. 44) também não tem CUJ. — **Mudança:** acrescentar `## Testing / Validation` depois do Technical Plan, com testes do `btree.js`, o roteiro no Shell isolado e as checagens do `verify.sh`. Acrescentar uma CUJ de mover a janela para outro monitor ou área de trabalho.

- **[Major] l. 88–89, Open Questions: "Critério de abandono"** — O item admite que não está definido e que foi descartado ("o autor considerou a pergunta irrelevante"). Uma pergunta aberta sem dono e sem prazo deixa a seção sem função. — **Mudança:** definir o critério (por exemplo, "se a prova da animação falhar ou houver N quedas, volta à alternativa B ou H") ou retirar o item e registrar a decisão em Risks & Mitigations.

- **[Nit] Ordem das seções** — Open Questions (l. 80) fica entre Non-Goals e CUJs, antes do plano que as questões afetam. Non-Functional Requirements (l. 472) fica depois de Alternatives e separada por `---`, longe de Goals. — **Mudança:** colocar NFR logo após Non-Goals e Open Questions no fim do design (antes do `---` da l. 487).

- **[Nit] Duplicações** — O estado ligado/desligado não gravado aparece em l. 154, l. 320, Alt J e l. 467–468. A ressalva da animação aparece em l. 82–87 e l. 272–276. — **Mudança:** manter uma fonte para cada assunto e referenciá-la nos outros pontos.

- **[Nit] Links ausentes** — Faltam links para o `btreelayout.ts` do Krohnkite, com versão ou commit (l. 166), para o repositório do Forge e para o estado "sem mantenedor" (l. 373), para o log ou registro da falha de segmentação (l. 375) e para a "revisão do brainstorm" (l. 417). — **Mudança:** acrescentar URL ou caminho de cada afirmação externa.

- **[Nit] Nome das teclas misturado** — O texto usa "Super+F" e "Super+T", mas "Meta+Esquerda/Direita". O `extension.js` e o README usam "Meta+F". — **Mudança:** escolher um nome e usá-lo no documento todo.

- **[Nit] l. 317–320, formatação** — A l. 317 passa da largura de quebra usada no resto do arquivo, e a l. 320 é uma frase solta grudada no parágrafo anterior, sem linha em branco. — **Mudança:** quebrar a l. 317 e separar a l. 320 em parágrafo próprio, ou movê-la para a seção de estado.

- **[Nit] Idioma dos títulos** — Os H2 estão em inglês e os H3 do Technical Plan em português. — **Mudança:** padronizar um idioma nos títulos.

**Veredito:** reprovado na estrutura. A seção de riscos exigida pelo padrão não existe (Blocker), e ainda faltam as rejeições técnicas nas alternativas, a lista de arquivos afetados e a validação, além da referência errada ao Super+F.

---

# Escrita (egm-style)

### Revisão de estilo: /home/jefferson/Áreas/dotfiles/docs/designs/tiling-btree-gnome.md (linhas 1–488)

Li o documento e a persona `/home/jefferson/.claude/plugins/cache/egm/egm/0.1.1/agents/style.md`. Não recebi guia de estilo além da persona, então não houve conferência contra um padrão externo.

#### Achados, do maior impacto para o menor

1. **[Major] linhas 12, 18, 183, 199, 235, 330–331** — "área de trabalho" — O termo aparece com três sentidos:
   - espaço de trabalho virtual (l. 12, 216);
   - região do monitor sem a barra e a dock, o *work area* (l. 18, 183, 235, 330);
   - tipo de janela *desktop* (l. 199).

   Na l. 235, "mudança da área de trabalho do monitor" pode ser lida como troca de espaço de trabalho. Proposta: manter "área de trabalho" só para o espaço virtual. Para o *work area*, usar "área útil do monitor", definida uma vez: "a tela menos a barra, a dock e o gap externo". Na l. 199, escrever "nem a janela do fundo da tela (tipo *desktop*)".

2. **[Major] linhas 46–56** — "O resultado para 1 a 8 janelas [...] dentro de uma tolerância de poucos pixels" — A tabela para em 5 janelas e "poucos pixels" não tem número. Proposta: completar a tabela com as linhas 6, 7 e 8 ou trocar para "1 a 5 janelas". Trocar a tolerância por um número: "com diferença de no máximo N px em cada borda".

3. **[Major] linhas 213, 98, 145, 206 e seguintes** — "Cada divisão é uma lista ordenada de janelas" — "Divisão" quer dizer duas coisas: o conjunto de janelas de um par (área, monitor) e o arranjo geométrico ("refaz a divisão", "a divisão de três janelas"). Proposta: chamar o conjunto de "grupo" ("Cada grupo é uma lista ordenada de janelas, identificado por (área de trabalho, monitor)"). Deixar "divisão" ou "layout" só para o arranjo.

4. **[Major] linhas 99 e 121** — "uma sobre a outra" — Na l. 99 a expressão quer dizer empilhadas na vertical. Na l. 121 quer dizer sobrepostas em profundidade. Proposta: na l. 99, "uma em cima da outra, cada uma com metade da altura". Na l. 121, "as quatro ocupam a área inteira, sobrepostas, com a janela em foco na frente".

5. **[Major] linhas 286–287 contra 156, 441–448** — "maior que o lugar: deixa presa ao canto de cima à esquerda do lugar" — A tabela de escolhas diz só "centralizado". A Alternativa K rejeita "fica preso ao canto", mas o plano usa exatamente isso quando a janela é maior que o lugar. Proposta para a l. 156: "fica no lugar: centralizada se menor, presa ao canto superior esquerdo se maior". Na l. 441, trocar o título por "fica preso ao canto também quando é menor que o lugar".

6. **[Major] linhas 206–209** — "continua contando como janela da divisão e mantém o lugar dela" — Não fica claro se o lugar da janela maximizada fica reservado (vazio por baixo dela) ou se as outras se repartem sem ela. A frase também não aparece na lista de condições das l. 197–204. Proposta: "continua na lista, na mesma posição da ordem; o retângulo dela fica reservado e as outras janelas não o ocupam. A extensão não a move enquanto estiver maximizada; ao desmaximizar, o grupo é recalculado."

7. **[Major] linha 65** — "Um erro no tiling deixa as janelas onde estão; não encerra a sessão." — Isso promete mais do que o plano entrega (CALIBRATE). A proteção das l. 347–349 pega exceções de JavaScript, mas não uma falha de segmentação do Mutter, que foi o modo de queda do Forge (l. 375). Proposta: "Uma exceção de JavaScript num tratador de evento é registrada no log e deixa as janelas onde estão. Falhas dentro do Mutter não são capturáveis; as regras de Non-Functional Requirements reduzem a chance delas."

8. **[Major] linhas 84, 275, 485** — "Shell isolado" — É jargão sem definição e é o critério de prova de duas decisões. Proposta, na primeira ocorrência: "Shell isolado (uma instância aninhada do GNOME Shell numa janela, iniciada com `<comando exato>`, sem afetar a sessão em uso)".

9. **[Major] linhas 89, 400, 417, 458** — "brainstorm", "escada do Ponytail", "revisão do brainstorm" — Termos do processo interno sem definição. Quem lê sem contexto não sabe o que é a "escada do Ponytail" nem o que "cortes" aceitos quer dizer. Proposta: uma frase na Overview ("Escada do Ponytail: etapa de revisão que propõe cortes de escopo ao plano") ou trocar por "revisão de escopo".

10. **[Major] linhas 88–89** — "Critério de abandono. Não definido. O autor considerou a pergunta irrelevante" — Uma Open Question marcada como irrelevante não leva a nenhuma decisão (DROP ou resolver). Proposta: tirar o item ou escrever o critério, por exemplo: "Se a prova de animação falhar com N janelas, a meta de animação cai para deslize de posição (Alternativa H)".

11. **[Major] linha 86** — "a extensão de cantos" — Não diz qual extensão. Proposta: "a extensão `<nome>@<autor>`, que arredonda os cantos das janelas aplicando um efeito ao ator".

12. **[Nit] linhas 26–27, 137, 308–310** — "Super+F" / "Meta+Esquerda" — Mesma tecla com dois nomes. Proposta: usar "Super" em todo o documento (Super+Esquerda, Super+Direita).

13. **[Nit] linha 74** — "Os 500 ms de duração da animação e os 20 px de gap embaixo que o Plasma usa." — O item não diz o que fica fora do escopo. Proposta: "Reproduzir os 500 ms de animação e os 20 px de gap inferior do Plasma; aqui a animação dura 250 ms e o gap é 12 px em todos os lados."

14. **[Nit] linha 59** — "com movimento visível" — É vago, e o número existe na l. 266. Proposta: "com uma animação de 250 ms, inclusive quando várias mudam juntas".

15. **[Nit] linhas 63–64** — "usa só a API pública do Shell e do Mutter para o tiling" — A l. 278 mantém o método que usa funções internas (l. 426), e a l. 392 cita "o mesmo método interno do Shell" que a extensão troca (CALIBRATE). Proposta: "o código novo de tiling usa só API pública; o método atual de animação, que usa funções internas, fica restrito ao tiling desligado".

16. **[Nit] linhas 226–228** — "A ordem da lista é a ordem em que as janelas entraram. [...] O foco nunca muda a ordem." — A frase contradiz a troca pelo teclado (CUJ 5, l. 313). Proposta: "A ordem inicial é a de entrada; janela nova entra no fim. Só a troca pelo teclado muda a ordem; o foco não muda."

17. **[Nit] linhas 222–224** — "O Mutter tem uma função que diz se a janela está em todas as áreas por causa do monitor" — A função não é nomeada. Proposta: citar o método de `Meta.Window` usado e a chave `workspaces-only-on-primary` que explica a l. 216.

18. **[Nit] linhas 272–276** — "É isso que a prova no Shell isolado precisa mostrar." — "Isso" é ambíguo, porque pode ser a falha ou o plano. Proposta: "A prova no Shell isolado precisa mostrar que a janela não aparece encolhida com esse escalonamento atrasado." Remeter também à Open Question da l. 82.

19. **[Nit] linha 266** — "Translação e escala são levadas a zero e a um em 250 ms." — Proposta: "A translação vai a zero e a escala vai a um, ambas em 250 ms."

20. **[Nit] linhas 12 e 34–36** — "o Krohnkite", "o Forge derrubou a sessão" — O Krohnkite não é apresentado. A l. 36 também generaliza "as que têm versão não fazem divisão automática", mas a l. 382 admite que a Tiling Shell não foi testada (CALIBRATE). Proposta: "o Krohnkite (script de tiling do KWin)" e "as que têm versão não anunciam divisão automática em árvore; a Tiling Shell não foi testada".

**Veredito:** é preciso revisar antes de aprovar. Os achados 1, 3 e 4 usam o mesmo termo com sentidos diferentes, e os achados 2, 5 e 6 deixam a regra ambígua ou contraditória, o que impede implementar sem perguntar ao autor.
