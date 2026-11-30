# MEMORY — Questão 5 (decisões e achados)

Registro das decisões tomadas na implementação do desenho (`RESEARCH_BRIEF.md`) e
do que os dados mostraram. Mais recente embaixo. Números de `output/q5_*.csv`.

## 29/11/2026 — Primeira implementação (`code/5_q5_mini_artigo.R`)

### Decisões de dados
- **Leitura:** só 6 colunas do `Disp_PrEP_2025.csv`, com `fread(encoding = "UTF-8")`.
  O arquivo está em UTF-8, apesar dos acentos quebrados se lido como Latin-1.
  O `Banco_PrEP_2025.csv` não entra na estimação; serviu só para conferir que a
  primeira dispensação calculada bate com `dt_disp_min` (99,8% dos usuários).
- **456 dispensações sem `Cod_unificado`:** descartadas.
- **`tp_servico_atendimento = "nan"`:** conta como **fora da APS**. É 100% das
  dispensações de 2018 a 2020 (o campo não existia) e 4,1% das primeiras
  dispensações de 2022 a 2025.
- **Empates na primeira dispensação:** nenhum usuário tem duas unidades no dia da
  primeira dispensação, então não há regra de desempate.
- **Cache:** `tmp/q5_base.rds` (dispensações reduzidas e usuários novos). Apagar
  para reprocessar o CSV. `tmp/q5_painel.rds` é regravado a cada execução.

### Amostra (bateu com o desenho)
- 405 municípios com dispensação antes de 2023: 77 na amostra (23/23/31), 33 com
  entrada em 2021–22 e 295 sem APS sustentada.
- Coortes por trimestre (t = 1 em 2022T1): de t = 5 (2023T1) a t = 16 (2025T4).
  A coorte t = 16 (3 municípios) não tem controle não-tratado-ainda e o `did` a
  usa só como controle. Os grupos efetivamente estimados vão de 5 a 15.
- Coortes pequenas (t = 7, 8, 12, 16): o `did` avisa que há poucas observações.

### Decisões de estimação
- **EP do CS:** analítico, pela função de influência (`bstrap = FALSE`). Como a
  unidade do `did` é o município, o EP já é clusterizado por município.
  Conferido: o EP calculado pela função de influência é igual ao do pacote.
- **Wald dos leads (CS):** qui-quadrado com a vcov da função de influência do
  event study; e = −1 é a referência. **Dois testes:** todos os leads (o pedido)
  e só e = −4..−2. Motivo: com todos os leads, a vcov fica mal condicionada em
  amostras pequenas. No tratamento estrito (14 municípios), o número de condição
  é cerca de 63.000 e o p-valor é 10⁻¹⁹⁶, o que não tem sentido.
- **Wald dos leads (Sun–Abraham):** o `fixest::wald()` testa as 52 interações
  coorte × período, e não os leads agregados. O script refaz a agregação (pesos =
  observações por coorte em cada período relativo) e confere com `coef()` e `se()`
  do fixest (diferença menor que 10⁻¹⁵).
- **Placebo:** g − 4. O efeito placebo é a média do event study em e = 0..3, ou
  seja, só trimestres antes da adoção verdadeira. A coorte de 2023T1 (placebo em
  t = 1) não tem período pré e sai (11 municípios).
- **Tratamento estrito:** o município entra se, nos 12 meses a partir da entrada,
  alguma dispensação de APS sai de **unidade nova** (primeira dispensação da
  unidade no mês de entrada ou depois) ou de unidade com **nome de APS** (regex:
  UBS, USF, CMS, UBSF, ESF, UAPS, UBASF, "Unidade Básica", "Saúde da Família",
  "Centro (Municipal) de Saúde", "Posto de Saúde"). **Resultado: 14 municípios**
  (o pedido dizia "uns 13"). Olhando só o mês de entrada, saem de 7 a 9.
- **Figura do event study:** janela e = −8..8. O CSV traz todos os e.
- **Primeiro estágio:** a janela de 12 meses é cortada em dez/2025 para quem
  entrou em 2025 (coluna `meses_obs` no CSV).

### Achados que o grupo precisa considerar (não mudam o desenho sozinhos)
1. **Boa parte da "APS" sai de SAE/CTA.** No mês de entrada, a maioria das
   dispensações marcadas como APS vem de unidades com nome de serviço
   especializado (SAE, CTA, hospitais). Pode ser reclassificação do serviço, e não
   oferta nova na APS. Por isso o teste de tratamento estrito importa.
