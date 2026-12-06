set.seed(20261203)

# --- 1. Leitura dos dados ------------------------------------------------------
# Amostra extraida no console do BigQuery (basedosdados.org) com a consulta:
#
#   SELECT tempo_emprego, vinculo_ativo_3112, valor_remuneracao_media,
#          grau_instrucao_apos_2005, idade, sexo, tamanho_estabelecimento
#   FROM `basedosdados.br_me_rais.microdados_vinculos` AS t
#   WHERE ano = 2019 AND sigla_uf = 'RJ' AND id_municipio = '3304557'
#     AND tempo_emprego <= 36
#   ORDER BY FARM_FINGERPRINT(CONCAT('20261203', TO_JSON_STRING(t)))
#   LIMIT 20000
#
# A ordenacao pelo hash de cada linha torna a amostra reproduzivel.

raw <- read_csv(file.path(INPDIR, "rais_rj_2019_amostra.csv"),
                show_col_types = FALSE,
                col_types = cols(.default = col_character()))

# --- 2. Limpeza ----------------------------------------------------------------
# Codigos da RAIS:
#   grau_instrucao_apos_2005: 1 analfabeto ... 9 superior completo, 10 mestrado, 11 doutorado
#   tamanho_estabelecimento:  1 (zero) ... 10 (1000 ou mais empregados)
#   sexo: 1 masculino, 2 feminino

base <- raw |>
  mutate(
    meses     = as.numeric(tempo_emprego),
    desligado = 1 - as.numeric(vinculo_ativo_3112 %in% c("1", "true", "TRUE")),
    dura12    = as.numeric(meses > 12),
    remun     = as.numeric(valor_remuneracao_media),
    idade     = as.numeric(idade),
    mulher    = as.numeric(sexo %in% c("2", "F", "Feminino")),
    grau      = as.numeric(grau_instrucao_apos_2005),
    educ = cut(grau, breaks = c(0, 4, 6, 8, 11),
               labels = c("Fund. incompleto", "Fund. completo",
                          "Medio completo", "Superior completo")),
    tam  = as.numeric(tamanho_estabelecimento),
    tam_estab = cut(tam, breaks = c(0, 4, 6, 8, 10),
                    labels = c("Ate 19", "20 a 99", "100 a 499", "500 ou mais"))
  ) |>
  filter(remun > 0, !is.na(meses), !is.na(desligado),
         !is.na(educ), !is.na(tam_estab), !is.na(idade)) |>
  mutate(log_sal = log(remun))

glimpse(base)
count(base, desligado)
count(base, mulher)

# --- 3. Item 1: LPM, logit e probit --------------------------------------------

f_bin <- dura12 ~ log_sal + educ + idade + mulher + tam_estab

lpm    <- feols(f_bin, data = base, vcov = "hetero")
logit  <- glm(f_bin, family = binomial("logit"),  data = base)
probit <- glm(f_bin, family = binomial("probit"), data = base)

ame <- list(
  "LPM"    = avg_slopes(lpm),
  "Logit"  = avg_slopes(logit,  vcov = "HC1"),
  "Probit" = avg_slopes(probit, vcov = "HC1")
)

modelsummary(ame, shape = term + contrast ~ model, stars = TRUE,
             gof_map = "nobs")
modelsummary(ame, shape = term + contrast ~ model, stars = TRUE,
             fmt = 4, gof_map = "nobs",
             coef_rename = c(educ = "Escolaridade", idade = "Idade",
                             log_sal = "Log da remuneração", mulher = "Mulher",
                             tam_estab = "Tamanho do estabelecimento"),
             title = "Efeitos marginais médios: P(vínculo durar mais de 12 meses)",
             notes = "Erros-padrão robustos entre parênteses. Categorias de referência: fundamental incompleto; estabelecimento com até 19 empregados.",
             output = file.path(OUTDIR, "q2_binario.tex"))

# Predicoes do LPM fora de [0, 1]
pred_lpm <- fitted(lpm)
cat("Predicoes do LPM fora de [0,1]:", sum(pred_lpm < 0 | pred_lpm > 1),
    "de", length(pred_lpm), "\n")

# --- 4. Item 2: Kaplan-Meier e log-rank ----------------------------------------

km <- survfit(Surv(meses, desligado) ~ mulher, data = base)
km
lr <- survdiff(Surv(meses, desligado) ~ mulher, data = base)   # teste de log-rank
lr
p_lr <- 1 - pchisq(lr$chisq, df = length(lr$n) - 1)

lr_tab <- tibble(
  Grupo = c("Homens", "Mulheres"),
  `Vínculos` = as.numeric(lr$n),
  `Desligamentos observados` = as.numeric(lr$obs),
  `Desligamentos esperados` = as.numeric(lr$exp)
)
datasummary_df(lr_tab, fmt = 1,
               title = "Teste de log-rank: homens vs. mulheres",
               notes = sprintf("Qui-quadrado = %.2f, 1 grau de liberdade, p-valor = %.3f.",
                               lr$chisq, p_lr),
               output = file.path(OUTDIR, "q2_logrank.tex"))

plot_km <- function() {
  plot(km, col = c("steelblue", "firebrick"), lwd = 2, mark.time = FALSE,
       xlab = "Meses de emprego", ylab = "Probabilidade de o vinculo continuar",
       ylim = c(0, 1))
  legend("bottomleft", legend = c("Homens", "Mulheres"),
         col = c("steelblue", "firebrick"), lwd = 2, bty = "n")
}
plot_km()
jpeg(file.path(OUTDIR, "q2_km.jpeg"), width = 6, height = 4, units = "in", res = 300, quality = 95)
plot_km()
dev.off()

# --- 5. Item 3: Cox ------------------------------------------------------------

cox <- coxph(Surv(meses, desligado) ~ log_sal + educ + idade + mulher + tam_estab,
             data = base)
summary(cox)   # coluna exp(coef) = hazard ratios

modelsummary(list("Cox (hazard ratios)" = cox), exponentiate = TRUE,
             stars = TRUE, gof_map = "nobs",
             output = file.path(OUTDIR, "q2_cox.tex"))
