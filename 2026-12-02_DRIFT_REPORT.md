# Relatório de divergências entre design e código (2026-12-02)

Diretório analisado: `docs/designs/` (um documento). Código conferido:
`desktop/gnome/extensions/maximize-gaps@dotfiles/` (`extension.js`, `btree.js`,
`metadata.json`), `desktop/gnome/tests/` (`btree.test.mjs`, `devkit.sh`),
`desktop/gnome/apply.sh`, `verify.sh`, `install.sh`, `maximize-gaps.sh`, os dois
READMEs.

Sete divergências entre o texto do design e o código foram encontradas e
corrigidas no próprio design antes deste relatório, porque o código estava certo
e o texto não: o comportamento do app maior que o lugar; a quarta regra de pular
(moldura já igual ao retângulo); a elegibilidade da janela maximizada; o ponto
fixo da escala; o alcance do "repor escala e translação" ao desligar; o alcance
da proteção contra erro; e a forma de guardar o estado por janela. Uma oitava
veio da revisão do código e mudou os dois lados: nenhum recálculo com a tela
bloqueada.

## tiling-btree-gnome.md

*   **Ordem de execução, passo 1.** O design previa um protótipo descartável,
    com outro identificador, numa pasta temporária. O que foi feito: o código
    real do tiling foi escrito numa cópia de teste em
    `desktop/gnome/tests/staging/`, com o mesmo identificador, provado ali e
    depois promovido; a cópia foi apagada. O efeito pretendido (não tocar no
    arquivo que a sessão em uso carrega antes da prova) foi mantido.
*   **Ordem de execução, passo 3.** O critério de pronto é "os CUJs 1 a 8 se
    comportam como descrito no Shell isolado". A conferência visual do autor
    cobriu abrir, fechar, minimizar e restaurar, trocar de lugar e o
    interruptor. Não há registro de conferência dos CUJs 3 (diálogo), 4
    (maximizar uma janela repartida), 7 (app que não aceita o tamanho, visto só
    no Shell sem tela) e 8 (mover para outro monitor, que o Shell isolado não
    reproduz).
*   **Ordem de execução, passo 5.** Não executado: a sessão real ainda não
    carregou o código novo. Depende de logout e login.
*   **Open Questions.** "Super+T funciona sem janela em foco?" continua sem
    teste.
*   **Arquivo 2 (`extension.js`).** O código tem uma constante que o design não
    nomeia, `ANIMATE_SCALE`, que liga o plano B (só posição). O design descreve
    o plano B, mas não o interruptor dele no código.
*   **Arquivo 4 (`btree.test.mjs`).** O teste tem um caso a mais que o design
    não lista: largura ímpar com duas janelas. Foi acrescentado porque a área
    da tabela só tem medidas pares e não pegava um erro de arredondamento.
*   **Arquivo 5 (`devkit.sh`).** O roteiro faz duas coisas que o design não
    descreve: imprime o endereço do barramento D-Bus isolado, para os apps de
    teste abrirem dentro do Shell isolado e não na sessão real; e copia as
    opções da Rounded Window Corners Reborn do dconf real para a configuração
    isolada.
*   **Arquivo 8 (`verify.sh`).** As três conferências novas só passam depois de
    as preferências do `apply.sh` serem aplicadas na sessão real.
