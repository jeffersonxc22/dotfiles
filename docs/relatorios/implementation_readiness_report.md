# Estágio 9: Prontidão para implementação

Alvo: `docs/designs/tiling-btree-gnome.md`, linhas 489 a 711. Três revisores sem contexto da conversa, em paralelo.
Totais: 1 Blocker (afirmação falsa sobre o Super+F), cerca de 45 Major, cerca de 30 Nit. Os três concluem que o plano não está pronto.

---

# Prontidão para implementar (egm-implementation-readiness)

## Prontidão para implementação: `docs/designs/tiling-btree-gnome.md`, linhas 489 a 711

Li o documento inteiro (1 a 711), a persona, o padrão e os 9 arquivos de contexto. Tudo foi lido; a revisão está completa.

### Arquivo por arquivo

**1. `btree.js`: não dá para implementar só com o que está escrito.**
- [Major] L515-517 e L526-528. A regra fica no código do Krohnkite, que não está no repositório. O plano não diz qual repositório (o original ou o fork para KDE 6), nem qual commit, nem a regra em si. O texto diz só "a quantidade de janelas que o Krohnkite calcula". O que escrever:
  - o URL e o commit do Krohnkite;
  - a regra explícita: a parte primária recebe `floor(n/2)`, como a tabela de L50-56 sugere para 3 e 5; o primeiro nível divide lado a lado e os seguintes alternam;
  - como o gap é descontado em cada divisão;
  - o arredondamento para inteiros. `move_resize_frame` exige inteiros, e a tolerância do teste é de 1 px.
- [Nit] L522. Falta o formato de `area`, que deve ser `{x, y, width, height}`. Falta dizer se a exportação é nomeada (`export function btreeRects`). Falta o texto exato do aviso de copyright.

**2. `extension.js`: não dá para implementar sem várias decisões.**
- [Major] L539 e L232-236. "Eventos de estrutura listados no plano técnico" não diz quais sinais escutar. Escrever o mapa de evento para sinal (`window-created`, `unmanaged`, `notify::minimized`, `notify::fullscreen`, o sinal de maximizado do GNOME 51, `workspace-changed`, `window-entered-monitor`/`window-left-monitor`, `grab-op-begin`/`grab-op-end`, `workareas-changed`, `monitors-changed`).
  - Há uma ambiguidade a resolver: "área de trabalho" quer dizer workspace em L13 e L211, e workarea em L18 e L330. Em L182 ("área de trabalho mudou") e L235 não dá para saber qual é.
  - Falta dizer se a troca da área ativa refaz alguma divisão.
  - Falta um mapa inverso janela → chave. Sem ele não dá para marcar como suja a divisão de origem quando a janela muda de área ou de monitor. O pseudocódigo de L562-567 não tem esse mapa.
- [Major] L541. Falta o mecanismo de "antes do próximo quadro". Escrever `global.compositor.get_laters().add(Meta.LaterType.BEFORE_REDRAW, …)`, ou o equivalente no GNOME 51.
- [Major] L255-257. "Depois de desenhar seu primeiro quadro" não está na seção do arquivo 2. Escrever:
  - o sinal (`first-frame` do `WindowActor`);
  - se a janela entra na lista na criação, com as outras se reorganizando antes, ou só no primeiro quadro;
  - se o filtro de L197-204 é reavaliado depois. `allows_resize`, `skip_taskbar` e `transient_for` podem mudar depois da criação.
- [Major] L222-224 e L564. A função do Mutter não tem nome. Escrever `is_on_all_workspaces()` contra `is_always_on_all_workspaces()` e qual decide cada caso.
  - Falta o formato da chave. Um `Map` com tupla compara por identidade, então a chave precisa ser uma string, por exemplo `"3:0"` ou `"all:1"`.
  - Falta o que acontece com as listas quando monitores somem ou mudam de índice em `monitors-changed`.
  - O documento supõe `workspaces-only-on-primary=true` sem conferir essa chave.
- [Major] L579, pular a janela "se já está em ret". Falta o critério: igualdade exata, tolerância de `SLACK`, ou comparação com `pedidos[janela]`. Com terminais que arredondam o tamanho, a igualdade exata faz cada recálculo pedir e animar de novo.
- [Major] L585-587 e L281-290, centralização.
  - "Logo depois de um pedido" não tem janela de tempo, e `pedidos` nunca é limpo.
  - Falta excluir as janelas maximizadas, em tela cheia ou em arrasto. Sem isso, um maximizar nativo dispara `size-changed` e a extensão "centraliza" a janela maximizada.
  - Falta dizer se menor e maior são avaliados por eixo, para o caso de uma janela mais larga e mais baixa que o lugar.
  - Falta dizer como a centralização convive com uma translação em curso.