2. **Tendência prévia no total de novos.**
   - Os leads do CS (total) ficam em torno de −0,10 de e = −6 a −2, em relação a e = −1.
   - O Wald não rejeita (p = 0,29 com todos os leads; p = 0,51 com −4..−2).
   - O **placebo dá +0,184 (EP 0,079; p = 0,02)**, e não nulo.
   - O Sun–Abraham rejeita leads nulos (p ≈ 6·10⁻⁸ com todos; p = 0,053 com −4..−2).
   - Leitura possível: os municípios adotam a APS quando a procura por PrEP já está
     subindo.
3. **O primeiro estágio no CS é mais fraco que no TWFE:** via APS +0,227 (0,130),
   contra +0,505 no TWFE. Os leads de "via APS" também rejeitam (p = 0,02), porque
   há dispensações esporádicas de APS antes da entrada sustentada.
4. **Sun–Abraham via APS não é confiável:** quase não há novos via APS antes da
   entrada, e o Poisson diverge nos leads (coeficientes de ±11).
5. **8 municípios têm cerca de 100% dos novos via APS** no primeiro ano, o que é
   compatível com o achado 1 (todo o serviço passou a ser registrado como APS).

### Resultados (CS, log(1+n), 77 municípios)
| Desfecho | ATT | EP | p Wald (todos os leads) | p Wald (−4..−2) |
|---|---|---|---|---|
| Total | −0,031 | 0,116 | 0,294 | 0,509 |
| Via APS | +0,227 | 0,130 | 0,021 | 0,025 |
| Fora da APS | −0,002 | 0,100 | 0,251 | 0,945 |

O TWFE reproduz a prévia (+0,097 / +0,505 / +0,022). A descritiva do primeiro
estágio reproduz a referência (mediana 6,5%, média 21,0%, 20 acima de 20%).

## 29/11/2026 — Especificação alternativa "inclui coorte 2022"

### Por que as entradas de 2021 ficam fora (data de adoção censurada)
- No país, os registros de APS só aparecem de verdade a partir de **ago/2021**:
  3 em jul/2021, 44 em ago e 254 em set (contagem do CSV bruto; 1 dos 254 não
  tem `Cod_unificado` e sai na limpeza, por isso a base limpa mostra 253).
- Antes disso há só **2 registros isolados** (15/03 e 13/04/2021), do mesmo
  usuário, na "UBS JARDIM BOA VISTA". Não formam entrada sustentada.
- Logo, um município que "entra" em 2021 pela regra pode já ter PrEP na APS antes
  de o campo existir: a data de adoção é **censurada à esquerda**. Por isso as
  entradas de 2021 são excluídas nas duas especificações.

### Implementação
- O script foi parametrizado: a lista `SPECS` em `code/5_q5_mini_artigo.R` define
  cada especificação, e `roda_spec()` roda para todas a amostra (com checagem),
  o painel, o CS nos 3 desfechos, o event study, o placebo e o primeiro estágio.
  TWFE, Sun–Abraham e as robustezes rodam só na especificação atual.
- O índice de trimestre passou a ser **2021T1 = 1** (2022T1 = 5, 2025T4 = 20).
  Os resultados da especificação atual ficaram idênticos (diferença 0 em todas as
  tabelas e no event study). O Sun–Abraham corta em t ≤ 16 (= 2024T4).
- **N do placebo** agora conta os municípios efetivamente usados: a coorte cujo
  placebo cai no 1º trimestre do painel não tem período pré e sai. Na atual são
  66 (saem os 11 da coorte 2023T1); na com 2022 são 45 (saem os 3 de 2022T1).
  Antes a tabela mostrava 77.

### Amostra "inclui coorte 2022" (bateu)
- Painel 2021T1–2025T4. Universo: 180 municípios com dispensação antes de
  01/01/2021. **48 na amostra** (coortes 2022/23/24/25 = 13/11/8/16); saem 10 com
  entrada em 2021 e 122 sem APS sustentada.

