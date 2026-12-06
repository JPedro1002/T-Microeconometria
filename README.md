# Trabalho Final — Microeconometria (Graduação) 2026.2

Instituto de Economia, UFRJ — Profs. Vitor Pereira e Romero Rocha

## Grupo

- João Lopes — *email*
- *Nome da dupla* — *email*

Aluno representante na entrega (Classroom): *nome*

## Bases de dados

| Questão | Base | Fonte | Arquivo em `input/` |
|---|---|---|---|
| Q1 | Progresa (1997–2000) | Portal de Prospera | *preencher* |
| Q2 | RAIS Vínculos 2019, município do Rio de Janeiro | basedosdados.org (`br_me_rais.microdados_vinculos`) | *preencher* |
| Q3 | PNAD Contínua 2019, visita anual | basedosdados.org / IBGE | *preencher* |
| Q4 | Produção da atenção básica, população municipal e adesão ao Mais Médicos, 2010–2018 | DATASUS, SIDRA/IBGE, Mattos e Mazetto e Ministério da Saúde | `q4_tabnet/`, `q4_censo_2010.json`, `q4_estimativas_ibge.json`, `q4_adesao_mattos_mazetto.dta`, `q4_pmm_serie_historica.csv.zip` |
| Q5 | Painel de monitoramento da PrEP: dispensações até 31/12/2025 | Ministério da Saúde (dicionário em `misc/`) | `Disp_PrEP_2025.csv` (o `Banco_PrEP_2025.csv` não é usado na estimação) |

Os dados originais ficam em `input/` e nunca são alterados. `input/` e `tmp/` estão no `.gitignore`.

## Estrutura

```
.
├── code/      scripts R, numerados pela ordem de execução
├── input/     dados originais (não versionados)
├── tmp/       bases intermediárias (não versionadas)
├── output/    tabelas e gráficos
├── misc/      enunciado, artigos, anotações
├── prompts.md     prompts usados na Q5 (obrigatório)
└── REFLEXAO.md    reflexão sobre o uso de IA na Q5
```

## Como reproduzir

1. Abrir `microeconometria.Rproj` no RStudio.
2. Colocar os dados originais em `input/` (ver tabela acima).
3. Rodar `code/_master.R`. Ele instala os pacotes e executa, em ordem:
   1. `1_q1_progresa.R`
   2. `2_q2_rais.R`
   3. `3_q3_matching_dml.R`
   4. `4_q4_mais_medicos.R`
   5. `5_q5_mini_artigo.R` (desenho em `RESEARCH_BRIEF.md`; na primeira execução lê o CSV de ~280 MB e grava `tmp/q5_base.rds`)
# T-Microeconometria

## Reproduzir a questão 4

Com os arquivos de Q4 em `input/`, o script grava o painel município-ano em
`tmp/q4_base.csv`, a figura em `output/q4_event_study.pdf`, a tabela do TWFE
em `output/q4_twfe.tex` e a comparação em `output/q4_comparacao.tex`. Para
rodar apenas esta questão, execute na raiz do projeto:

```sh
Rscript -e 'library(tidyverse); INPDIR <- "input"; TMPDIR <- "tmp"; OUTDIR <- "output"; source("code/4_q4_mais_medicos.R")'
```

O comando usa também os pacotes `haven`, `jsonlite`, `fixest`, `did` e `modelsummary`.

- **SIA/SUS.** A Base dos Dados publica cobertura a partir de 2012. Para cobrir
  2010–2018 com a mesma fonte, usamos as 27 tabulações estaduais do TabNet por
  local de atendimento. Linha «Município», coluna «Ano atendimento», conteúdo
  «Qtd. aprovada», complexidade «Atenção Básica» e saída «Texto pré-formatado».
  Foram selecionadas as competências de processamento de janeiro de 2010 a
  setembro de 2026 para incluir registros processados com atraso. O script
  retém os anos de atendimento 2010–2018 e trata traços como ausência de
  produção aprovada na célula. O indicador conta procedimentos registrados no
  SIA/SUS, cuja cobertura da atenção básica pode variar com as mudanças de
  sistema de registro. [DATASUS](https://datasus.saude.gov.br/acesso-a-informacao/producao-ambulatorial-sia-sus/) ·
  [Catálogo da Base dos Dados](https://basedosdados.org/dataset/22d1f0d6-9bbc-4653-a841-7734867d2319) ·
  [DATASUS sobre a mudança de registro](https://wiki.datasus.gov.br/cmd/index.php/Perguntas_Frequentes)
- **População.** A população residente do Censo entra em 2010 e as estimativas
  municipais entram em 2011–2018. A divisão da quantidade aprovada pela
  população do mesmo município e ano é multiplicada por mil. [Censo, tabela 202](https://sidra.ibge.gov.br/tabela/202) ·
  [Estimativas, tabela 6579](https://sidra.ibge.gov.br/tabela/6579)
- **Mais Médicos.** A coorte `g` é o primeiro ano com profissional ativo
  em um dos três perfis do PMMB na série do Ministério da Saúde, restrito
  a 2013, 2014 ou 2015. A variável de adesão formal disponível nos dados de
  Mattos e Mazetto não contém registros de 2015. O primeiro registro de
  profissional aproxima a data pedida no enunciado e pode ocorrer em ano
  diferente da adesão formal. A série começa em novembro de 2013.
  O grupo de controle reúne municípios presentes na série entre 2013 e 2018,
  sem data formal registrada por Mattos e Mazetto e sem profissionais PMMB
  no histórico disponível até novembro de 2026. [Dados de Mattos e Mazetto](https://doi.org/10.17632/njcyjf8mkg.1) ·
  [Série histórica do Ministério da Saúde](https://dadosabertos.saude.gov.br/dataset/programa-mais-medicos-pmm/resource/95d9466e-03f9-482d-bdf0-6eab3f736feb)

As duas estimações usam o mesmo painel balanceado e o ano anterior ao primeiro registro
como referência. Os intervalos do TWFE são pontuais e os de Callaway e
Sant'Anna formam uma banda simultânea.
