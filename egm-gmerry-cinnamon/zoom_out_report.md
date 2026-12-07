# Estágio 5: zoom-out e catalisador inventivo

Alvo: `/home/jefferson/Áreas/gmerry/docs/designs/gmerry-cinnamon.md` (rascunho de 110 linhas, 2026-12-06).
Revisores: `egm:egm-zoom-out`, `egm:egm-inventive-catalyst` (modo REVIEW). Failed Reviewers: nenhum.

## Zoom-out

| # | Sev. | Local | Achado | Destino |
|---|---|---|---|---|
| Z1 | Major | seção 2, "o resto é igual" | Dependências injetadas pelo GNOME Shell (`connectObject`, `actor.ease`, `first-frame`, `window-entered-monitor`, `getSettings`, `sessionMode.isLocked`) não aparecem na tabela nem têm fonte de conferência | Aceito: a spec passa a dizer o que foi conferido e como |
| Z2 | Major | seção 1 e passo 1 | `import()` dinâmico em módulo legado é a premissa mais incerta, sem plano B; o critério do passo 1 não a prova | Aceito: critério trocado e plano B (cópia legada do `btree.js`) |
| Z3 | Major | base da cópia | Base é a árvore de trabalho, não um commit; núcleo comum adiado sem gatilho | Aceito: base em commit, hash no cabeçalho, gatilho concreto |
| Z4 | Major | escopo, indicador | "Ninguém pediu" contradiz `gmerry.md`, onde o usuário pediu ícone visível | Aceito: vira pergunta aberta ao usuário |
| Z5 | Major | início da sessão | Sondagem de `runState` sem teto | Aceito pela via menor: a sondagem sai; fica só a espera de 500 ms no `enable()` |
| Z6 | Nit | contrato com o dotfiles | Clone duplicado nos dois `gmerry.sh` | Recusado: são cinco linhas e a extração mexeria no script do GNOME |
| Z7 | Nit | `install-cinnamon.sh` na raiz | Porte vaza da pasta `cinnamon/` | Aceito: `cinnamon/install.sh` |
| Z8 | Nit | recuperação | `enabled-extensions "[]"` derruba a RoundedCorners | Aceito: recuperação passa a ser apagar o link |
| Z9 | Nit | `ReloadXlet` na seção 3 | Detalhe de implementação | Resolvido pelo corte das preferências |

## Catalisador inventivo

| # | Sev. | Contradição | Proposta | Destino |
|---|---|---|---|---|
| C1 | Major | não mexer no GNOME x não duplicar | `core.js` compartilhado já agora | Recusado: terceiro lugar com lógica e contrato novo entre dois consumidores; fica o gatilho de Z3 |
| C2 | Major | "Meta+T liga à mão" x espera que bloqueia `_schedule()` | Porta de início separada, com teto | Resolvido por Z5: sem sondagem não há porta |
| C3 | Major | guarda de bloqueio removida x critério "nenhuma janela muda de monitor" | Predicado `locked()` vindo do protetor de tela | Adiado: vira plano B nomeado, acionado se a conferência do passo 3 falhar |
| C4 | Major | teste na sessão Wayland real | Testar antes em X11; `--remove` no instalador | Recusado: segunda sessão a manter; a recuperação de Z8 não precisa de código |
| C5 | Nit | restaurar `updateRegions` às cegas | Restaurar só se ainda for o do GMerry | Aceito |
| C6 | Nit | `kept` removido | Manter para a recarga do xlet | Recusado: caminho sem uso conhecido |
| C7 | Nit | applet x nada | OSD no Meta+T | Vai junto de Z4, como opção da pergunta |

No false compromise detected além dos listados em C1 a C4.

## Corte adicional (Ponytail ultra)

Preferências do Cinnamon (`settings-schema.json`, `ExtensionSettings`, reação a `gap`, re-registro do atalho) saem; os quatro valores viram constantes.
