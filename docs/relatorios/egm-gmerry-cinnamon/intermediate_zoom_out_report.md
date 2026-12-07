# Estágio 8: zoom-out intermediário

Alvo: `/home/jefferson/Áreas/gmerry/docs/designs/gmerry-cinnamon.md` (versão pós-estágio 7, 117 linhas).
Revisor: `egm:egm-zoom-out`, com `zoom-out-standard` e o `zoom_out_report.md` do estágio 5. Failed Reviewers: nenhum.
Veredito do revisor: não pronto para o estágio 9 até corrigir I1, I2 e I3.

| # | Sev. | Achado | Destino |
|---|---|---|---|
| I1 | Major | O `import()` do `btree.js` (28 linhas de código) arrasta symlink, URI, `enable()` assíncrono, contador de geração, `.catch`, um risco e um portão no plano | Aceito: `btreeRects` vai copiada dentro de `cinnamon/extension.js`; tudo isso sai |
| I2 | Major | Tiling liga no `enable()` e `_schedule()` reparte na hora: a espera por `RUNNING` não impede a primeira repartição com struts congelados (reabre C2) | Aceito: a guarda vai para `_schedule()`, no lugar da de bloqueio |
| I3 | Major | Passo 4 pede a um agente critérios interativos numa sessão Wayland real; o critério do bloqueio exige dois monitores | Aceito: passo 4 fica com diff e log; o interativo vai para o usuário |
| I4 | Major | Riscos com plano B desenhado, lista de sinais e termos incham o texto | Aceito: sintoma, passo que confere e meia linha de plano B |
| I5 | Nit | C5 consta como aceito, mas o texto faz `delete` sem condição | D1 substitui C5: a marca de ativo cobre o caso; o `delete` é incondicional porque nenhuma extensão instalada troca o método |
| I6 | Nit | A cópia herda a escuta de `Main.sessionMode` e o log `gmerry-diag` | Aceito |
| I7 | Nit | "Meta+T livre" grande demais para o que garante | Aceito: volta a uma linha |
