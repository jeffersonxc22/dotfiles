# Estágio 6: compreensão (leitor sem contexto)

Alvo: `/home/jefferson/Áreas/gmerry/docs/designs/gmerry-cinnamon.md` (versão pós-estágio 5).
Revisor: `egm:egm-comprehension`, despacho direto, sem contexto e sem padrão. Failed Reviewers: nenhum.

## Paráfrases do revisor

**Proposta.** O dono usa GNOME e Cinnamon 6.8 (Wayland, CachyOS) na mesma máquina. No Cinnamon não há gaps nem tiling automático, e a extensão GMerry do GNOME não carrega lá. Ela é um módulo ES com a classe `Extension` e depende de APIs do GNOME Shell que o Cinnamon não tem, como painel, registro de atalhos e preferências em Adw. O documento propõe criar no mesmo repositório uma pasta `cinnamon/` com uma segunda extensão, em módulo legado, com o mesmo uuid. Ela seria uma cópia adaptada do `extension.js` do GNOME, carregaria o `btree.js` compartilhado por `import()` dinâmico e teria valores fixos no código, sem preferências e sem indicador. Também ajusta o repositório dotfiles, com script de instalação, verificação e READMEs.

**Sistema atual.** O GMerry do GNOME dá gaps em volta das janelas interceptando `LayoutManager._updateRegions`. Faz tiling BTree com animação, alterna entre tiling e Monocle e troca janelas de lugar com Meta+setas. Liga e desliga com Meta+T e mostra o estado num indicador do painel. As preferências ficam em GSettings com `prefs.js`. Ele trata o início da sessão com `startup-complete` e o bloqueio de tela com `isLocked`. O revisor não conseguiu explicar como os gaps são produzidos (achado 3).

## Achados

| # | Sev. | Local | Problema | Correção |
|---|---|---|---|---|
| K1 | Major | seção 2 x plano | Não fica claro em que passo a cópia nasce e o hash é gravado (o passo 1 já cria um `extension.js` mínimo) | Dizer o passo e usar o mesmo número nos dois lugares |
| K2 | Major | vários | "passo N" e "seção N" nomeiam coisas diferentes (plano, scripts do dotfiles) | "passo N do plano"; passos de scripts descritos pelo conteúdo |
| K3 | Major | tabela, linha Gaps; passo 2 | Mecanismo dos gaps não explicado; "faixas de borda" sem definição; papel de `_trackedActors`/`_queueUpdateRegions` obscuro | Uma ou duas frases sobre o mecanismo |
| K4 | Major | termos | `guard`, trava de pingue-pongue, primeiro quadro, grupo, repartir: sem definição | Definir em "Termos" ou apontar a seção da spec anterior |
| K5 | Major | plano, preâmbulo | `ReloadXlet` sem comando completo | Linha de comando inteira |
| K6 | Major | contrato com o dotfiles; passo 6 | Dotfiles não apresentado; relação entre `desktop/cinnamon/verify.sh` e `common/verify.sh` obscura | Uma frase sobre o repositório e o comando de verificação |
| K7 | Major | alternativas x tabela | "quatro valores" x três listados | Listar os quatro (o quarto é o atalho) |
| K8 | Major | passo 1 | `btreeRects(3, …)` com argumentos omitidos | Chamada completa e saída esperada |
| K9 | Major | tabela, linha Gaps, `disable()` | Como o envoltório se cala e o que ocorre num novo `enable()` | Descrever o mecanismo e o caso de reabilitar |
| K10 | Nit | riscos | `_schedule()`, `ANIMATE_SCALE`, RoundedCorners sem contexto | Uma oração para cada |
| K11 | Nit | cabeçalho | "Nível SDD: Revisão" sem definição | Expandir |
| K12 | Nit | passo 4 | Quem verifica e com que critério | Indicar |