- [Major] L251-253, L261-276 e L583, animação.
  - Faltam o ponto de pivô da escala, a curva (`EASE_OUT_QUAD`, como `MOVE_MS`?) e o sinal em que a escala é aplicada.
  - Falta o que fazer quando o tamanho não muda (só translação).
  - Falta a conversão entre o retângulo do frame e o retângulo do ator. O ator inclui sombra e decoração do cliente, então translação e escala calculadas pelo frame ficam deslocadas.
  - Há uma contradição. L251/L580 mandam guardar o "retângulo atual" (o frame lógico). L269-270 mandam partir de "onde a janela está na tela" ao interromper uma animação. Escrever o cálculo do retângulo visível a partir de `translation_*` e `scale_*`, e chamar `remove_all_transitions()`.
- [Major] L308, L316 e L546-547, Super+F. L316 diz que Super+F "já é" interceptado, e isso é falso: `BINDINGS` (extension.js L26) só cobre `toggle-tiled-left/right`. Com o tiling desligado, "voltar ao tratador nativo" a partir de um tratador próprio obriga a extensão a chamar `maximize()` ela mesma, o que viola L63-64.
  - Escrever que `toggle-maximized` ganha um tratador próprio ao ligar o tiling e volta a `set_custom_handler(…, null)` ao desligar.
  - Fazer o mesmo, ou dizer que não se faz, para Meta+Esquerda/Direita. Hoje `_toggle` chama `win.unmaximize()`.
- [Major] L306-314. Falta o que Super+F e Meta+Esquerda/Direita fazem, com o tiling ligado, quando a janela em foco não está em nenhuma divisão (diálogo, janela fixa, minimizada) ou está maximizada. As opções são: nada, comportamento de hoje, ou maximizar nativo.
- [Major] L345 e L536, desligar e religar.
  - Falta zerar a translação e a escala de animações em curso. Sem isso, uma janela pode ficar escalada.
  - Falta dizer se `monocle` e a ordem trocada sobrevivem a desligar e religar. L227-228 diz que, ao ligar, a ordem é a de criação; isso descarta as trocas? Escrever `get_stable_sequence()` como a fonte da ordem de criação.
- [Major] L551-553. Falta o formato da linha de depuração. O arquivo 7 depende dela: escrever o prefixo, a chave e o formato de cada retângulo.
  - Falta a saída que o passo 1 precisa: o frame que a janela assumiu, e a escala e a translação do ator ao fim. Sem isso, o critério de L497-499 não tem de onde ser lido. Ver o arquivo 7.
- [Nit] L556-558. Dar o nome do campo interno (`Main.layoutManager._startingUp`) e do sinal (`startup-complete`).
- [Nit] L548. Escrever a chamada exata: `Main.wm.addKeybinding('toggle-tiling', settings, Meta.KeyBindingFlags.NONE, Shell.ActionMode.NORMAL, …)`, com o `removeKeybinding` em `disable`.
- [Nit] L313. Falta dizer se a troca com a anterior ou a próxima considera minimizadas e janelas em tela cheia.
- [Nit] O cabeçalho do extension.js (L1-15, "Gaps no GNOME sem tiling", com a lista de API interna) precisa ser atualizado. O plano não menciona isso.

**3. Schema: implementável.**
- [Nit] Escrever a `path` (`/org/gnome/shell/extensions/maximize-gaps/`), o tipo `as`, o padrão `['<Super>t']` e o summary.

**4. `metadata.json`: implementável com pequenas lacunas.**
- [Nit] Escrever:
  - `"settings-schema": "org.gnome.shell.extensions.maximize-gaps"`;
  - `"session-modes": ["user", "unlock-dialog"]`;
  - o texto exato da descrição;
  - se `version` sobe para 2.

**5. `.gitignore`: implementável.**
- [Nit] Escrever o padrão exato, por exemplo `desktop/gnome/extensions/**/schemas/gschemas.compiled`.

**6. `btree.test.mjs`: não dá para implementar só com o documento.**
- [Major] L621-623. Os valores esperados viriam de "rodar o código original do Krohnkite", mas o plano não diz:
  - qual repositório e commit;
  - qual ambiente roda o código. É TypeScript feito para o KWin, então rodá-lo exige Node ou tsc e um arnês, ou seja, uma dependência nova não declarada;
  - quem gera os valores nem em que passo.

  Escrever a tabela dos 8 casos no próprio documento, ou o procedimento completo de geração.
- [Nit] Faltam a origem `x,y` da área de 1896×1024, como o teste sinaliza falha (código de saída diferente de zero), e os casos de borda (`count 0`, dimensões ímpares).
- [Nit] O texto não define a relação entre a tolerância de 1 px (L621) e os "poucos pixels" de L47.