### Resultados lado a lado (CS, log(1+n); `output/q5_comparacao_specs.csv`)
| Desfecho | Atual (77) ATT (EP) | p Wald −4..−2 | Com 2022 (48) ATT (EP) | p Wald −4..−2 |
|---|---|---|---|---|
| Total | −0,031 (0,116) | 0,509 | +0,116 (0,094) | 0,687 |
| Via APS | +0,227 (0,130) | 0,025 | +0,953 (0,184) | 0,346 |
| Fora da APS | −0,002 (0,100) | 0,945 | +0,071 (0,099) | 0,382 |
| Placebo −4 trim. (total) | +0,184 (0,079), N 66 | 0,536 | +0,224 (0,070), N 45 | 0,264 |

- Na especificação com 2022, o primeiro estágio no CS é bem mais forte (+0,95) e
  os leads de −4 a −2 não rejeitam em nenhum desfecho. Mas o Wald com todos os
  leads rejeita para o total (p = 0,037) e para via APS (p < 0,001), e o placebo
  continua positivo e significativo (p = 0,001).
- Primeiro estágio descritivo (com 2022): mediana 4,9%, média 9,0%, 5 municípios
  acima de 20%. É menor que na atual (6,5% / 21,0% / 20).

## 29/11/2026 — Robustez da especificação "inclui coorte 2022"

As linhas novas ficam em `output/q5_robustez.{csv,tex}`, com o prefixo `[c/ 2022]`
e uma coluna "Nota". As linhas antigas da tabela não mudaram (diferença 0).

1. **Sem 2021T1–T2 (2ª onda da COVID): o vale e o placebo NÃO desaparecem.**
   - Os leads e = −6/−5 vão de −0,195/−0,138 para −0,211/−0,134.
   - O placebo passa de +0,224 (0,070) para +0,220 (0,076), com p = 0,004 e
     N = 39 (as coortes 2022T1–T3 ficam sem período pré).
   - O ATT do total não muda (+0,116): com período-base universal, a coorte mais
     antiga (2022T1) usa 2021T4 como base, então 2021T1–T2 só afeta os leads.
2. **Event study por coorte** (`q5_event_study_coortes_inc2022.*`).
   - Média de e = −6/−5: 2022 −0,156 (0,083); 2023 −0,163 (0,105);
     **2024 −0,259 (0,110), a única com p < 0,05**; 2025 −0,121 (0,109).
   - O vale aparece em todas as coortes, mas só a de 2024 tem uma queda sustentada
     (e = −7 a −4). Na de 2023, ele está num único ponto (e = −6).
   - EP calculado com pesos fixos (n de municípios por coorte g); o termo de
     estimação dos pesos do `aggte` é omitido. Conferido: numa célula isolada, o EP
     bate com o do `did`.
3. **Antecipação = 1 trimestre** (base g − 2; os leads testados são e ≤ −3).
   - Total −0,053 (0,099); via APS +1,169 (0,210); fora da APS −0,132 (0,099).
   - Wald −4..−3 não rejeita (p = 0,88 / 0,64 / 0,76). Com todos os leads,
     rejeita (p = 0,016 / < 0,001 / 0,033).
4. **Poder.**
   - O efeito mínimo detectável do total (5%, poder 80%) é 2,80 × 0,094 =
     **0,265 log-pontos**.
   - O teto implícito do primeiro estágio é s = soma(novos_aps)/soma(novos) nos
     12 meses após a entrada = 0,047, o que dá −log(1−s) = **0,048 log-pontos**.
   - Mesmo que todo novo usuário via APS fosse adicional, o efeito no total
     (≈ 0,05) seria cerca de 5,5 vezes menor que o MDE. **O desenho não tem poder
     para detectar criação líquida de usuários.**
5. **HonestDiD** (magnitudes relativas, `HonestDiD` 0.2.8 instalado do CRAN e
   incluído no master).
   - Event study do total, janela e = −8..8 sem e = −1; alvo: média de e = 0..8,
     que dá +0,076 (0,078).
   - IC original: [−0,076; 0,228]. Com Mbar = 0,25: [−0,352; 0,514]; com
     Mbar = 0,5: [−0,722; 0,883]; com Mbar = 1: [−1,488; 1,550].
   - Como o efeito já é não significativo com Mbar = 0, não há "breakdown". O que
     se vê é que, com violações das tendências paralelas de até ¼ das observadas
     antes da entrada, o intervalo já é muito largo.
   - A partir de Mbar ≥ 1, o limite ±1,55 parece vir da grade interna do pacote.
   - Saída completa: `q5_honestdid_inc2022.csv`.
