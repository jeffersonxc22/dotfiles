# Estágio 7: críticos de design, estrutura e estilo

Alvo: `/home/jefferson/Áreas/gmerry/docs/designs/gmerry-cinnamon.md`, do início até `## Implementation Plan` (versão pós-estágio 5).
Revisores: `egm:egm-design`, `egm:egm-structural`, `egm:egm-style`, com `feature-spec-standard`. Failed Reviewers: nenhum.

## Design (conferido contra `/usr/share/cinnamon/js`)

| # | Sev. | Achado | Evidência | Destino |
|---|---|---|---|---|
| D1 | Blocker | Um `updateRegions` já agendado roda depois do `disable()` e recria as faixas; as folgas voltam até reiniciar o Cinnamon | `layout.js:994-998`, `845-847`, `858-868` | Aceito: o envoltório sempre consulta uma marca de ativo; `disable()` desliga a marca, devolve o método com `delete` e só então destrói as faixas |
| D2 | Major | `enable()` assíncrono: falha do `import()` vira rejeição muda; marca booleana não cobre enable, disable, enable; URL sem escape | `extensionSystem.js:74-87`, `extension.js:329-338` | Aceito: `enable()` síncrono, `.catch` com log, contador de geração, URI por `Gio.File` |
| D3 | Major | "Não há equivalente ao início da sessão" é falso: existe `Main.runState`, e os struts ficam congelados na animação de entrada | `main.js:225-246`, `layout.js:409-422` | Aceito: a espera se rearma enquanto não for `RUNNING`, com teto de 20 tentativas |
| D4 | Major | Tiles nativos do Muffin não interceptados (`push-tile-up/down`, quartos, encaixe ao arrastar) podem brigar com o GMerry | `windowManager.js:35,352,749` | Aceito como risco, conferido no passo 3 do plano |
| D5 | Major | `cinnamon-version` é mínimo, não igualdade; versão futura carrega e troca método privado | `extension.js:707-720` | Aceito: guarda de uma linha no `enable()` |
| D6 | Major | No X11 as faixas entram na região de entrada e comem cliques | `layout.js:728-734,1110-1135` | Aceito: `affectsInputRegion: false` |
| D7 | Nit | Regras do strut não são idênticas (recorte, teclado virtual, NaN, monitor nunca nulo) | `layout.js:980-985,1098-1164` | Aceito como registro da diferença |
| D8 | Nit | Bloqueio tem API: `Main.screensaverController.locked` e `locked-changed` | `screensaver/controller.js:63-100` | Aceito: citada no plano B |
| D9 | Nit | "Meta+T livre" não vê atalhos personalizados nem `<Mod4>`/maiúsculas | `keybindings.js:16-17,396-411` | Aceito |
| D10 | Nit | `ReloadXlet` não recarrega o módulo ES `btree.js` | `extension.js:311-339` | Aceito como nota |

## Estrutura

| # | Sev. | Achado | Destino |
|---|---|---|---|
| S1 | Major | "passo 2" com três sentidos; cópia começa no passo 2 ou 3? | Aceito (igual a K1, K2) |
| S2 | Major | Pergunta do indicador respondida em vários lugares | Resolvido: o usuário decidiu pelo aviso passageiro |
| S3 | Major | Tabela mistura linha que não muda e célula com condição | Aceito |
| S4 | Major | Passo de execução dentro da Decisão (commit) | Aceito: vai para o plano |
| S5 | Nit | Parágrafo-lista de APIs conferidas | Aceito |
| S6 | Nit | Preferências citadas duas vezes sem ligação | Aceito |
| S7 | Nit | Links para `gmerry.md` sem seção | Aceito: seção nomeada no texto |
| S8 | Nit | Árvore de arquivos desalinhada | Aceito |

## Estilo

| # | Sev. | Achado | Destino |
|---|---|---|---|
| T1 | Major | "passo"/"seção" ambíguos | Aceito |
| T2 | Major | "bloqueio" x "protetor de tela" | Aceito: "bloqueio de tela" |
| T3 | Major | "o passo 2 para": quem para? | Aceito |
| T4 | Major | Célula Gaps longa e ambígua | Aceito |
| T5 | Major | Frase das APIs conferidas | Aceito |
| T6 | Major | Sujeito oculto no risco do início | Aceito |
| T7 | Nit | "Meta" tecla x namespace | Recusado: o dotfiles inteiro chama a tecla de Meta |
| T8 | Nit | "dono" x "usuário" | Aceito |
| T9 | Nit | "deve" ambíguo | Aceito |
| T10 | Nit | Jargão (`kept`, `guard`, "os três nomes", SDD) | Aceito |
