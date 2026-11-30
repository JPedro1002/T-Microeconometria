# Q5 — Desenho do estudo e estratégia de identificação

Documento para revisão crítica. Reúne o desenho, as hipóteses de identificação,
os estimadores e **todos** os resultados, inclusive os desfavoráveis.

- Código: `code/5_q5_mini_artigo.R`
- Tabelas e figuras: `output/q5_*`
- Decisões de implementação: `MEMORY.md`

Versão de 29/11/2026.

---

## 1. Pergunta e estimando

**Pergunta.** Levar a PrEP para a atenção primária (APS), em municípios que já a
ofereciam no serviço especializado, **aumenta o total de usuários novos** do
município? Ou só **desloca** de serviço usuários que começariam a PrEP de todo modo?

**Estimando.** ATT: o efeito médio da entrada sustentada da PrEP na APS sobre os
municípios que adotaram, nos trimestres depois da adoção.

**Lógica dos três desfechos:**

| Desfecho | Papel | Expectativa se houver criação | Expectativa se houver só deslocamento |
|---|---|---|---|
| Novos via APS | primeiro estágio | sobe | sobe |
| Novos fora da APS | teste de substituição | ≈ 0 | cai |
| Total de novos | efeito líquido (principal) | sobe | ≈ 0 |

---

## 2. Dados

**Fonte.** Painel de monitoramento da PrEP (Ministério da Saúde), base de
dispensações `Disp_PrEP_2025.csv`.
- Uma linha por dispensação, de 02/01/2018 a 31/12/2025.
- 1.672.709 dispensações, 322.107 usuários, 762 municípios e 1.315 unidades.
- Dicionário: `misc/Dicionário de Dados_painelPrEP (2).pdf`.

**Variáveis usadas:**

| Papel | Coluna | Observação |
|---|---|---|
| Usuário | `Cod_unificado` | 456 linhas sem ID foram descartadas |
| Data | `dt_disp` | |
| Município | `cod_ibge_udm` | município do **serviço dispensador**, não o de residência |
| Tipo de serviço | `tp_servico_atendimento` | APS = `"Atenção Primária"`; vem **por dispensação**, não por unidade |
| Unidade | `codigo_udm`, `nome_udm` | |

**Limitações dos dados que afetam a identificação:**

1. **Só há o município dispensador.** O usuário pode buscar PrEP em outro
   município. O desfecho mede **onde** a pessoa começa, não **quem** mora no
   município.
2. **O campo de tipo de serviço só existe a partir de 2021.** De 2018 a 2020, ele é
   100% `"nan"`.
   - No país, a APS só aparece de fato em ago/2021: 3 registros em jul/2021, 44 em
     ago e 254 em set. Antes disso, só 2 registros isolados.
   - Entre os usuários novos de 2022 a 2025, 4,1% têm o serviço `"nan"`; eles foram
     contados como **fora da APS**.
3. **Boa parte da "APS" sai de SAE ou CTA.** No mês de entrada, a maioria das
   dispensações marcadas como APS vem de unidades com nome de serviço especializado
   (SAE, CTA, hospitais). Pode ser **reclassificação** do serviço, e não oferta nova.
   Há 8 municípios com cerca de 100% dos novos "via APS" no primeiro ano.
4. **"Usuário novo" é a primeira dispensação na base inteira** (desde 2018).
   Quem usou PrEP antes de 2018 fora do sistema não é identificado.

---

## 3. Desenho

**Unidade e período.** Município dispensador × trimestre.

**Usuário novo.** A primeira dispensação de cada `Cod_unificado` na base inteira,
atribuída ao município e ao trimestre dessa dispensação.
- Via APS se essa primeira dispensação foi em serviço de APS; fora da APS caso
  contrário.
- Desfechos em log(1 + n). O painel é completado com zeros.

**Tratamento: entrada sustentada na APS.** É o primeiro mês, a partir de jan/2021,
com **≥ 3 dispensações de APS** no município e **≥ 1 no mês seguinte**. A coorte g é o
trimestre desse mês. O tratamento é tratado como **absorvente**: não se verifica se a
APS deixa de dispensar depois.

**Especificações:**

| | Atual (principal) | Inclui coorte 2022 |
|---|---|---|
| Painel | 2022T1–2025T4 (16 trimestres) | 2021T1–2025T4 (20 trimestres) |
| Universo | municípios com dispensação antes de 2023 (405) | municípios com dispensação antes de 2021 (180) |
| Coortes | entrada em 2023–2025 | entrada em 2022–2025 |
| Amostra | **77** (23/23/31) | **48** (13/11/8/16) |
| Excluídos | 33 com entrada em 2021–22; 295 sem APS sustentada | 10 com entrada em 2021; 122 sem APS sustentada |

