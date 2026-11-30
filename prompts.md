# Prompts usados na Questão 5

Registro, em ordem, dos prompts usados no mini-artigo. Copiar cada prompt
literalmente, com data e ferramenta.

## 1. 29/11/2026 — Claude Code (Claude Opus 5.5, extensão do VS Code)

**Prompt:**

> Contexto: estou fazendo a Questão 5 (mini-artigo com IA) do trabalho de Microeconometria (UFRJ 2026.2). Este repositório é o template do trabalho, com scripts de todas as questões. Os dados da Q5 já estão em input/: Banco_PrEP_2025.csv (usuários) e Disp_PrEP_2025.csv (dispensações, ~280 MB). O dicionário está em misc/Dicionário de Dados_painelPrEP.pdf. Os dados vão até 31/12/2025 e só trazem o município dispensador, não o de residência.
>
> PASSO 0. Antes de escrever código:
> - Explore o repositório e me diga como as outras questões estão organizadas (pastas, numeração, como o _master.R chama cada uma, onde vão os outputs). Siga essa mesma convenção para a Q5.
> - Leia o dicionário e inspecione as colunas dos CSVs (só as primeiras linhas, com data.table::fread e nrows). Identifique: o ID do usuário (Cod_unificado), a data da dispensação, o município dispensador, o tipo de serviço (para identificar APS) e o nome da unidade dispensadora.
> - Me mostre o mapeamento das colunas e o plano de arquivos, e espere meu ok.
>
> DESENHO (não mude sem me perguntar)
> - Pergunta: levar a PrEP para a atenção primária (APS), em municípios que já a ofereciam no serviço especializado, aumenta o total de usuários novos? Ou só os desloca de serviço? Estimando: ATT.
> - Painel: município dispensador × trimestre, 2022T1–2025T4.
> - Usuário novo: a primeira dispensação de cada Cod_unificado na base inteira, atribuída ao município e ao trimestre dessa dispensação.
> - Três desfechos, todos em log(1+n):
>   - total de novos;
>   - novos via APS (primeira dispensação em serviço de APS);
>   - novos fora da APS.
> - Tratamento: entrada sustentada na APS, isto é, o primeiro mês, a partir de jan/2021, com pelo menos 3 dispensações de APS no município e pelo menos 1 no mês seguinte. A coorte é o trimestre desse mês.
> - Amostra: municípios com alguma dispensação de PrEP antes de 2023 e entrada na APS entre 2023 e 2025. Saem os que entraram em 2021–2022 e os que nunca tiveram APS sustentada.
> - Checagem obrigatória: a amostra deve dar 77 municípios (coortes 2023/2024/2025 = 23/23/31). Também devem sair 33 com entrada em 2021–2022 e 295 sem APS sustentada. Se os números não baterem, pare e me mostre a diferença antes de continuar.
>
> ESTIMAÇÃO (fixest e did; EP clusterizado por município em tudo)
> 1. TWFE com efeitos fixos de município e de trimestre, como referência. Os resultados devem ficar perto destes (prévia anterior em R base): total +0,097 (EP 0,060); via APS +0,505 (0,087); fora da APS +0,022 (0,059).
> 2. Principal: Callaway–Sant'Anna (did::att_gt) com control_group = "notyettreated" e base_period = "universal". Agregações: ATT simples e event study (dinâmico). Rode para os três desfechos: total (principal), via APS (primeiro estágio) e fora da APS (teste de substituição).
> 3. Poisson com Sun–Abraham (fixest::fepois + sunab) em contagens, com a coorte de 2025 como controle e a amostra cortada em 2024T4.
>
> FALSIFICAÇÃO
> - Teste de Wald conjunto dos leads do event study (CS e Sun–Abraham).
> - Placebo de data: deslocar a adoção 4 trimestres para trás e reestimar o CS. O esperado é nulo.
>
> ROBUSTEZ (CS, desfecho total)
> - Sem a coorte de 2025.
> - Tratamento estrito: só os municípios em que a dispensação de APS sai de uma unidade nova ou com nome de UBS/USF/CMS. Devem ser uns 13.
> - Desfecho em nível, em vez de log.
> - Regra de entrada com pelo menos 5 dispensações de APS.
>
> DESCRITIVA DO PRIMEIRO ESTÁGIO: parcela dos usuários novos que entram pela APS nos 12 meses depois da entrada, por município. Referência: mediana ≈ 6,5%, média ≈ 21%, 20 municípios acima de 20%.
>
> OUTPUTS (na pasta de output da convenção do template)
> - Tabela principal: ATT do CS para os 3 desfechos, com EP clusterizado, N de municípios e o p-valor do Wald dos leads. Em .tex e .csv.
> - Tabela de robustez e falsificação.
> - Figura principal: event study do CS para o total e para via APS, com IC de 95%. Em .pdf e .png.
> - Figura ou tabela da descritiva do primeiro estágio.
>
> REGRAS
> - Tudo tem que rodar a partir do _master.R, do zero, sem passos manuais. Use caminhos relativos. Nada de caminho do meu computador.
> - Instale os pacotes que faltarem (data.table, fixest, did, ggplot2…) e registre as versões.
> - Leia os CSVs com data.table::fread e só as colunas necessárias. Salve o painel intermediário em .rds para não reprocessar.
> - Adicione input/*.csv e input/*.zip ao .gitignore.
> - Crie ou atualize CLAUDE.md, RESEARCH_BRIEF.md e MEMORY.md da Q5 com o desenho acima e as decisões tomadas.
> - Registre cada prompt meu desta sessão em prompts.md, em ordem.
> - NÃO escreva o texto do artigo. O texto é do grupo. Você faz código, tabelas, figuras e revisão.
> - Sempre que encontrar um problema nos dados que mude o desenho, pare e me pergunte.
>
> No fim, me dê um resumo com: os números da amostra, o ATT do CS para os 3 desfechos com EP, o p-valor do Wald dos leads, o resultado do placebo e a lista de arquivos gerados.

**O que fizemos com a resposta:**

*(a preencher pelo grupo)*

## 2. 29/11/2026 — Claude Code (Claude Opus 5.5, extensão do VS Code)

Resposta ao Passo 0 (a IA não encontrou o dicionário em `misc/` e notou que o
campo de tipo de serviço só existe a partir de 2021).

**Prompt:**

> Coloquei o dicionario em misc/. A politica de prep na APS foi implementada em agosto de 21, por isso n tem dados antes. O banco de dados não tem dados depois de 2025 mesmo

**O que fizemos com a resposta:**

*(a preencher pelo grupo)*

## 3. 29/11/2026 — Claude Code (Claude Opus 5.5, extensão do VS Code)

**Prompt:**

> Adicione à Q5 uma especificação alternativa "inclui coorte 2022", parametrizada no código (sem duplicar scripts):
> - Painel município × trimestre de 2021T1 a 2025T4.
> - Amostra: municípios com alguma dispensação de PrEP antes de 2021-01-01 e entrada sustentada na APS (mesma regra) entre 2022 e 2025. Devem ser 48 (coortes 2022/23/24/25 = 13/11/8/16). Se não bater, pare e me mostre.
> - Rode tudo que roda na especificação atual: CS para os 3 desfechos, Wald dos leads -4 a -2, placebo de -4 trimestres, primeiro estágio e event study.
> - Gere uma tabela lado a lado: especificação atual (77) × inclui 2022 (48), com ATT, EP, N e p do Wald para os 3 desfechos.
> - Documente no MEMORY.md: registros de APS só aparecem a partir de ago/2021 no país (3 em jul/2021, 44 em ago, 254 em set), por isso as entradas de 2021 são excluídas (data de adoção censurada).
> Registre o prompt no prompts.md.

**O que fizemos com a resposta:**

*(a preencher pelo grupo)*

## 4. 29/11/2026 — Claude Code (Claude Opus 5.5, extensão do VS Code)

**Prompt:**

> Para a especificação "inclui coorte 2022":
> 1. Reestime o placebo e o CS do total excluindo 2021T1–2021T2 (segunda onda da COVID). Verifique se o vale em e = -6/-5 e o placebo positivo desaparecem.
> 2. Gere o event study do total separado por coorte (2022, 2023, 2024, 2025) para ver quais coortes produzem o vale em e = -6/-5.
> 3. Reestime os 3 desfechos com anticipation = 1.
> 4. Calcule o efeito mínimo detectável do total e o teto implícito do primeiro estágio (soma de novos_aps / soma de novos nos 12 meses após a entrada).
> 5. Se der tempo: HonestDiD (relative magnitudes) no event study do total.
> Adicione tudo à tabela de robustez da especificação principal e registre o prompt no prompts.md.

**O que fizemos com a resposta:**

*(a preencher pelo grupo)*

## 5. 29/11/2026 — Claude Code (Claude Opus 5.5, extensão do VS Code)

**Prompt:**

> Gere em misc um arquivo com as estratégias de identificação e com o desenho do esudo para eu rodar obrutal reviwer

**O que fizemos com a resposta:**

*(a preencher pelo grupo)*

## 6. 29/11/2026 — Claude Code (Claude Opus 5.5, extensão do VS Code)

**Prompt:**

> /brutal-reviewer q5_desenho_e_identificacao.md

(O comando `/brutal-reviewer` não estava instalado; a revisão foi feita pelo próprio Claude Code, que também tinha escrito o documento.)

**O que fizemos com a resposta:**

*(a preencher pelo grupo)*