**7. `headless.sh`: não dá para implementar sem decisões.**
- [Major] L631-636.
  - Falta a linha de comando do `gnome-shell` (headless, `--virtual-monitor` com quais resoluções).
  - Falta quais variáveis isolar: `XDG_RUNTIME_DIR`, `XDG_CONFIG_HOME`, `XDG_DATA_HOME` e o backend do GSettings. Diga qual delas guarda o "marcador" de L640.
  - Falta como a extensão é instalada e habilitada ali, e quem compila o schema nesse ambiente. `maximize-gaps.sh` só muda no passo 4.
  - Falta o programa cliente que abre as "janelas de teste" e a duração de "espera".
  - Falta a interface de argumentos (N e um ou dois monitores).
- [Major] L634-635. Não há fonte para "os [retângulos] que as janelas assumiram": `Eval` pelo D-Bus fica desligado e a linha de depuração só tem os pedidos. A saída só falha com erro no log (L635), sem comparar com `btreeRects` nem com os critérios do passo 1. Falta também o padrão de log considerado "erro da extensão": um erro de carga não leva o prefixo `maximize-gaps:`.
- [Major] Os cenários não estão enumerados (fechar, diálogo, Monocle, troca, interruptor, app que recusa tamanho). O padrão exige casos de teste específicos.

**8. `maximize-gaps.sh`: implementável.**
- [Nit] Escrever o comando: `glib-compile-schemas "$here/extensions/$uuid/schemas"`, antes do `enable`.

**9. `apply.sh`: implementável.**
- [Nit] Escrever `gs org.gnome.mutter auto-maximize false` e em qual bloco ela entra.

**10. `verify.sh`: implementável com lacunas.**
- [Major] L667. Para rodar o teste do cálculo, verify.sh é carregado por `common/verify.sh` e não define `$repo`. O plano não diz como resolver o caminho de `tests/btree.test.mjs`.
- [Nit] Falta dizer se a conferência do schema verifica só a existência de `gschemas.compiled` ou também se está atualizado. Falta o título novo exato de L15.

**11. `install.sh`: implementável.**
- [Nit] Escrever os textos novos do passo 4 e do `ui_done`.

**12. `desktop/gnome/README.md`: implementável.**
- [Nit] Os textos ficam livres, o que é aceitável para documentação. Faltam o local exato da nota sobre desligar e os comandos citados.

**13. `README.md` da raiz.**
- [Major] L694-695. A linha nova de Meta+T precisa das colunas Plasma e COSMIC. No Plasma, o padrão do Krohnkite para ligar e desligar o tiling é Meta+T, mas o documento não confirma isso. No COSMIC, o próprio README (L191) diz que Meta+T abre o terminal. O plano não diz o que escrever. O mesmo vale para as colunas Plasma e COSMIC de Meta+Esquerda/Direita.

**14. O próprio documento.**
- [Nit] L698-702. Está marcado como "(Create)", mas o arquivo já existe. Falta dizer o que muda na "forma final" (Status?). O arquivo 14 também não aparece em nenhum passo da ordem de execução (L495-506).

### Arquivos que o plano deveria tocar e não lista

- [Nit] `README.md` da raiz, L97-98: "`desktop/gnome/install.sh`, 4 etapas" (já está errado, são 5) e a lista de etapas sem o tiling. L26 não cita `tests/`.
- [Nit] Cabeçalho de `extension.js` (L1-15), coberto no item 2. Não chega a ser um arquivo a mais, mas a mudança não está escrita.

### Ordem de execução e critérios de pronto

- [Major] Passo 1, L495-497. A "versão mínima do `extension.js`" substitui o arquivo que está ligado por symlink à sessão real (`maximize-gaps.sh`, L16). Um logout durante o desenvolvimento carregaria o protótipo sem os gaps, e o repositório fica num estado não utilizável entre os passos 1 e 3. Escrever onde o protótipo mora (cópia fora do caminho ligado, ou branch) e como o `headless.sh` o carrega.
- [Major] Passo 1, L497-499. O critério não é observável com o que o arquivo 7 imprime (ver os itens 2 e 7). A Open Question (L84-87) também exige provar a convivência com a extensão de cantos antes do resto, mas o Shell isolado não tem essa extensão (L643-644). Essa parte só seria vista no passo 5, depois de tudo escrito. Decidir se ela entra no passo 1, na sessão real, ou se fica explicitamente adiada.
- [Major] Passos 3 e 4, L502-504. Não têm critério de pronto: "testados no Shell isolado com clientes reais" não diz quais cenários nem o resultado esperado. O passo 3 depende do schema compilado e do `.gitignore`, que só entram no passo 4.
- [Nit] Passo 2. Depende dos valores do Krohnkite (item 6), sem dizer como obtê-los.
- A sequência em si (prova, cálculo, integração, instalação, sessão real) é viável e a dependência está na direção certa.

