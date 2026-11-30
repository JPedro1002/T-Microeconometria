# Research brief — Questão 5 (mini-artigo PrEP)

Desenho fixado pelo grupo em 29/11/2026. **Não mudar sem decisão do grupo.**
Decisões de implementação e achados: `MEMORY.md`. Código: `code/5_q5_mini_artigo.R`.

## Pergunta

Levar a PrEP para a atenção primária (APS), em municípios que já a ofereciam no
serviço especializado, aumenta o total de usuários novos? Ou só os desloca de
serviço? Estimando: **ATT** sobre os municípios que adotaram.

## Dados

- `input/Disp_PrEP_2025.csv`: uma linha por dispensação, de 2018 a 31/12/2025.
  Dicionário: `misc/Dicionário de Dados_painelPrEP (2).pdf`.
- Só há o município **dispensador** (`cod_ibge_udm`), não o de residência.
- `tp_servico_atendimento` vem por dispensação e só é preenchido a partir de 2021.
  A política de PrEP na APS começou em agosto de 2021.

| Papel | Coluna |
|---|---|
| Usuário | `Cod_unificado` |
| Data | `dt_disp` |
| Município dispensador | `cod_ibge_udm` |
| Tipo de serviço (APS = `"Atenção Primária"`) | `tp_servico_atendimento` |
| Unidade dispensadora | `codigo_udm`, `nome_udm` |

## Desenho

- **Painel:** município dispensador × trimestre, 2022T1–2025T4 (16 trimestres).
- **Usuário novo:** a primeira dispensação de cada `Cod_unificado` na base inteira,
  atribuída ao município e ao trimestre dessa dispensação.
- **Desfechos**, todos em log(1+n):
  - total de novos;
  - novos via APS (primeira dispensação em serviço de APS), que é o primeiro estágio;
  - novos fora da APS, que é o teste de substituição.
- **Tratamento:** entrada sustentada na APS, isto é, o primeiro mês (a partir de
  jan/2021) com ≥ 3 dispensações de APS no município e ≥ 1 no mês seguinte.
  A coorte é o trimestre desse mês.
- **Amostra:** municípios com alguma dispensação antes de 2023 e entrada na APS
  em 2023–2025. Saem os que entraram em 2021–2022 e os sem APS sustentada.
- **Checagem obrigatória:** 77 municípios (coortes 2023/2024/2025 = 23/23/31),
  33 excluídos por entrada em 2021–22 e 295 sem APS sustentada. O script para com
  `stop()` se não bater.

## Estimação (EP clusterizado por município em tudo)

1. TWFE com EF de município e de trimestre (referência). Prévia em R base: total
   +0,097 (0,060); via APS +0,505 (0,087); fora da APS +0,022 (0,059).
2. **Principal:** Callaway–Sant'Anna (`did::att_gt`), com `control_group =
   "notyettreated"` e `base_period = "universal"`. Agregações: ATT simples e
   event study. Rodar para os três desfechos.
3. Poisson com Sun–Abraham (`fixest::fepois` + `sunab`) em contagens. A coorte de
   2025 serve de controle e a amostra vai até 2024T4.

## Falsificação

- Wald conjunto dos leads do event study (CS e Sun–Abraham).
- Placebo de data: adoção 4 trimestres antes, reestimando o CS. O esperado é nulo.

## Robustez (CS, desfecho total)

- Sem a coorte de 2025.
- Tratamento estrito: a dispensação de APS sai de unidade nova ou com nome de
  UBS/USF/CMS (cerca de 13 municípios).
- Desfecho em nível.
- Regra de entrada com ≥ 5 dispensações de APS.

## Especificação alternativa "inclui coorte 2022"

Fica no mesmo script, como uma entrada da lista `SPECS`.
- **Painel:** 2021T1–2025T4.
- **Amostra:** municípios com dispensação antes de 01/01/2021 e entrada
  sustentada (mesma regra) em 2022–2025. Checagem: 48 municípios (13/11/8/16).
- **O que roda:** CS nos 3 desfechos, Wald dos leads (−4 a −2 e todos), placebo
  de −4 trimestres, event study e primeiro estágio.
- **Saída principal:** tabela lado a lado, atual (77) × inclui 2022 (48).
- As entradas de 2021 ficam fora nas duas especificações. O registro de APS só
  começa em ago/2021, então a data de adoção é censurada (ver `MEMORY.md`).

## Descritiva do primeiro estágio

Parcela dos usuários novos que entram pela APS nos 12 meses depois da entrada, por
município. Referência: mediana ≈ 6,5%, média ≈ 21%, 20 municípios acima de 20%.

## Divisão de trabalho

O texto do artigo é do grupo. A IA faz código, tabelas, figuras e revisão.
