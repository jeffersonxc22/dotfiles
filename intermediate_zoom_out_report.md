# Estágio 8: Zoom out intermediário: `docs/designs/tiling-btree-gnome.md`

Li tudo o que foi pedido: o alvo inteiro, o padrão zoom-out, os três relatórios anteriores e os seis arquivos de contexto. A revisão está completa.

**Conclusão geral.** Os estágios 5 a 7 somam mais de 60 pedidos de mudança. Quase todos vêm de cinco escolhas que o problema declarado não exige:
- o interruptor Super+T;
- o Monocle;
- a centralização da janela que recusa o tamanho;
- listas guardadas por divisão, com um conjunto de divisões sujas;
- o roteiro automatizado no Shell sem tela.

O problema declarado (linhas 23-31) é este: a partir da terceira janela, elas se sobrepõem, e a janela nova não ganha lugar. Cortar essas cinco escolhas elimina mais achados do que especificá-las resolveria.

Dois achados do estágio 7 são falsos positivos, porque o revisor leu só as linhas 1-488:
- **Bloqueio de tela.** O arquivo 4 (linhas 600-607) já declara o modo da tela de bloqueio. As linhas 556-558 já tratam o caso de o Shell ter terminado de iniciar antes de a extensão carregar.
- **"Faltam a lista de arquivos e a validação".** As duas estão nas linhas 489-711.

## Indispensável antes de implementar

