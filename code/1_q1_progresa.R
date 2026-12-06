# =============================================================================
# 1_q1_progresa.R
# Objetivo: Q1 - RCT do Progresa: balanceamento, ITT, heterogeneidade, MHT e poder
# Autores:  Joao Lopes e João Guilherme Dias
# Data:     28/11/2026
# Inputs:   input/progresa_sample.csv
# Outputs:  output/q1_balanceamento.tex, output/q1_itt.tex,
#           output/q1_heterogeneidade.jpeg, output/q1_mht.tex, output/q1_poder.tex
# =============================================================================
# Rodar a partir do _master.R (caminhos INPDIR, TMPDIR, OUTDIR definidos la).
# Base: 2 ondas (1997 = linha de base, antes do programa; 1998 = pos-tratamento).
#   progresa = "basal" (localidade tratada) ou "0"; poor = "pobre"/"no pobre";
#   sc = matriculado(a) na escola; village = localidade; sex = 1 se menino.

set.seed(20261203)

# --- 1. Leitura dos dados ------------------------------------------------------

raw <- read_csv(file.path(INPDIR, "progresa_sample.csv"), show_col_types = FALSE)

# --- 2. Limpeza ----------------------------------------------------------------

base_all <- raw |>
  mutate(
    progresa = as.integer(progresa == "basal"),
    pobre    = poor == "pobre",
    mulher   = 1 - sex,
    enroll   = sc,
    tam_dom  = fam_n,
    idade    = age,
    localidade = village
  ) |>
  filter(pobre, idade >= 6, idade <= 17)       # elegiveis, 6 a 17 anos

base97 <- base_all |> filter(year == 97)       # linha de base
base   <- base_all |> filter(year == 98)       # pos-tratamento (ITT)

glimpse(base)
cat("Localidades:", n_distinct(base$localidade),
    "| tratadas:", n_distinct(base$localidade[base$progresa == 1]), "\n")

# --- 3. Item 2: Balanceamento (linha de base, 1997) ----------------------------
# Cinco caracteristicas pre-programa. Troquem a lista se preferirem outras.
vars_bal <- c(idade = "Idade da crianca",
              hohedu = "Escolaridade do chefe (anos)",
              hohage = "Idade do chefe",
              tam_dom = "Tamanho do domicilio",
              dist_sec = "Distancia ate escola secundaria (km)")

bal <- map_dfr(names(vars_bal), function(v) {
  f   <- feols(as.formula(paste(v, "~ progresa")), cluster = ~ localidade,
               data = base97)
  tibble(
    Variavel      = vars_bal[[v]],
    `Controle`    = mean(base97[[v]][base97$progresa == 0], na.rm = TRUE),
    `Tratamento`  = mean(base97[[v]][base97$progresa == 1], na.rm = TRUE),
    `p-valor`     = pvalue(f)[["progresa"]]
  )
})
bal

datasummary_df(bal, fmt = 3, output = file.path(OUTDIR, "q1_balanceamento.tex"))

# Teste F conjunto: progresa sobre as cinco variaveis, cluster na localidade
f_bal <- feols(progresa ~ idade + hohedu + hohage + tam_dom + dist_sec,
               cluster = ~ localidade, data = base97)
wald(f_bal, keep = "idade|hohedu|hohage|tam_dom|dist_sec")   # H0: os 5 coeficientes = 0

# Guarda o resultado do teste F
w <- wald(f_bal, keep = "idade|hohedu|hohage|tam_dom|dist_sec", print = FALSE)

# Linhas extras com F e p-valor
linhas_f <- data.frame(
  term = c("F conjunto", "p-valor (F)"),
  modelo = c(sprintf("%.2f", w$stat), sprintf("%.3f", w$p))
)

modelsummary(
  list("Progresa" = f_bal),
  stars = TRUE,
  coef_rename = c(
    "idade"    = "Idade da criança",
    "hohedu"   = "Escolaridade do chefe (anos)",
    "hohage"   = "Idade do chefe",
    "tam_dom"  = "Tamanho do domicílio",
    "dist_sec" = "Distância até escola secundária (km)"
  ),
  gof_map = c("nobs", "r.squared"),
  add_rows = linhas_f,
  title = "Teste conjunto de balanceamento: regressão de progresa sobre características pré-programa",
  notes = "Erros-padrão clusterizados por localidade entre parênteses.",
  output = file.path(OUTDIR, "q1_ftest.tex")
)

