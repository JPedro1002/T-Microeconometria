# CLAUDE.md — Trabalho Final de Microeconometria (UFRJ 2026.2)

Instruções para assistentes de IA neste repositório. Leia antes de mexer.

## Estrutura e convenções
- Um script por questão: `code/N_qN_<tema>.R`, todos com o mesmo cabeçalho e as
  seções 1. Leitura, 2. Limpeza, 3. Estimação, 4. Tabelas e figuras.
- `code/_master.R` carrega os pacotes (`pacman::p_load`, com `tidyverse` por
  último), define `INPDIR`, `OUTDIR`, `TMPDIR` e `CODDIR` com `here::here()` e chama
  os scripts em ordem com `source()`.
- Os scripts não carregam pacotes nem definem caminhos: tudo vem do master.
  Novos pacotes entram no `p_load` do master, antes do `tidyverse`.
- Dados brutos ficam em `input/` e intermediários em `tmp/` (os dois fora do Git;
  **nunca versionar dados**). Resultados vão para `output/` com prefixo `qN_`.
- Caminhos sempre relativos, via `file.path(INPDIR, ...)` etc. Nada de caminho
  absoluto.
- O `lubridate` (tidyverse) mascara `year()`, `month()` e `quarter()` do
  data.table: use `data.table::year()` etc.
- `set.seed(20261203)` no início de cada script.

## Questão 5 (mini-artigo PrEP)
- **Desenho fixado em `RESEARCH_BRIEF.md`:** não mudar sem perguntar ao grupo.
- **Decisões e achados em `MEMORY.md`:** registrar ali toda decisão nova.
- **Registrar cada prompt** do grupo em `prompts.md`, literal, em ordem, com data
  e ferramenta. É exigência do enunciado.
- **Não escrever o texto do artigo.** A IA faz código, tabelas, figuras e revisão.
- Se aparecer um problema nos dados que mude o desenho, parar e perguntar.
- Especificações ficam na lista `SPECS` do script, sem duplicar código:
  `atual` (77 municípios) e `inc2022` (48). Cada uma tem sua checagem de amostra
  e para com `stop()` se não bater.
- Índice de trimestre: 2021T1 = 1 (2022T1 = 5, 2025T4 = 20).
- Para reprocessar do CSV, apague `tmp/q5_base.rds`.

## Git
- O repositório é `JPedro1002/T-Microeconometria`, branch `main`.
- Commit e push só quando o grupo pedir.