1. **Plano B da animação e critério de abandono, decididos agora.**
   - Origem: estágio 5 (Z3, Z5); estágio 7, design ("peça de maior risco sem plano B") e estrutura (Blocker de riscos); estágio 6 (#2 e #15).
   - Se a prova falhar, fica só o deslize de posição, que já roda nas linhas 162-171 do `extension.js`. A prova não bloqueia o resto do trabalho.
   - A prova roda num Shell **visível** e isolado, não sem tela. Isso é necessário porque o defeito a provar (a janela aparece encolhida por um instante, linhas 272-276) é visual.
   - O critério deve ser escrito. Ele precisa cobrir: um app Wayland, um app X11, um app que desenha a própria barra de título, o caso de abrir e o de desminimizar, tudo com a Rounded Window Corners ligada.
   - Critério de abandono: uma queda da sessão atribuída ao tiling leva a desabilitar a extensão até haver diagnóstico.

2. **Uma regra única de animação.**
   - Origem: estágio 6 (#1 e #3); estágio 7, design (translação no Wayland, pedidos que se sobrepõem, janela nova); estágio 5 (I4).
   - Nada é aplicado ao ator quando o retângulo é pedido. Translação e escala são aplicadas juntas quando a moldura muda de fato. O ponto de partida é o retângulo visível na tela naquele instante.
   - A extensão não anima as janelas que o próprio Shell está animando: a que acabou de abrir, a que acabou de desminimizar, a que acabou de desmaximizar e a que acabou de sair da tela cheia. Essas recebem o retângulo direto.
   - Essa regra dispensa número de pedido, prazo e tratamento separado para Wayland e X11.

3. **Ao desligar, repor translação 0 e escala 1 em toda janela e desconectar os sinais de cada janela.** O mesmo vale em `unmanaging`.
   - Origem: estágio 7, design ("desligar no meio de uma animação").

4. **Trocar as listas por divisão e o conjunto de divisões sujas por uma ordem global e um recálculo completo.**
   - Origem: estágio 7, design (ciclo de vida das listas); estágio 6 (#7 e #10); estágio 5 (I8).
   - A ordem vem de `get_stable_sequence()`. Um mapa por janela guarda só as trocas feitas pelo teclado.
   - Cada recálculo agrupa as janelas pela chave atual de cada uma e reavalia quem entra. Detalhe na seção de cortes.

5. **A janela nova entra no primeiro quadro.**
   - Origem: estágio 6 (#6); estágio 7, design ("primeiro quadro").
   - O evento que dispara é o `first-frame` do ator, não a criação da janela.
   - As janelas que já existem quando a extensão liga contam como desenhadas.

6. **Corrigir duas afirmações que o código desmente.**
   - Origem: estágio 7 (design e estrutura, Super+F); estágio 5 (I5).
   - Hoje o Super+F não é interceptado. Isso está no `apply.sh`, linha 46, e no `BINDINGS` do `extension.js`, linha 26.
   - As metades de hoje chamam `win.unmaximize()` (`extension.js`, linha 179), o que contradiz a meta da linha 63.
   - Com os cortes propostos abaixo, as duas afirmações passam a ser verdade porque o código em questão deixa de existir. Sem os cortes, é preciso especificar a troca do tratador do Super+F.

7. **Desligar `edge-tiling` no `apply.sh`.**
   - Origem: estágio 5 (Z4); estágio 7, design; estágio 6 (#12).
   - É uma linha. Remove um estado de meia maximização que a extensão não pode desfazer sem desmaximizar.

8. **Corrigir a recuperação e calibrar a meta "não derrubar a sessão".**
   - Origem: estágio 7, design (comando de recuperação e cobertura do `try`); estágio 7, estilo (#7).
   - Com o Shell fora do ar, `gnome-extensions disable` não funciona. O documento deve indicar `gsettings set org.gnome.shell disable-user-extensions true`, rodado num terminal de texto.
   - A linha 65 precisa dizer que só exceções de JavaScript são capturadas.
   - Depois de um erro, a extensão não tenta de novo até o próximo evento.

9. **A regra do BTree em uma frase.**
   - Origem: estágio 6 (#4 e #5); estágio 5 (Z6).
   - A tabela das linhas 50-56 é compatível com esta regra: em cada nó, a parte primária (esquerda ou de cima) recebe `floor(n/2)` janelas e a outra recebe `ceil(n/2)`; a direção alterna a cada nível. Isso precisa ser conferido contra o `btreelayout.ts`.
   - Também falta dizer o que acontece acima de 8 janelas.
   - Os valores esperados do teste passam a sair da regra, com tolerância única de 1 px.

10. **Atalho sem janela do tiling em foco não faz nada.** Isso cobre foco num diálogo, numa janela solta e a ausência de foco.
    - Origem: estágio 6 (#13).

11. **Termos.**
    - Origem: estágio 7, estilo (#1 e #11); estágio 6 (#14).
    - "Área útil" é a tela menos a barra, a dock e o gap. "Área de trabalho" fica só para o espaço virtual.
    - "Extensão de cantos" é a Rounded Window Corners Reborn (`maximize-gaps.sh`, linha 35).

12. **Levar uma frase sobre a tela de bloqueio para o plano técnico.** A decisão já está no arquivo 4. Isso basta para resolver o Blocker do estágio 7, design, sem acrescentar nada ao design.

## Cortar em vez de especificar

- **Interruptor Super+T** (Goal "Ligar e desligar", CUJ 6, arquivos 3, 5 e 8, parte do 10).
  - O corte leva junto: o schema e sua compilação, a linha no `.gitignore`, o `settings-schema` no metadata, a conferência no `verify.sh`, o comportamento duplo de cada atalho e as metades com o tiling desligado.
  - Com as metades saem também o `_prepareAnimationInfo` interno, o temporizador de descongelar e o `unmaximize()`. Isso resolve o Z2, a contradição da meta da linha 63 e o I6.
  - A volta atrás fica sendo desabilitar a extensão.
  - Se o autor mantiver o interruptor, ainda dá para evitar o schema: interceptar, com `keybindings_set_custom_handler` (o padrão que a extensão já usa), um atalho do Mutter que o repositório não usa, ligado a `<Super>t` no `apply.sh`. Exemplo: `toggle-above`. É preciso confirmar que ele está livre.

- **Monocle** (CUJ 4, seção Monocle).
  - Fica para uma segunda versão. O problema declarado não pede Monocle, e acrescentá-lo depois não exige mudar a arquitetura.
  - O Super+F continua sendo o maximizar nativo. A regra das linhas 206-209 (a janela maximizada fica na lista e não é mexida) já cobre esse caso.
  - O corte elimina: interceptar o Super+F, guardar o modo de cada divisão, identificar o monitor de forma estável e os casos de borda do Monocle levantados no estágio 7, design.

- **Centralizar a janela que recusa o tamanho** (CUJ 7, linhas 281-290).
  - A janela fica presa ao canto, como o Wayland já faz, sem código nenhum.
  - Isso elimina: o mapa de pedidos, o "logo depois", o ramo "maior que o lugar" e os achados I8, I9, #8, #9 e o #5 do estilo.
  - A sobra em terminais é menor que uma célula de caractere.

- **Listas por divisão e conjunto de divisões sujas** (linhas 211-243 e pseudocódigo das linhas 561-588).
  - Rastrear o que mudou é otimização sem gargalo provado: há poucas janelas por máquina.
  - Basta um recálculo completo, agendado uma vez por quadro, que pula as janelas que já estão no retângulo.
  - Isso resolve a migração das janelas quando um monitor sai, a chave de origem que o evento não informa, a posição de volta de uma janela minimizada e a reavaliação de quem entra.

- **`headless.sh` com conferências automáticas e a variável `MAXIMIZE_GAPS_DEBUG`** (arquivo 7 e parte do arquivo 2).
  - Fica um roteiro que só sobe o Shell visível e isolado (pastas e barramento próprios, que continuam obrigatórios).
  - A conferência passa a ser à mão, pelo critério escrito no item 1.

- **Gerar os valores esperados rodando o código do Krohnkite** (arquivo 6). A regra do item 9 basta.

- **Rodar o teste do cálculo no `verify.sh`** (arquivo 10). O `verify.sh` confere o estado da instalação, não roda testes de unidade.

- **No documento:**
  - a seção "Cortes da escada do Ponytail" (linhas 458-468), que repete o plano e usa um termo nunca definido;
  - o arquivo 14 (linhas 698-702);
  - o pseudocódigo do arquivo 2, que repete a prosa (Z9).

## Recusar ou adiar

- **Recusar: marcador de queda e desligar o tiling após N erros** (estágio 5, I1; estágio 7, design). Numa máquina pessoal, o comando de recuperação do item 8 basta. O marcador dá alarme falso após falta de energia. Isso deixa a Alternativa J com um motivo técnico.
- **Recusar: chave `tiling-at-login`** (estágio 5, I2). É uma segunda fonte de estado para uma necessidade hipotética.
- **Recusar: costura com várias implementações de animação** (estágio 5, I3). Uma decisão de plano B resolve o mesmo risco sem acrescentar interface.
- **Recusar: a extensão ligar e desligar o `auto-maximize` sozinha** (estágio 5, I6). Basta corrigir a frase "como hoje". Se o interruptor for cortado, o pedido deixa de existir.
- **Recusar: troca de lugar pela vizinha geométrica** (estágio 5, I7).
- **Recusar: número de pedido e prazo por janela** (estágio 7, design). A regra do item 2 já os dispensa.
- **Recusar: renumeração das áreas de trabalho quando uma é removida** (estágio 6, #10). O `apply.sh`, linha 29, fixa 10 áreas, sem áreas dinâmicas.
- **Recusar como falsos positivos** (estágio 7, estrutura): "falta a lista de arquivos", "falta como a entrega é verificada", e a seção de riscos com um tópico de segurança. Para cumprir o padrão, basta juntar Open Questions e NFR numa seção de riscos curta, com o conteúdo dos itens 1 e 8.
- **Adiar: escutar `notify::` das propriedades que decidem se a janela entra** (estágio 7, design). O recálculo completo já reavalia no evento seguinte.
- **Adiar: esperar o fim do efeito do Shell ao desmaximizar.** No lugar, entra o "não animar" do item 2, e o caso de desmaximizar vai para o roteiro da prova.
- **Adiar: `workspaces-only-on-primary` no `apply.sh`** (estágio 5, Z7). Com a chave tirada de cada janela por `is_on_all_workspaces()`, a chave do GNOME não precisa ser fixada.
- **Adiar** (polimento do documento, sem efeito na implementação):
  - reescrever os motivos de rejeição de todas as alternativas (estágio 5, Z11; estágio 7, design e estrutura);
  - a ordem das seções, o idioma dos títulos e os links;
  - Super ou Meta;
  - a curva da animação (usar a EASE_OUT_QUAD que já está no código);
  - o recálculo quando a dock esconde.

## Achados novos

- **[Major] Linhas 1-488 contra 489-711: o estágio 7 revisou metade do documento.** Os dois Blockers e três Majors do estágio 7 já estão respondidos no plano de implementação. Se o Elephant aplicar esses pedidos como estão, o documento fica com seções duplicadas. Cada achado do estágio 7 precisa ser conferido contra as linhas 489-711 antes de ser aplicado.
- **[Major] Linhas 211-243: o rastreamento por divisão é otimização prematura.** É a causa comum de pelo menos oito achados dos estágios 6 e 7. Os relatórios pedem para especificar cada sintoma (migração, chave antiga, identidade do monitor, posição de volta). A correção estrutural é o modelo do item 4.
- **[Major] Arquivo 7 contra linhas 272-276 e 495-500: a ferramenta escolhida para a prova não consegue observar o que precisa ser provado.** Um Shell sem tela não mostra a janela encolhida por um instante, nem a convivência com a Rounded Window Corners. Mesmo assim, o roteiro carrega toda a automação (variável de depuração, leitura de log, clientes de teste).
- **[Major] Linhas 278-279 e tabela de atalhos (linhas 306-314): manter o interruptor mantém a única API interna de animação e a única chamada a `unmaximize()`.** As duas ficam no mesmo processo que o tiling e contradizem a meta da linha 64. O documento não pesa esse custo do interruptor.
- **[Nit] Arquivo 10: o `verify.sh` passaria a depender do `gjs`** para rodar um teste de unidade, num script que hoje só confere o estado da instalação.
- **[Nit] Linhas 46-56: a tabela já é coerente com uma regra simples** (primária = `floor(n/2)`). Escrever a regra torna desnecessário completar a tabela até 8 e rodar o Krohnkite fora do KWin.

**Veredito:** revisar antes de implementar. Com os cinco cortes acima, o design fica do tamanho que o problema justifica, e sobram 12 pedidos, quase todos de uma frase. Sem os cortes, o design cresce mais um terço só para especificar comportamentos que o problema não pede.

Arquivos consultados:
- /home/jefferson/Áreas/dotfiles/docs/designs/tiling-btree-gnome.md
- /home/jefferson/Áreas/dotfiles/zoom_out_report.md
- /home/jefferson/Áreas/dotfiles/comprehension_report.md
- /home/jefferson/Áreas/dotfiles/critic_report.md
- /home/jefferson/Áreas/dotfiles/desktop/gnome/extensions/maximize-gaps@dotfiles/extension.js
- /home/jefferson/Áreas/dotfiles/desktop/gnome/extensions/maximize-gaps@dotfiles/metadata.json
- /home/jefferson/Áreas/dotfiles/desktop/gnome/maximize-gaps.sh
- /home/jefferson/Áreas/dotfiles/desktop/gnome/apply.sh
- /home/jefferson/Áreas/dotfiles/desktop/gnome/verify.sh
- /home/jefferson/Áreas/dotfiles/desktop/gnome/README.md

---

## Nota do coordenador da revisão

O item 9 ("a regra do BTree em uma frase") propõe que a parte primária de cada nó
receba `floor(n/2)` janelas e pede que isso seja conferido contra o
`btreelayout.ts`. Conferido: a regra não vale para 6 janelas. O código do
Krohnkite calcula 2 janelas à esquerda e 4 à direita para n = 6, e `floor(6/2)`
daria 3 e 3. Para 3, 4, 5 e 7 as duas regras coincidem. O porte precisa seguir o
cálculo original, e o documento precisa descrevê-lo, não a simplificação.
