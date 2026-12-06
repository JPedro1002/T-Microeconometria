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
| Q4 | SIA-SUS 2010–2018 + adesão ao Mais Médicos | basedosdados.org / *fonte da adesão* | *preencher* |
| Q5 | *Mini-artigo* | *preencher* | *preencher* |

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
   5. `5_q5_mini_artigo.R`
# T-Microeconometria