**Veredito:** não está pronto. Há 0 Blockers e 20 achados Major. Os mais graves:
- a regra do BTree e os valores esperados dependem de código externo sem versão fixada;
- o tratamento de Super+F com o tiling desligado contradiz a meta de nunca maximizar;
- a animação não define a conversão entre frame e ator nem a interrupção;
- o roteiro do Shell isolado não tem como medir o critério de saída do passo 1.

Cada um obriga quem implementa a tomar uma decisão de design que o documento não tomou.

---

# Exatidão e reuso contra o código (egm-codebase-details)

## Revisão de exatidão e reuso: linhas 489 a 711 de `/home/jefferson/Áreas/dotfiles/docs/designs/tiling-btree-gnome.md`

Li o documento todo, os 11 arquivos do GoldfishContext, `common/verify.sh`, `desktop/gnome/packages.cachyos.txt` e o `install.sh` da raiz. O que depende do funcionamento interno do GNOME Shell ou do Mutter, e não aparece no repositório, está marcado como "não verificado". Não usei `comprehension_report.md`, `critic_report.md` nem os outros relatórios que estão na raiz do repo, porque não fazem parte do contexto fornecido.

### Afirmações que contradizem o código

- **[Blocker] l. 316 (herdada pelo plano em l. 544-547): "Os três primeiros já são atalhos do Mutter e continuam sendo interceptados como hoje."**
  - **O que o código mostra:** a extensão hoje intercepta só `toggle-tiled-left` e `toggle-tiled-right` (`extension.js:26` e `extension.js:45-46`). Super+F é o `toggle-maximized` nativo, ligado em `apply.sh:46`, e a extensão não o intercepta.
  - **Correção:** dizer que o `toggle-maximized` passa a ser interceptado com `Meta.keybindings_set_custom_handler`. Fixar como o plano volta ao nativo com o tiling desligado. Uma opção é registrar o handler ao ligar o tiling e passar `null` ao desligar, como já faz `extension.js:67`. A outra é deixar o handler fixo; nesse caso ele não pode chamar `maximize()`, para não ferir a meta da l. 63.

- **[Major] l. 63-65 e l. 477 contra l. 545-547: "nunca maximiza nem desmaximiza".**
  - **O que o código mostra:** o `_toggle` que o plano mantém com o tiling desligado chama `win.unmaximize()` (`extension.js:178-180`).
  - **Correção:** restringir a regra ao tiling ("o tiling nunca..."). Dizer também o que Meta+Esquerda/Direita fazem com o tiling ligado numa janela maximizada. Hoje o atalho desmaximiza primeiro.

- **[Major] l. 556-559: "o tiling lê um único campo interno... O restante usa só API pública".**
  - **O que o código mostra:** a extensão já depende de `_updateRegions`, `_queueUpdateRegions` e `_trackedActors` (`extension.js:52`, `62` e `101`). Também depende de `_shouldAnimateActor`, `_prepareAnimationInfo`, `_resizePending` e `_clearAnimationInfo` (`extension.js:144-153`).
  - **Problema adicional:** o campo usado não tem nome. Provavelmente é `Main.layoutManager._startingUp`, junto com o sinal `startup-complete` (não verificado).
  - **Correção:** dizer o nome do campo e do sinal. Dizer que o resto da extensão continua com API interna.

- **[Major] l. 531-559 (arquivo 2): o plano não manda reescrever o cabeçalho do `extension.js`.**
  - **O que o código mostra:** `extension.js:1` diz "Gaps no GNOME sem tiling". `extension.js:13-15` lista as APIs internas.
  - **Correção:** incluir no arquivo 2 a reescrita das linhas 1-15.

- **[Nit] l. 698: arquivo 14 marcado como "(Create)".**
  - **O que o repositório mostra:** `docs/designs/tiling-btree-gnome.md` já existe.
  - **Correção:** marcar como "(Modify)". Pela l. 504 ele também não pertence a nenhuma fase; incluí-lo na fase 4.

- **[Nit] l. 710: a lista de rascunhos fora do escopo está incompleta.**
  - **O que o repositório mostra:** a raiz também tem `comprehension_report.md`, `critic_report.md`, `intermediate_zoom_out_report.md` e `zoom_out_report.md`.
  - **Correção:** listá-los, ou dizer "todos os `*_report.md` e rascunhos da raiz".

### Afirmações conferidas e corretas

- Arquivo 5: a extensão é instalada por symlink (`maximize-gaps.sh:16`), então o `gschemas.compiled` seria gerado dentro do repositório. O `.gitignore` atual não cobre esse arquivo.
- Arquivo 9: a linha de Super+F e o comentário "ocupa a área toda" estão em `apply.sh:46`.
- Arquivo 10: o título "Meta+F com gaps" está em `verify.sh:15`.
- Arquivo 11: o título do passo 4 está em `install.sh:35` e a frase "Tiling ainda não configurado" em `install.sh:43`.
- Arquivo 12: os três pontos citados existem no README do GNOME: a linha do `maximize-gaps.sh` (`desktop/gnome/README.md:16`), "Tiling: não configurado" (`:90-91`) e o item Gaps com "Não há tiling" (`:94`).
- Arquivo 13: a linha de Meta+F está em `README.md:193`.
- "Arquivos que não mudam": o `install.sh` da raiz só chama `desktop/$desktop/install.sh` (`install.sh:27-28`). `extensions.sh` e `panel-text.sh` não são afetados.