**Por que as entradas de 2021 ficam fora.** O registro de APS começa em ago/2021, então
um município que "entra" em 2021 pode já oferecer PrEP na APS antes de o campo
existir: a data de adoção é **censurada à esquerda**.

**Não há municípios nunca tratados na amostra.** Todos os 77 (ou 48) adotam em algum
momento. A identificação vem só da **variação no momento da adoção**. Os 295 sem APS
sustentada não entram como controle, porque são municípios diferentes (menores e com
pouca PrEP).

---

## 4. Estratégia de identificação

### Hipóteses

- **H1. Tendências paralelas com controles ainda não tratados.** Na ausência da APS,
  o log(1 + novos) de um município que adota em g teria evoluído como o dos
  municípios que adotam depois de t.
- **H2. Sem antecipação.** Nada muda nos novos antes do trimestre de entrada.
  Testado com `anticipation = 1`.
- **H3. SUTVA / sem transbordamento.** A entrada da APS num município não muda os
  novos de outro.
  - Ameaça: o usuário de um município vizinho pode passar a buscar PrEP na APS do
    município tratado, ou deixar de buscar.
  - Os controles são outros municípios tratados mais tarde, possivelmente na mesma
    região.
- **H4. Tratamento bem medido.** "Dispensação de APS" corresponde a oferta nova na
  atenção primária.
  - Ameaça: a reclassificação de SAE ou CTA como APS (seção 2).
  - A robustez "tratamento estrito" tenta tratar isso.
- **H5. Momento da adoção exógeno ao desfecho**, condicional aos efeitos fixos.
  - Ameaça: o município adota a APS **porque** a procura está subindo.
  - É exatamente o que os placebos sugerem (seção 6).

### Estimadores (EP clusterizado por município em todos)

1. **Callaway–Sant'Anna** (`did::att_gt`), o principal.
   - `control_group = "notyettreated"`, `base_period = "universal"`.
   - ATT simples e event study.
   - EP analítico pela função de influência (o município é a unidade).
   - A última coorte (2025T4) não tem controle e entra só como controle.
2. **TWFE** com efeitos fixos de município e de trimestre, como referência.
   Sabidamente viesado com adoção escalonada e efeitos heterogêneos.
3. **Poisson com Sun–Abraham** (`fixest::fepois` + `sunab`) em contagens.
   A coorte de 2025 é o controle e a amostra vai até 2024T4.

### Falsificação

- **Wald conjunto dos leads do event study**, em duas versões: todos os leads e só
  e = −4..−2.
  - O teste com todos os leads fica mal condicionado em amostras pequenas: leads
    distantes são identificados por poucas coortes.
  - No Sun–Abraham, a vcov dos leads agregados foi recalculada à mão, porque o
    `fixest::wald()` testa as interações coorte × período.
- **Placebo de data.** A adoção é deslocada 4 trimestres para trás, o CS é
  reestimado e se toma a média do event study em e = 0..3, que são só trimestres
  antes da adoção verdadeira. O esperado é nulo.

---

## 5. Resultados principais (CS, log(1 + n))

| Desfecho | Atual (77) ATT (EP) | p Wald, todos os leads | p Wald −4..−2 | Com 2022 (48) ATT (EP) | p Wald, todos os leads | p Wald −4..−2 |
|---|---|---|---|---|---|---|
| Total | −0,031 (0,116) | 0,294 | 0,509 | +0,116 (0,094) | 0,037 | 0,687 |
| Via APS | +0,227 (0,130) | 0,021 | 0,025 | **+0,953 (0,184)** | < 0,001 | 0,346 |
| Fora da APS | −0,002 (0,100) | 0,251 | 0,945 | +0,071 (0,099) | 0,112 | 0,382 |

- **TWFE (atual):** total +0,097 (0,060); via APS +0,505 (0,087); fora da APS
  +0,022 (0,059).
- **Sun–Abraham Poisson (atual):**
  - Total +0,128 (0,082); fora da APS +0,104 (0,087).
  - Via APS +0,381 (0,497), mas não é confiável: quase não há novos via APS antes da
    entrada e o Poisson diverge nos leads.

**Descritiva do primeiro estágio** (parcela dos novos que entram pela APS nos 12 meses
após a entrada, por município):
- Atual: mediana 6,5%, média 21,0%, 20 municípios acima de 20%.
- Com 2022: mediana 4,9%, média 9,0%, 5 municípios acima de 20%.

Figuras: `output/q5_event_study.png`, `q5_event_study_inc2022.png`,
`q5_event_study_coortes_inc2022.png` e `q5_primeiro_estagio*.png`.

---

## 6. Falsificação e robustez: o que deu

### Evidência contra tendências paralelas (H1/H5)

