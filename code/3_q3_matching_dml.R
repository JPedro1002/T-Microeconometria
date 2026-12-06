# =============================================================================
# 3_q3_matching_dml.R
# Objetivo: Q3 - Propensity score, matching, IPW e DML (Bolsa Familia, PNAD Continua 2019)
# Autores:  João Lopes e João Guilherme Dias
# Data:     05/12/2026
# Inputs:   input/pnadc_2019_visita1.csv (exportacao com os codigos do IBGE)
#           ou os arquivos oficiais PNADC_2019_visita1_*.zip e
#           input_PNADC_2019_visita1_*.txt, ambos em input/.
# Outputs:  output/q3_overlap.pdf, output/q3_balanceamento.pdf,
#           output/q3_comparacao.tex
# =============================================================================
# Rodar a partir do _master.R (caminhos INPDIR, TMPDIR, OUTDIR definidos la).

set.seed(20261203)

# --- 1. Leitura dos dados ------------------------------------------------------

# Usar a primeira visita de 2019, incluindo todos os moradores do domicílio.
campos <- c("ANO", "TRIMESTRE", "UF", "UPA", "V1008", "V1014", "V1022",
            "V2003", "V2005", "V2007", "V2009", "V2010", "V3002", "V5002A",
            "V5002A2", "VD2003", "VD3005", "VD5007")
arquivo_csv <- file.path(INPDIR, "pnadc_2019_visita1.csv")

if (file.exists(arquivo_csv)) {
  bruta <- read_csv(arquivo_csv, col_types = cols(.default = "c"))
  names(bruta) <- toupper(names(bruta))
} else {
  zip_pnad <- list.files(INPDIR, "^PNADC_2019_visita1.*\\.zip$", full.names = TRUE)
  layout_pnad <- list.files(INPDIR, "^input_PNADC_2019_visita1.*\\.txt$", full.names = TRUE)
  stopifnot("Coloque um ZIP e um layout da PNAD 2019 em input/" =
              length(zip_pnad) == 1L && length(layout_pnad) == 1L)

  # Cada linha do layout informa a posição inicial, o nome e a largura da coluna.
  linhas <- read_lines(layout_pnad, locale = locale(encoding = "Latin1"))
  campos_layout <- str_match(linhas, "^\\s*@(\\d+)\\s+(\\w+)\\s+\\$?(\\d+)\\.")
  layout <- tibble(inicio = as.integer(campos_layout[, 2]),
                   nome = toupper(campos_layout[, 3]),
                   largura = as.integer(campos_layout[, 4])) |>
    filter(nome %in% campos)

  posicoes <- fwf_positions(layout$inicio, layout$inicio + layout$largura - 1L,
                            col_names = layout$nome)
  bruta <- read_fwf(zip_pnad, posicoes, col_types = cols(.default = "c"))
}

bruta <- bruta |>
  select(all_of(campos)) |>
  mutate(across(everything(), as.integer))
stopifnot("A base precisa conter registros de 2019" = nrow(bruta) > 0L && all(bruta$ANO == 2019L))

# --- 2. Limpeza ----------------------------------------------------------------

# Identificar o domicílio e montar a renda antes de filtrar as idades.
# VD5007 é a renda domiciliar habitual dos componentes do domicílio.
# Pensionistas, empregados domésticos e seus parentes ficam fora desse cálculo.
base_q3 <- bruta |>
  filter(V2005 %in% 1:16) |>
  mutate(
    domicilio = paste(TRIMESTRE, UPA, V1008, V1014, sep = "-"),
    valor_pbf = case_when(V5002A == 1L ~ V5002A2, V5002A == 2L ~ 0L)
  )

stopifnot("Há moradores duplicados na base" = !anyDuplicated(base_q3[c("domicilio", "V2003")]))

domicilios <- base_q3 |>
  group_by(domicilio) |>
  summarise(
    pbf = as.integer(any(V5002A == 1L)),
    valor_pbf_dom = sum(valor_pbf),
    moradores = n(),
    .groups = "drop"
  )