### Código existente que o plano deveria reusar e não reusa (duplicação)

- **[Major] l. 522-525 (count 2): duas regras para "metade esquerda, metade direita".**
  - **O que o código mostra:** `_layouts()` (`extension.js:130-137`) já calcula as metades com `Math.floor((area.width - GAP) / 2)` e encosta a direita na borda. O `btreeRects` faria a mesma conta de novo.
  - **Correção:** dizer se `_layouts` passa a chamar `btreeRects(2, area, GAP)` ou se fica como está. Se ficar, exigir que o teste confira que as duas regras dão o mesmo retângulo.

- **[Major] l. 579 ("pula se... já está em ret"): a tolerância da comparação não está definida.**
  - **O que o código mostra:** já existem `SLACK = 32` (`extension.js:23`) e a função `near` (`extension.js:188`).
  - **Correção:** reusar `near` e `SLACK`, ou fixar outra tolerância. Sem tolerância, apps que arredondam o tamanho (o terminal do CUJ 7) são reaplicados a cada recálculo.

- **[Major] l. 567 (`pedidos: Map<janela, retângulo>`): o tipo de mapa diverge do código atual.**
  - **O que o código mostra:** o código usa `WeakMap` para o estado por janela (`extension.js:42`).
  - **Problema:** um `Map` segura janelas destruídas. O plano não diz quando as entradas saem do mapa.
  - **Correção:** usar `WeakMap`, ou dizer que a entrada é removida em `unmanaged`.

- **[Major] l. 541 e l. 569 (recálculo único antes do próximo quadro): o plano não diz como a fonte agendada é cancelada.**
  - **O que o código mostra:** o padrão atual é o `this._timeouts` (`extension.js:43`), limpo em `disable()` (`extension.js:72-73`).
  - **Correção:** nomear a API do agendamento. Provavelmente é `global.compositor.get_laters().add(Meta.LaterType.BEFORE_REDRAW, ...)` (não verificado). Dizer que o id é guardado e removido em `disable()` e também ao desligar com Super+T.

- **[Major] l. 531-559: o plano não descreve as mudanças em `disable()`.**
  - **O que o código mostra:** o `disable()` atual (`extension.js:65-74`) só desfaz os atalhos de metade, a injeção, as faixas e os temporizadores.
  - **Correção:** listar o que entra nele: `Main.wm.removeKeybinding('toggle-tiling')`, a volta do `toggle-maximized` ao padrão, a desconexão de todos os sinais e o fim das animações em curso. Para essas, zerar `translation_x/y` e `scale_x/y` e chamar `remove_all_transitions`.

- **[Nit] l. 266 e l. 583: duração e curva da animação nova.**
  - **O que o código mostra:** já existem `MOVE_MS = 250` (`extension.js:25`) e `Clutter.AnimationMode.EASE_OUT_QUAD` (`extension.js:169`).
  - **Correção:** citar os dois como valores reusados.

- **[Nit] l. 549-550: o prefixo `maximize-gaps:` não é aplicado ao erro que já existe.**
  - **O que o código mostra:** o erro das faixas é registrado com `console.error(e)` sem prefixo (`extension.js:58`).
  - **Consequência:** o `headless.sh`, que filtra pelo prefixo (l. 635), não veria esse erro.
  - **Correção:** aplicar o prefixo também ali.

- **[Nit] l. 582: a chamada `move_resize_frame(ret)` não tem a assinatura real.**
  - **O que o código mostra:** a chamada real é `move_resize_frame(user_op, x, y, w, h)`, e o código atual passa `true` (`extension.js:158`).
  - **Correção:** fixar o valor de `user_op` para o tiling.

- **[Major] l. 647-653 (arquivo 8): o `maximize-gaps.sh` não confere os comandos que usa.**
  - **O que o código mostra:** `apply.sh:18-20` e `extensions.sh:24-26` conferem os comandos antes de usar. O `maximize-gaps.sh` não tem essa conferência.
  - **Lacunas:** o plano não diz a linha de compilação (`glib-compile-schemas "$here/extensions/$uuid/schemas"`). Não pede a conferência de `glib-compile-schemas`. Não diz se o schema é compilado antes do `ln` ou só antes do `enable`.
  - **Não verificado:** a afirmação "foi o erro que impediu o Forge de ligar".
  - **Correção:** copiar o laço `for cmd in ...` do `apply.sh` e escrever o comando exato.