# --- 4. Item 3: ITT ------------------------------------------------------------

m1 <- feols(enroll ~ progresa, cluster = ~ localidade, data = base)
m2 <- feols(enroll ~ progresa + idade + mulher + tam_dom,
            cluster = ~ localidade, data = base)

modelsummary(list("Sem controles" = m1, "Com controles" = m2),
             stars = TRUE, gof_map = c("nobs", "r.squared"),
             coef_rename = c(progresa = "Progresa (ITT)", idade = "Idade",
                             mulher = "Mulher", tam_dom = "Tamanho do domicilio"))
modelsummary(list("Sem controles" = m1, "Com controles" = m2),
             stars = TRUE, gof_map = c("nobs", "r.squared"),
             coef_rename = c(progresa = "Progresa (ITT)", idade = "Idade",
                             mulher = "Mulher", tam_dom = "Tamanho do domicilio"),
             output = file.path(OUTDIR, "q1_itt.tex"))

tau_hat <- coef(m1)[["progresa"]]

# --- 5. Item 4: Heterogeneidade e testes multiplos -----------------------------

base <- base |>
  mutate(
    sexo_lbl  = if_else(mulher == 1, "Meninas", "Meninos"),
    faixa     = cut(idade, breaks = c(5, 11, 14, 17),
                    labels = c("6 a 11", "12 a 14", "15 a 17")),
    subgrupo  = paste(sexo_lbl, faixa)
  )

het <- base |>
  filter(!is.na(mulher)) |>
  group_by(sexo_lbl, faixa) |>
  group_modify(~ {
    m <- feols(enroll ~ progresa, cluster = ~ localidade, data = .x)
    tibble(tau = coef(m)[["progresa"]], se = se(m)[["progresa"]],
           p = pvalue(m)[["progresa"]], n = nobs(m))
  }) |>
  ungroup() |>
  mutate(lo = tau - 1.96 * se, hi = tau + 1.96 * se)

fig_het <- ggplot(het, aes(x = faixa, y = tau, colour = sexo_lbl)) +
  geom_hline(yintercept = 0, linetype = "dashed") +
  geom_pointrange(aes(ymin = lo, ymax = hi),
                  position = position_dodge(width = 0.4)) +
  labs(x = "Faixa etaria", y = "ITT sobre matricula (IC 95%)", colour = NULL) +
  theme_minimal() +
  theme(legend.position = "bottom")
fig_het
ggsave(file.path(OUTDIR, "q1_heterogeneidade.jpeg"), fig_het, width = 6, height = 4, dpi = 300)

mht <- het |>
  transmute(Subgrupo = paste(sexo_lbl, faixa), ITT = tau, `p original` = p,
            Bonferroni = p.adjust(p, method = "bonferroni"),
            Holm       = p.adjust(p, method = "holm"),
            BH         = p.adjust(p, method = "BH"))
mht

# Quantos continuam significativos a 5% em cada criterio
mht |> summarise(across(c(`p original`, Bonferroni, Holm, BH), ~ sum(.x < 0.05)))

datasummary_df(mht, fmt = 3, output = file.path(OUTDIR, "q1_mht.tex"))

# --- 6. Item 5: Poder ----------------------------------------------------------

m <- 50                                              # criancas por localidade
d <- (tau_hat / 2) / sd(base$enroll, na.rm = TRUE)   # MDE em desvios-padrao
n <- pwr.t.test(d = d, sig.level = 0.05, power = 0.80)$n   # por braco, sem cluster

poder <- tibble(ICC = c(0.05, 0.10, 0.15)) |>
  mutate(DE = 1 + (m - 1) * ICC,                      # design effect
         `Localidades necessarias` = ceiling(2 * n * DE / m))
poder

datasummary_df(poder, fmt = 2, output = file.path(OUTDIR, "q1_poder.tex"))