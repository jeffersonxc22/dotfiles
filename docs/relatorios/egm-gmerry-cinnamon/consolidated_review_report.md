# Relatório consolidado: egm-review de gmerry-cinnamon.md

Alvo: `/home/jefferson/Áreas/gmerry/docs/designs/gmerry-cinnamon.md`. Data: 2026-12-06. Modo: `Step: uninterrupted`.
Estágios 5 a 9 rodados; 11 despachos de revisor; Failed Reviewers: nenhum.
A spec foi corrigida depois dos estágios 5, 7, 8 e 9; as tarefas abaixo estão todas aplicadas, salvo as marcadas como recusadas.

## Tarefas

### 🔴 Blocker

- [x] **D1** Recálculo já agendado recria as faixas depois do `disable()`. Marca de ativo, `delete` do método e destruição das faixas, nessa ordem.

### 🟡 Major

- [x] **B1** `_trackedActors` e `_queueUpdateRegions` ficam em `_chrome`; sem a troca o lado do painel fica sem gap.
- [x] **B2** Log por `global.logError`/`global.log`, não `console.error`.
- [x] **B3** Aviso passageiro exige `Gio.Icon`.
- [x] **B4** Dependências do GNOME Shell listadas como "sai" ou "troca"; formato `init(meta)` com objeto dono.
- [x] **I1 / Z2 / D2** `btreeRects` copiada no arquivo; `import()` dinâmico vira alternativa cortada.
- [x] **I2 / D3 / Z5 / C2** Espera por `RUNNING` dentro de `_schedule()`, com teto de 10 s.
- [x] **D4 / P5** Tiles nativos não interceptados: risco com saída decidida.
- [x] **D5** Guarda contra membros privados ausentes.
- [x] **D6** `affectsInputRegion: false`.
- [x] **Z1** Declaração do que foi conferido e como.
- [x] **Z3** Base em commit, hash no cabeçalho, gatilho para o núcleo comum.
- [x] **Z4 / C7 / S2** Estado visível: aviso passageiro, decidido pelo usuário.
- [x] **P1 / I3** Critérios medidos por `Eval`; o visual vai para o usuário.
- [x] **P2 / D9, P3, P4, P6** Critérios do `verify.sh`, do log e da revisão tornados exequíveis.
- [x] **K1 a K9, S1, S3, S4, T1 a T6** Clareza: "passo N do plano", termos definidos, mecanismo dos gaps explicado, comandos completos.
- [ ] **C1** Núcleo comum já agora. Recusado: fica o gatilho.
- [ ] **C3** Guarda de bloqueio desde o início. Adiado: é a saída do risco, acionada pelo passo 5.
- [ ] **C4** Desenvolver primeiro em X11. Recusado.

### 🟢 Nit

- [x] **Z7, Z8, Z9, D7, D8, D10, B5 a B8, P7, P8, I6, I7, S5 a S8, T8 a T10, K10 a K12** aplicados.
- [ ] **Z6** Clone compartilhado no dotfiles. Recusado.
- [ ] **C5** Restaurar só se o método ainda for o do GMerry. Substituído por D1.
- [ ] **C6** Manter o estado entre `disable()` e `enable()`. Recusado.
- [ ] **T7** Chamar a tecla de Super. Recusado: o dotfiles usa Meta.

## Matriz de rastreabilidade

| Estágio | Relatório | Prefixo | Achados | Aplicados | Recusados ou adiados |
|---|---|---|---|---|---|
| 5 | `zoom_out_report.md` | Z, C | 16 | 10 | 6 (Z6, C1, C3, C4, C5, C6) |
| 6 | `comprehension_report.md` | K | 12 | 12 | 0 |
| 7 | `critic_report.md` | D, S, T | 28 | 27 | 1 (T7) |
| 8 | `intermediate_zoom_out_report.md` | I | 7 | 7 | 0 |
| 9 | `implementation_readiness_report.md` | P, B, estilo | 22 | 22 | 0 |

## Pendências fora da spec

- O `extension.js` do GMerry tem alteração não commitada; o passo 1 do plano para até o usuário commitar.
- Não testados na sessão real: `null` devolvendo os atalhos nativos, efeito do bloqueio de tela na área útil, RoundedCorners com a animação por escala. São riscos com saída na spec.
- A versão final da spec não passou por nova rodada de revisão depois das correções do estágio 9.
