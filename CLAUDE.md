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
- `set.seed(20261203)` no início de cada script.

## Git
- O repositório é `JPedro1002/T-Microeconometria`, branch `main`.
- Commit e push só quando o grupo pedir.