| Teste | Atual | Com 2022 |
|---|---|---|
| Placebo −4 trimestres (total) | **+0,184 (0,079), p = 0,02**, N = 66 | **+0,224 (0,070), p = 0,001**, N = 45 |
| Placebo sem 2021T1–T2 (COVID) | — | **+0,220 (0,076), p = 0,004**, N = 39 |
| Leads do CS, total, e = −6/−5 | ≈ −0,16 / −0,14 | −0,195 / −0,138 |
| Wald Sun–Abraham, total: todos / −4..−2 | p ≈ 6·10⁻⁸ / 0,053 | — |

- Os leads do total ficam negativos em relação a e = −1, ou seja, **o total sobe nos
  trimestres antes da entrada**.
- Excluir a segunda onda da COVID (2021T1–T2) não muda o vale nem o placebo.
- **Por coorte (com 2022)**, média de e = −6/−5: 2022 −0,156 (0,083); 2023 −0,163
  (0,105); **2024 −0,259 (0,110)**; 2025 −0,121 (0,109).
  - O vale aparece em todas as coortes; só a de 2024 tem uma queda sustentada.
  - Nesse cálculo, os EP tratam os pesos como fixos.

### Robustez (CS, total, especificação atual)

| Especificação | ATT (EP) | N | p Wald, todos / −4..−2 |
|---|---|---|---|
| Sem a coorte de 2025 | −0,255 (0,147) | 46 | 0,0003 / 0,365 |
| Tratamento estrito (unidade nova ou com nome de UBS/USF/CMS) | −0,076 (0,087) | 14 | mal condicionado / 0,048 |
| Desfecho em nível | +8,53 (4,87) | 77 | 0,392 / 0,745 |
| Entrada com ≥ 5 dispensações de APS | −0,057 (0,101) | 53 | 0,004 / 0,917 |

### Robustez (especificação com 2022)

| Especificação | Total | Via APS | Fora da APS |
|---|---|---|---|
| Antecipação = 1 (base g − 2) | −0,053 (0,099) | +1,169 (0,210) | −0,132 (0,099) |

Com antecipação = 1, o Wald com os leads −4..−3 não rejeita (p = 0,88 / 0,64 / 0,76).
Com todos os leads, rejeita (p = 0,016 / < 0,001 / 0,033).

### Poder (com 2022)

- O **efeito mínimo detectável** do total (5%, poder 80%) é 2,80 × 0,094 =
  **0,265 log-pontos**.
- O **teto implícito do primeiro estágio** é s = Σ novos_aps / Σ novos nos 12 meses
  após a entrada = 4,7%, o que dá −log(1 − s) = **0,048 log-pontos**.
- Mesmo com criação total (todo usuário via APS sendo adicional), o efeito no total
  seria cerca de **5,5 vezes menor que o MDE**.

### HonestDiD (magnitudes relativas, total, com 2022)

- Alvo: média de e = 0..8, que dá +0,076 (0,078).
- IC original [−0,076; 0,228]. Com Mbar = 0,25: [−0,352; 0,514]; com Mbar = 0,5:
  [−0,722; 0,883].
- Sem breakdown, porque o efeito já não é significativo com Mbar = 0.

---

## 7. Ameaças conhecidas e perguntas em aberto

1. **Adoção endógena (H5).** Placebo positivo, leads negativos e Sun–Abraham
   rejeitando apontam para municípios que adotam quando a procura já sobe. Algum
   desenho do grupo controla isso?
2. **Poder (seção 6).** Com MDE de 0,265 e teto de 0,048, um total nulo não distingue
   criação de deslocamento. A pergunta principal é respondível com estes dados?
3. **Medida do tratamento (H4).** Se a "APS" for em grande parte SAE ou CTA
   reclassificado, o primeiro estágio mede mudança de registro e não de oferta. O
   tratamento estrito tem só 14 municípios.
4. **Controles só entre tratados.** Sem nunca tratados, a coorte de 2025 pesa muito
   como controle. Tirá-la muda o ATT do total para −0,255 (0,147).
5. **Primeiro estágio instável entre especificações:** +0,227 (atual) contra +0,953
   (com 2022) no CS; +0,505 no TWFE.
6. **Desfecho no município dispensador (H3).** Usuários que cruzam a fronteira
   municipal podem gerar transbordamentos entre tratados e controles.
7. **Escala log(1 + n)** em municípios com poucas contagens; o desfecho em nível
   aparece só como robustez.
8. **Tratamento absorvente:** não se verifica se a APS continua dispensando depois
   da entrada.
9. **Escolhas de pesquisador:** limiar de 3 dispensações + 1 no mês seguinte; corte
   de "dispensação antes de 2023" (ou 2021); janela de 12 meses na descritiva;
   `"nan"` contado como fora da APS; regex do tratamento estrito.