- **[Major] l. 663-671 (arquivo 10): as três conferências não têm comando definido.**
  - **O que o código mostra:** o helper é `check` (`common/verify.sh:15-18`), e `$repo` já está definido no escopo (`common/verify.sh:7`). O padrão de linha com `gsettings` está em `verify.sh:3`.
  - **Correção:** escrever as três linhas:
    - `check ... test -f "$repo/desktop/gnome/extensions/maximize-gaps@dotfiles/schemas/gschemas.compiled"`;
    - `check ... bash -c '[[ $(gsettings get org.gnome.mutter auto-maximize) == false ]]'`;
    - `check ... gjs -m "$repo/desktop/gnome/tests/btree.test.mjs"`.
  - **Dependência:** `gjs` não aparece em `desktop/gnome/packages.cachyos.txt`. Como o GNOME Shell depende dele, deve estar instalado (não verificado).

- **[Nit] l. 655-661 (arquivo 9): a linha nova do `apply.sh` não está escrita.**
  - **Contexto:** a única linha de `org.gnome.mutter` está em `apply.sh:29`, na seção de áreas de trabalho.
  - **Correção:** dar a linha (`gs org.gnome.mutter auto-maximize false`) e a seção em que ela entra.

- **[Major] l. 680-689 (arquivo 12): os testes novos não entram na tabela de arquivos.**
  - **O que o código mostra:** a convenção do `desktop/gnome/README.md:7-19` é uma linha da tabela para cada arquivo da pasta.
  - **Correção:** incluir `tests/btree.test.mjs` e `tests/headless.sh` na tabela.

- **[Major] l. 691-695 (arquivo 13): as células das linhas novas não estão definidas.**
  - **O que o código mostra:** a tabela tem as colunas Plasma, COSMIC e GNOME (`README.md:182`). No COSMIC, Meta+T é o atalho padrão de terminal (`README.md:191`).
  - **Correção:** escrever o conteúdo de cada célula.

### Lacunas de prontidão (regra de zero decisão)

- **[Major] l. 495-500: a fase 1 não deixa o repositório estável.**
  - **Problema:** a fase 1 troca o `extension.js` por uma "versão mínima" que só repõe quatro janelas, o que tira os gaps e os atalhos de hoje.
  - **Correção:** dizer se é um arquivo descartável, fora do repo ou num ramo, ou se o código mínimo entra no `extension.js` atual sem remover nada.
  - **Também falta:** como o `headless.sh` mede "escala ou translação diferente do normal ao fim". A linha de depuração da l. 551-553 só registra os retângulos pedidos. Incluir `scale_x/y` e `translation_x/y` do ator no log.

- **[Major] l. 501-504: ordem das fases.**
  - **Problema:** os arquivos 3 e 4 (schema e `metadata.json`) são testados na fase 3, mas o schema só é compilado pelo arquivo 8, na fase 4. O `.gitignore` (arquivo 5) também fica para a fase 4, quando o `gschemas.compiled` já existe desde a fase 3.
  - **Correção:** mover os arquivos 5 e 8 para a fase 3, ou fazer o `headless.sh` compilar o schema.

- **[Major] l. 628-645 (arquivo 7): o roteiro do Shell isolado depende de escolhas que o plano não faz.**
  - **O que falta:**
    - as flags do `gnome-shell` (não verificado);
    - as variáveis de ambiente exatas (`XDG_RUNTIME_DIR`, `XDG_CONFIG_HOME`, `XDG_DATA_HOME`, `dbus-run-session`);
    - como a extensão é ligada e habilitada no dconf isolado;
    - qual cliente abre as "N janelas de teste";
    - como o roteiro obtém o retângulo que cada janela assumiu;
    - o formato da linha de depuração.
  - **Não verificado:** a afirmação sobre o marcador que desliga as extensões no login seguinte.

- **[Major] l. 616-626 (arquivo 6): o teste do cálculo não é reproduzível.**
  - **Problema:** os retângulos esperados vêm de "rodar o código original do Krohnkite uma vez", sem dizer como. O plano não diz o commit, o comando nem como o gap entra no Krohnkite. A origem de 1896×1024 também não é dita.
  - **Também falta:** como o `.mjs` sinaliza falha no `gjs` (exceção ou `System.exit(1)`).

- **[Major] l. 590-607 (arquivos 3 e 4): nomes de campos e chaves não ditos.**
  - **O que falta:**
    - o nome do campo do metadata (`settings-schema`);
    - os valores de `session-modes` (`["user", "unlock-dialog"]`);
    - o `path` do schema (`/org/gnome/shell/extensions/maximize-gaps/`);
    - o tipo `as` e o padrão `['<Super>t']`;
    - a chamada `Main.wm.addKeybinding` com os `Meta.KeyBindingFlags` e o `Shell.ActionMode`. O `extension.js` não importa `Shell` hoje (`extension.js:16-20`).
  - **Não verificado:** a afirmação "Super+T estava livre". O `apply.sh` não o usa, mas o padrão do GNOME 51 não foi conferido.

