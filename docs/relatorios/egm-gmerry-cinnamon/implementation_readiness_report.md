# Estágio 9: prontidão de implementação

Alvo: `/home/jefferson/Áreas/gmerry/docs/designs/gmerry-cinnamon.md`, seção Implementation Plan e seção 2 (versão pós-estágio 8).
Revisores: `egm:egm-implementation-readiness`, `egm:egm-codebase-details`, `egm:egm-style`, com `implementation-readiness-standard`. Failed Reviewers: nenhum.
Veredito do revisor de prontidão: não pronto, por critérios inexequíveis; sem mudança de desenho.

## Prontidão

| # | Sev. | Achado | Destino |
|---|---|---|---|
| P1 | Major | Critérios dos passos 2 e 3 são visuais; o agente não tem o que medir; dependência da sessão Cinnamon não dita | Aceito: medidas por `org.Cinnamon.Eval`; o visual fica no passo 5; pré-requisito de sessão no topo do plano |
| P2 | Major | "Meta+T livre" casa com `<Super>Tab` e não vê `custom-list` | Aceito: elemento exato e `custom-list` |
| P3 | Major | `desktop/cinnamon/verify.sh` não roda sozinho | Aceito: critério por `common/verify.sh` |
| P4 | Major | Log do passo 4 sem fonte nem marco | Aceito: o passo 1 descobre e anota a fonte; a checagem de log sai do passo 4 |
| P5 | Major | Saídas em aberto: `push-tile-up/down`, encaixe por arrasto, retorno ao nativo | Aceito: teclas sem ação, arrasto como limitação, falha do `null` devolve a decisão ao usuário |
| P6 | Major | Mudanças vindas do passo 5 nunca são revisadas | Aceito |
| P7 | Nit | Ícone do aviso indefinido | Aceito (ver B3) |
| P8 | Nit | README do GMerry fora da lista; ponto de chamada vago; hash ambíguo | Aceito |

## Código (conferido contra `/usr/share/cinnamon/js` e o `extension.js`)

| # | Sev. | Achado | Evidência | Destino |
|---|---|---|---|---|
| B1 | Major | `_trackedActors` e `_queueUpdateRegions` ficam em `_chrome`; copiado como está, o lado do painel fica sem gap, sem erro | `extension.js:95,97,216`; `layout.js:296,748,994` | Aceito: linha na tabela e guarda ampliada |
| B2 | Major | `console.error` não chega ao Melange | `extension.js:70`; `main.js:318-321,1124-1166` | Aceito: `global.logError`/`global.log` |
| B3 | Major | Sem `Gio.Icon` o aviso não aparece | `osdWindow.js:65,93-94` | Aceito: `Gio.ThemedIcon.new('view-grid-symbolic')` |
| B4 | Major | Dependências do GNOME Shell não listadas (indicador, settings, `sessionMode`, classe `Extension`, formato do módulo) | `extension.js:96,148-189,249-250,291-293,317`; `extensionSystem.js:67,75`; `signalTracker.js:247` | Aceito: listadas; formato `init`/objeto fixado |
| B5 | Nit | Ponto de chamada no dotfiles | `desktop/cinnamon/install.sh:31`; `apply.sh:97-100` | Aceito |
| B6 | Nit | `addHotKey` avisa conflito (devolve `false`) | `keybindings.js:368-373` | Aceito: retorno conferido |
| B7 | Nit | `addHotKeyArray` mantém callback antigo | `keybindings.js:346-349` | Aceito: `removeHotKey` primeiro no `disable()` |
| B8 | Nit | Cópia leva também `split`, sem `export` | `btree.js:32-59` | Aceito |

Conferem sem divergência: `osdWindowManager.show` (`osdWindow.js:185-210`), `addHotKey`/`removeHotKey` (`keybindings.js:340-394`), `delete` devolvendo o método do protótipo (`layout.js:1077`), `Main.runState` (`main.js:225-231`), `ReloadXlet` (`cinnamonDBus.js:67-70`), saída de `btreeRects`, nomes dos atalhos nativos, `Meta.later_add`, `unmaximize(BOTH)`, `affectsInputRegion`, `screensaverController.locked`.

## Estilo do plano

Seis achados (hash sem referente, "guarda" com três sentidos, critérios sem rótulo nos passos 4 e 5, arquivos ambíguos no passo 6, "três teclas"). Todos aceitos.