chefes <- base_q3 |>
  filter(V2005 == 1L) |>
  transmute(domicilio, educ_chefe = VD3005)

base_q3 <- base_q3 |>
  filter(between(V2009, 7L, 15L)) |>
  left_join(domicilios, by = "domicilio", relationship = "many-to-one") |>
  left_join(chefes, by = "domicilio", relationship = "many-to-one") |>
  mutate(
    freq = case_when(V3002 == 1L ~ 1L, V3002 == 2L ~ 0L),
    idade = V2009,
    mulher = case_when(V2007 == 2L ~ 1L, V2007 == 1L ~ 0L),
    raca = factor(V2010, levels = 1:5,
                  labels = c("Branca", "Preta", "Amarela", "Parda", "Indígena")),
    regiao = factor(UF %/% 10L, levels = 1:5,
                    labels = c("Norte", "Nordeste", "Sudeste", "Sul", "Centro-Oeste")),
    urbano = case_when(V1022 == 1L ~ 1L, V1022 == 2L ~ 0L),
    # Conferir se a extração preservou todos os componentes para calcular a renda.
    renda_pc = if_else(moradores == VD2003 & VD5007 >= valor_pbf_dom,
                      (VD5007 - valor_pbf_dom) / VD2003, NA_real_),
    # log(1 + renda per capita) mantém crianças de domicílios com renda zero.
    log_renda = log1p(renda_pc)
  )

covariados <- c("idade", "mulher", "raca", "educ_chefe", "log_renda", "regiao", "urbano")
amostra_q3 <- base_q3 |>
  select(freq, pbf, all_of(covariados)) |>
  drop_na() |>
  droplevels()
glimpse(amostra_q3)
cat("Crianças (7 a 15 anos):", nrow(base_q3),
    "| casos completos:", nrow(amostra_q3), "\n")

# --- 3. Estimacao --------------------------------------------------------------

# Item 1: estimar o logit uma vez, antes do corte de suporte.
formula_ps <- reformulate(covariados, response = "pbf")
logit_q3 <- glm(formula_ps, data = amostra_q3, family = binomial())
amostra_q3$ps <- predict(logit_q3, type = "response")
suporte_q3 <- amostra_q3 |>
  filter(between(ps, 0.05, 0.95)) |>
  droplevels()
print(table(Tratamento = amostra_q3$pbf, No_suporte = between(amostra_q3$ps, 0.05, 0.95)))
stopifnot("O recorte precisa ter tratados e controles" = n_distinct(suporte_q3$pbf) == 2L)

# Item 2: matching 1:1 sem reposição. O caliper é de 0,05 desvio-padrão
# do escore, como no padrão do MatchIt usado no enunciado.
pares_q3 <- matchit(formula_ps, data = suporte_q3, method = "nearest",
                    distance = suporte_q3$ps, ratio = 1, replace = FALSE,
                    estimand = "ATT", caliper = 0.05, std.caliper = TRUE)
pareada_q3 <- match_data(pares_q3)
m_pares <- feols(freq ~ pbf, weights = ~ weights, data = pareada_q3, vcov = "hetero")

# Item 3: pesos de probabilidade inversa para o ATE na amostra recortada.
suporte_q3 <- suporte_q3 |>
  mutate(peso_ipw = if_else(pbf == 1L, 1 / ps, 1 / (1 - ps)))
m_ipw <- feols(freq ~ pbf, weights = ~ peso_ipw, data = suporte_q3, vcov = "hetero")

# Item 4: floresta de regressão para frequência e de classificação para o PBF.
# Transformar os fatores em indicadores para o DoubleML.
x_dml <- model.matrix(reformulate(covariados), suporte_q3)[, -1, drop = FALSE]
dados_dml <- data.frame(freq = suporte_q3$freq, pbf = suporte_q3$pbf, x_dml)
dml_data <- DoubleMLData$new(dados_dml, y_col = "freq", d_cols = "pbf",
                                 x_cols = names(dados_dml)[-(1:2)])