- **[Major] l. 216-224 (usado pela l. 564): a regra da chave depende de uma preferência que o repo não fixa.**
  - **Problema:** a chave ("todas", monitor) supõe áreas de trabalho só no monitor principal, mas o repo não fixa `org.gnome.mutter workspaces-only-on-primary`. O `apply.sh:29-30` fixa só `dynamic-workspaces` e `num-workspaces`.
  - **Também falta:** o nome da função do Mutter citada na l. 222 (não verificado).
  - **Correção:** fixar a preferência no `apply.sh` e no `verify.sh`, e nomear a função.

- **[Nit] l. 564: formato da chave do `Map`.**
  - **Problema:** um par como chave de `Map` em JS precisa virar string.
  - **Correção:** fixar o formato (por exemplo `` `${ws}:${monitor}` ``) e dizer o que acontece com a chave quando o índice do monitor muda ao conectar ou desconectar um monitor.

- **[Nit] l. 609-614 (arquivo 5): o padrão exato do `.gitignore` não está escrito.**
  - **Correção:** dar o padrão, por exemplo `desktop/gnome/extensions/**/gschemas.compiled`.

- **[Nit] l. 61-62 e CUJ 6 contra l. 658: "desligado, tudo se comporta como hoje" deixa de ser verdade.**
  - **Problema:** com o `auto-maximize` desligado de forma fixa no `apply.sh`, o tiling desligado não volta ao comportamento de hoje.
  - **Correção:** ajustar a frase da meta e do CUJ.

**Veredito:** o plano não está pronto. Há 1 Blocker: Super+F não é interceptado hoje, ao contrário do que o documento afirma. Há também vários Major de reuso e de decisão deixada ao implementador: a regra das metades duplicada, a tolerância `SLACK`, o `WeakMap`, a limpeza em `disable()`, o roteiro do Shell isolado, a ordem das fases e os nomes de schema e metadata.

---

# Escrita (egm-style)

### Revisão de estilo (Goldfish): `/home/jefferson/Áreas/dotfiles/docs/designs/tiling-btree-gnome.md`, linhas 489 a 711

Li o persona `/home/jefferson/.claude/plugins/cache/egm/egm/0.1.1/agents/style.md` e o documento inteiro. As linhas 1 a 488 serviram só para conferir a consistência dos termos. O caller não passou nenhum padrão de estilo além do persona.

1. **[Major] linha 573** — "janelas = listas[chave] sem as minimizadas e sem as em tela cheia". Isso contradiz a linha 203, segundo a qual janela minimizada ou em tela cheia nem entra na divisão. Um leitor não sabe se a janela continua na lista, guardando a posição, ou se sai dela. Redação proposta: "listas[chave] guarda também as minimizadas e as em tela cheia, para preservar a posição delas na ordem; o recálculo as filtra". Depois, alinhar a linha 203 com essa regra, ou fazer o contrário nas duas linhas.

2. **[Major] linha 579** — "pula se maximizada, se em arrasto, ou se já está em ret". O texto não diz qual retângulo é comparado com `ret`. Um terminal centralizado nunca fica exatamente em `ret` (CUJ 7). Então, a cada recálculo, ele recebe o pedido de novo e é animado outra vez. Redação proposta: "pula se pedidos[janela] == ret (o mesmo pedido já foi feito), mesmo que o retângulo atual difira por arredondamento do app".

3. **[Major] linha 586, com a linha 283** — "se há pedidos[janela]: centraliza ou prende ao canto". A linha 283 diz "logo depois de um pedido da extensão". O pseudocódigo vale para qualquer mudança de tamanho posterior, porque `pedidos[janela]` existe para sempre depois do primeiro pedido. "Logo depois" também não tem prazo. O texto ainda não trata o caso em que a janela fica menor num eixo e maior no outro. Redação proposta: "se a mudança de tamanho responde ao último pedido (primeira mudança depois de move_resize_frame), em cada eixo: menor que o lugar, centraliza; maior, alinha à borda esquerda ou superior do lugar".

4. **[Major] linhas 497 a 499** — "nenhuma fica com escala ou translação diferente do normal ao fim". "Normal" é vago. O `headless.sh` (linha 634) só imprime retângulos e não mede escala nem translação. O critério também deixa de fora o ponto que as linhas 272 a 276 dizem que "a prova no Shell isolado precisa mostrar": a janela não aparecer encolhida antes da resposta do app. Redação proposta: "ao fim, cada ator tem escala 1,0 e translação (0, 0), conforme o log de depuração; o retângulo assumido difere do pedido em no máximo N px; nenhum quadro mostra a janela menor que o retângulo antigo antes de o app responder (conferido em gravação de tela do Shell isolado)".