ml_freq <- lrn("regr.ranger", num.trees = 300)
ml_pbf <- lrn("classif.ranger", num.trees = 300, predict_type = "prob")
dml_q3 <- DoubleMLPLR$new(dml_data, ml_l = ml_freq, ml_m = ml_pbf, n_folds = 5)
dml_q3$fit()

# Item 5: os dois MQOs usam a mesma amostra recortada que o IPW e o DML.
m_simples <- feols(freq ~ pbf, data = suporte_q3, vcov = "hetero")
formula_mqo <- reformulate(c("pbf", covariados), response = "freq")
m_controles <- feols(formula_mqo, data = suporte_q3, vcov = "hetero")

# --- 4. Tabelas e figuras (salvar em OUTDIR) -----------------------------------

fig_overlap <- ggplot(amostra_q3, aes(x = ps, colour = factor(pbf))) +
  geom_density(linewidth = 0.8) +
  geom_vline(xintercept = c(0.05, 0.95), linetype = "dashed") +
  scale_colour_discrete(labels = c("Controles", "Tratados")) +
  labs(x = "Propensity score antes do corte", y = "Densidade", colour = NULL) +
  theme_minimal()

rotulos_bal <- c(distance = "Propensity score", log_renda = "Log da renda per capita",
                 educ_chefe = "Escolaridade do responsável", urbano = "Área urbana",
                 idade = "Idade", mulher = "Sexo feminino", regiao_Norte = "Norte",
                 regiao_Nordeste = "Nordeste", regiao_Sudeste = "Sudeste",
                 regiao_Sul = "Sul", `regiao_Centro-Oeste` = "Centro-Oeste",
                 raca_Branca = "Branca", raca_Preta = "Preta", raca_Amarela = "Amarela",
                 raca_Parda = "Parda", raca_Indígena = "Indígena")
fig_bal <- love.plot(pares_q3, stats = "mean.diffs", abs = TRUE,
                     binary = "std", thresholds = c(m = 0.1),
                     sample.names = c("Antes", "Depois"), var.order = "unadjusted",
                     var.names = rotulos_bal, title = "Balanceamento das covariáveis") +
  labs(x = "Diferença média padronizada absoluta") +
  theme(legend.title = element_blank())

ggsave(file.path(OUTDIR, "q3_overlap.pdf"), fig_overlap, width = 6, height = 4)
ggsave(file.path(OUTDIR, "q3_balanceamento.pdf"), fig_bal, width = 7, height = 5.5)

# Uma coluna por método. Os quatro MQOs usam EP robustos como no exemplo.
# O DML usa o erro-padrão calculado pelo DoubleML.
modelos_q3 <- list(m_simples, m_controles, m_pares, m_ipw)
estimativas <- c(vapply(modelos_q3, function(m) coef(m)[["pbf"]], numeric(1)),
                 unname(dml_q3$coef))
erros <- c(vapply(modelos_q3, function(m) se(m)[["pbf"]], numeric(1)),
           unname(dml_q3$se))
observacoes <- c(vapply(modelos_q3, nobs, numeric(1)), nrow(suporte_q3))
tabela_q3 <- rbind(sprintf("%.3f", estimativas), sprintf("(%.3f)", erros), observacoes)
colnames(tabela_q3) <- c("MQO simples", "MQO com controles", "Matching (ATT)", "IPW (ATE)", "DML (PLR)")
tabela_q3 <- data.frame(Medida = c("Bolsa Família", "Erro-padrão", "Observações"),
                        tabela_q3, check.names = FALSE)
datasummary_df(tabela_q3,
               title = "Bolsa Família e frequência escolar",
               width = c(0.21, 0.15, 0.19, 0.17, 0.14, 0.14),
               output = file.path(OUTDIR, "q3_comparacao.tex"))