5. **[Major] linhas 634 e 635, com as linhas 503 e 551 a 553** — "Abre N janelas de teste, espera, e imprime". N, o cliente e o tempo de espera não estão definidos. A linha 503 fala em "clientes reais", e não está dito se são os mesmos clientes do roteiro. O formato da linha de log que o roteiro lê (linhas 551 a 553) também não está especificado. Redação proposta: "Abre N janelas (N passado como argumento, padrão 4) do cliente `<nome do binário>`, espera até `<condição ou segundos>`, lê as linhas `maximize-gaps: rects <chave> <x,y,w,h;...>` do log e sai com erro se algum retângulo assumido diferir do pedido em mais de N px".

6. **[Major] linha 539** — "escuta dos eventos de estrutura listados no plano técnico". O plano técnico tem duas listas diferentes. O diagrama (linhas 177 a 182) não inclui maximizar ou desmaximizar, troca pelo teclado nem Monocle. A seção "Quando a divisão é refeita" (linhas 232 a 236) inclui esses três. Redação proposta: "escuta dos eventos listados em «Quando a divisão é refeita»". Depois, corrigir o diagrama para a mesma lista.

7. **[Major] linhas 556 a 559** — "o tiling lê um único campo interno do Shell". O campo não tem nome, e a frase contradiz a meta da linha 64 ("usa só a API pública do Shell e do Mutter para o tiling"). Redação proposta: "o tiling lê `Main.layoutManager._startingUp` (ou o nome exato do campo)". Depois, ajustar a meta da linha 64 para "usa só API pública, exceto o campo X, lido uma vez ao carregar".

8. **[Major] linhas 527 e 528** — "a parte primária de cada nó recebe a quantidade de janelas que o Krohnkite calcula". O implementador precisa abrir o código do Krohnkite para saber a regra. Redação proposta: escrever a expressão, por exemplo "recebe `<expressão de btreelayout.ts, ex.: ceil(n/2)>` janelas; a secundária, o restante", citando a função de origem.

9. **[Major] linha 694** — "linhas novas para Meta+T". No resto do plano o atalho é Super+T (linhas 311, 317, 480 e 593). A mesma linha fala em "Meta+F", e o plano usa Super+F, mas usa "Meta" em Meta+Esquerda e Meta+Direita. Um leitor sem contexto pode achar que Meta e Super são teclas diferentes. Redação proposta: usar um só nome em todo o documento ("Super+T", "Super+F", "Super+Esquerda/Direita"), ou declarar uma vez "Meta e Super são a mesma tecla".

10. **[Major] linha 602** — "entra a lista de modos de sessão com a tela de bloqueio incluída". Cabia o nome da chave e o valor. Redação proposta: "entra `\"session-modes\": [\"user\", \"unlock-dialog\"]`".

11. **[Nit] linha 504, com a linha 698** — "Arquivos 5 e 8 a 13". O arquivo 14 não aparece em nenhum passo da ordem de execução. A linha 698 o marca como "(Create)", mas o arquivo já existe. Redação proposta: "Arquivos 5 e 8 a 14" e "(Modify)". Em "na forma final", dizer o que muda, por exemplo "Status passa a Implemented".

12. **[Nit] linhas 632 e 640** — "pastas próprias de sessão e de configuração" e "deixa um marcador na sessão real". Os nomes faltam. Redação proposta: "com `XDG_RUNTIME_DIR`, `XDG_CONFIG_HOME` e `XDG_DATA_HOME` apontando para uma pasta temporária, dentro de `dbus-run-session`" e "deixa o arquivo `<nome do marcador>` em `XDG_RUNTIME_DIR`".

13. **[Nit] linha 621** — "com tolerância de 1 px". A meta da linha 47 fala em "tolerância de poucos pixels". Redação proposta: trocar a meta para "dentro de 1 px", ou explicar por que o teste é mais estrito que a meta.

14. **[Nit] linhas 670 e 671** — "são as três condições sem as quais o tiling não funciona". O teste do cálculo passar não é condição para o tiling funcionar numa instalação; é uma verificação de regressão. A afirmação vai além do que o teste cobre (CALIBRATE). Redação proposta: "schema compilado e `auto-maximize` desligado são pré-requisitos do tiling; o teste do cálculo detecta regressão na regra do BTree".

15. **[Nit] linha 505** — "as sete jornadas de uso conferidas à mão". O documento chama essas jornadas de CUJs. Redação proposta: "os CUJs 1 a 7 conferidos à mão pelo autor".

**Veredito:** a faixa precisa de revisão antes de ser executada. Os achados 1 a 5 mudam o comportamento especificado ou impedem verificar o critério de seguir da prova de animação.
