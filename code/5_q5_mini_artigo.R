# =============================================================================
# 5_q5_mini_artigo.R
# Objetivo: Q5 - Mini-artigo sobre PrEP: a entrada da PrEP na atencao primaria
#           (APS) aumenta o total de usuarios novos do municipio ou so desloca
#           usuarios entre servicos? Estimando: ATT. DiD escalonado.
# Autores:  Joao Lopes e João Guilherme Dias
# Data:     29/11/2026
# Inputs:   input/Disp_PrEP_2025.csv (dispensacoes de PrEP, ate 31/12/2025)
#           Dicionario: misc/Dicionário de Dados_painelPrEP (2).pdf
# Outputs:  Especificacao atual (77 municipios):
#             output/q5_att_principal.{tex,csv}, output/q5_robustez.{tex,csv}
#             output/q5_event_study.{pdf,png,csv}
#             output/q5_primeiro_estagio.{pdf,png,csv}
#           Especificacao "inclui coorte 2022" (48 municipios):
#             output/q5_event_study_inc2022.{pdf,png,csv}
#             output/q5_primeiro_estagio_inc2022.{pdf,png,csv}
#           Comparacao lado a lado: output/q5_comparacao_specs.{tex,csv}
#           Robustez c/ 2022 (linhas [c/ 2022] em q5_robustez) e auxiliares:
#             output/q5_event_study_coortes_inc2022.{pdf,png,csv}
#             output/q5_vale_covid_inc2022.csv, output/q5_honestdid_inc2022.csv
#           output/q5_sessioninfo.txt
#           tmp/q5_base.rds, tmp/q5_painel.rds (intermediarios)
# =============================================================================
# Rodar a partir do _master.R (caminhos INPDIR, TMPDIR, OUTDIR definidos la).
# Desenho completo e decisoes: RESEARCH_BRIEF.md e MEMORY.md.
#
# Indices de tempo:
#   mi = mes,       jan/2021 = 1 ... dez/2025 = 60  (regra de entrada na APS)
#   t  = trimestre, 2021T1   = 1 ... 2025T4   = 20  (painel; 2022T1 = 5)
# Unidade do painel: municipio dispensador (cod_ibge_udm) x trimestre.
#
# Especificacoes (lista SPECS abaixo; o mesmo codigo roda para todas):
#   atual   - painel 2022T1-2025T4; disp. antes de 2023; entrada em 2023-2025.
#   inc2022 - painel 2021T1-2025T4; disp. antes de 2021; entrada em 2022-2025.
# Entradas em 2021 ficam sempre fora: o registro de APS so comeca em ago/2021 e a
# data de adocao desses municipios e censurada (ver MEMORY.md).
#
# Pacotes usados aqui: data.table, fixest, did, ggplot2, modelsummary
# (carregados no _master.R). Funcoes de data com prefixo data.table:: porque o
# lubridate (tidyverse) mascara year(), month() e quarter().

set.seed(20261203)

APS_LBL  <- "Atenção Primária"
K_ENTR   <- 3L    # dispensacoes de APS no mes de entrada (regra principal)
T_MAX    <- 20L   # 2025T4
F_BASE   <- file.path(TMPDIR, "q5_base.rds")
F_PAINEL <- file.path(TMPDIR, "q5_painel.rds")

SPECS <- list(
  atual = list(
    rotulo    = "Especificacao atual",
    t_min     = 5L,                         # 2022T1
    corte_pre = "2023-01-01",               # dispensacao antes desta data
    anos_entr = 2023:2025,
    esperado  = list(amostra = 77L, coortes = c(23L, 23L, 31L),
                     excl = c(`entrada antes do periodo` = 33L,
                              `sem APS sustentada` = 295L)),
    sufixo    = ""
  ),
  inc2022 = list(
    rotulo    = "Inclui coorte 2022",
    t_min     = 1L,                         # 2021T1
    corte_pre = "2021-01-01",
    anos_entr = 2022:2025,
    esperado  = list(amostra = 48L, coortes = c(13L, 11L, 8L, 16L), excl = NULL),
    sufixo    = "_inc2022"
  )
)

# --- 1. Leitura dos dados ------------------------------------------------------
# So as 6 colunas necessarias. A base reduzida fica em tmp/ para nao reler o CSV.

if (!file.exists(F_BASE)) {
  d <- fread(file.path(INPDIR, "Disp_PrEP_2025.csv"), encoding = "UTF-8",
             select = c("Cod_unificado", "codigo_udm", "nome_udm",
                        "cod_ibge_udm", "dt_disp", "tp_servico_atendimento"))
  d <- d[!is.na(Cod_unificado)]                          # 456 linhas sem ID
  d[, `:=`(
    mun = cod_ibge_udm,
    aps = tp_servico_atendimento == APS_LBL,             # "nan" conta como nao-APS
    mi  = (data.table::year(dt_disp) - 2021L) * 12L + data.table::month(dt_disp)
  )]
  d[, c("cod_ibge_udm", "tp_servico_atendimento") := NULL]

  # Usuario novo: primeira dispensacao do Cod_unificado na base inteira (desde 2018)
  setorder(d, Cod_unificado, dt_disp)
  novos <- d[, .SD[1L], by = Cod_unificado, .SDcols = c("mun", "dt_disp", "mi", "aps")]

  saveRDS(list(d = d, novos = novos), F_BASE)
} else {
  tmp_base <- readRDS(F_BASE)
  d     <- setDT(tmp_base$d)
  novos <- setDT(tmp_base$novos)
  rm(tmp_base)
}
# Trimestre do painel (recalculado aqui para nao depender do cache)
novos[, t := (data.table::year(dt_disp) - 2021L) * 4L + data.table::quarter(dt_disp)]
cat("Dispensacoes:", nrow(d), "| usuarios:", uniqueN(d$Cod_unificado),
    "| municipios:", uniqueN(d$mun), "\n")

# --- 2. Limpeza: tratamento, amostra e painel ----------------------------------

# Mes -> trimestre do painel (t)
mi_para_t <- function(mi) (mi - 1L) %/% 3L + 1L

# Entrada sustentada na APS: primeiro mes (a partir de jan/2021) com >= k
# dispensacoes de APS no municipio e >= 1 no mes seguinte.
entrada_aps <- function(d, k) {
  a <- d[aps == TRUE & mi >= 1L, .N, by = .(mun, mi)]
  a <- a[CJ(mun = unique(d$mun), mi = 1:60), on = .(mun, mi)][is.na(N), N := 0L]
  setorder(a, mun, mi)
  a[, N_seg := shift(N, -1L), by = mun]
  a[N >= k & N_seg >= 1L, .(mi_entr = min(mi)), by = mun]
}

# Universo: municipios com alguma dispensacao antes de spec$corte_pre. Amostra:
# entrada na APS nos anos spec$anos_entr. Saem os que entraram antes e os sem APS
# sustentada.
monta_universo <- function(d, k, spec) {
  u <- unique(d[dt_disp < as.IDate(spec$corte_pre), .(mun)])
  u <- merge(u, entrada_aps(d, k), by = "mun", all.x = TRUE)
  u[, ano_entr := 2021L + (mi_entr - 1L) %/% 12L]
  u[, grupo := fcase(is.na(mi_entr), "sem APS sustentada",
                     ano_entr < min(spec$anos_entr), "entrada antes do periodo",
                     ano_entr %in% spec$anos_entr, "amostra")]
  u[, g := fifelse(grupo == "amostra", mi_para_t(mi_entr), NA_integer_)]
  u[]
}

# Painel municipio x trimestre (spec$t_min a 2025T4) de usuarios novos, com zeros.
monta_painel <- function(u, novos, spec) {
  am <- u[grupo == "amostra", .(mun, g, mi_entr, ano_entr)]
  tt <- spec$t_min:T_MAX
  n  <- novos[mun %in% am$mun & t %in% tt,
              .(n_tot = .N, n_aps = sum(aps), n_out = sum(!aps)), by = .(mun, t)]
  p  <- n[CJ(mun = am$mun, t = tt), on = .(mun, t)]
  for (v in c("n_tot", "n_aps", "n_out")) set(p, which(is.na(p[[v]])), v, 0L)
  p  <- merge(p, am, by = "mun")
  p[, `:=`(y_tot = log1p(n_tot), y_aps = log1p(n_aps), y_out = log1p(n_out),
           D = as.integer(t >= g))]
  setorder(p, mun, t)
  p[]
}

# Checagem obrigatoria da amostra: para tudo se nao bater com o desenho.
checa_amostra <- function(u, spec) {
  ex <- spec$esperado
  n_grupo <- u[, .N, by = grupo]
  n_coort <- u[grupo == "amostra", .N, by = ano_entr][order(ano_entr)]
  cat("\n[", spec$rotulo, "]\n"); print(n_grupo); print(n_coort)
  obt <- setNames(n_grupo$N, n_grupo$grupo)
  ok  <- identical(unname(obt["amostra"]), ex$amostra) &&
         identical(n_coort$N, ex$coortes) &&
         identical(n_coort$ano_entr, spec$anos_entr) &&
         (is.null(ex$excl) || identical(unname(obt[names(ex$excl)]), unname(ex$excl)))
  if (!ok) stop("[", spec$rotulo, "] amostra nao bate com o desenho (esperado ",
                ex$amostra, " = ", paste(ex$coortes, collapse = "/"), "). Obtido: ",
                paste(names(obt), obt, collapse = "; "), " | coortes: ",
                paste(n_coort$ano_entr, n_coort$N, collapse = ", "))
  cat("Checagem da amostra OK:", ex$amostra, "municipios (",
      paste(ex$coortes, collapse = "/"), ")\n")
}

# --- 3. Estimacao: funcoes -----------------------------------------------------

DESF <- c(y_tot = "Total de novos", y_aps = "Novos via APS", y_out = "Novos fora da APS")

# Wald (qui-quadrado) de H0: leads = 0, dado vetor b de leads e sua vcov V.
wald_chi2 <- function(b, V) {
  W <- as.numeric(t(b) %*% solve(V) %*% b)
  c(W = W, gl = length(b), p = pchisq(W, df = length(b), lower.tail = FALSE))
}

# Leads do event study do CS. A vcov vem da funcao de influencia do did (confere
# com os EP do pacote). e = -1 e a referencia (zero). Dois testes:
#   todos os leads e so e = -4..-2 (o ultimo ano antes da entrada).
# O teste com todos os leads fica mal condicionado em amostras pequenas (leads
# distantes identificados por poucas coortes); por isso os dois sao reportados.
wald_leads <- function(es, e_min = -Inf) {
  inf  <- es$inf.function$dynamic.inf.func.e
  V    <- crossprod(inf) / nrow(inf)^2
  lead <- which(es$egt < -1 & es$egt >= e_min)
  lead <- lead[diag(V)[lead] > 0]
  wald_chi2(es$att.egt[lead], V[lead, lead, drop = FALSE])
}

# Callaway-Sant'Anna. Nao ha nunca-tratados na amostra: o did usa a ultima coorte
# como controle e descarta os periodos a partir dela. EP analitico pela funcao de
# influencia; como a unidade e o municipio, o EP ja e clusterizado por municipio.
roda_cs <- function(dat, y, gname = "g", es_min = NULL, es_max = NULL, antecip = 0L) {
  dat <- as.data.frame(dat)
  a <- att_gt(yname = y, tname = "t", idname = "mun", gname = gname, data = dat,
              control_group = "notyettreated", base_period = "universal",
              anticipation = antecip, bstrap = FALSE, cband = FALSE)
  s  <- aggte(a, type = "simple",  bstrap = FALSE, cband = FALSE, na.rm = TRUE)
  es <- aggte(a, type = "dynamic", bstrap = FALSE, cband = FALSE, na.rm = TRUE,
              min_e = if (is.null(es_min)) -Inf else es_min,
              max_e = if (is.null(es_max)) Inf else es_max)
  list(attgt = a, simple = s, es = es, wald = wald_leads(es),
       wald4 = wald_leads(es, e_min = -4), n_mun = length(unique(dat$mun)))
}

# Placebo de data: adocao 4 trimestres antes. O efeito placebo e a media do
# event study em e = 0..3, isto e, so trimestres antes da adocao verdadeira; os
# controles (nao-tratados-ainda pelo placebo) tambem nao foram tratados de fato.
# Coortes cujo placebo cai no 1o trimestre do painel (ou antes) nao tem periodo
# pre e saem; n_mun conta os municipios efetivamente usados.
roda_placebo <- function(painel, t_min, rotulo = "Placebo: adocao 4 trimestres antes (e = 0..3)") {
  painel <- copy(painel)[, g_pl := g - 4L]
  pl <- roda_cs(painel, "y_tot", gname = "g_pl", es_min = -Inf, es_max = 3)
  tab <- data.table(spec = rotulo, y = "y_tot", att = pl$es$overall.att,
                    se = pl$es$overall.se, n_mun = uniqueN(painel[g_pl > t_min, mun]),
                    wald_p = pl$wald[["p"]], wald4_p = pl$wald4[["p"]])
  tab[, p := 2 * pnorm(-abs(att / se))]
  list(cs = pl, tab = tab)
}

# Descritiva do primeiro estagio: parcela dos novos que entram pela APS nos 12
# meses a partir do mes de entrada, por municipio. Para quem entrou depois de
# jan/2025 a janela e cortada em dez/2025 (coluna meses_obs).
primeiro_estagio <- function(u, novos) {
  am <- u[grupo == "amostra", .(mun, mi_entr, ano_entr)]
  pe <- merge(novos[, .(mun, mi, aps)], am, by = "mun")[
          mi >= mi_entr & mi <= mi_entr + 11L,
          .(novos = .N, novos_aps = sum(aps)), by = .(mun, mi_entr, ano_entr)]
  pe <- merge(am, pe, by = c("mun", "mi_entr", "ano_entr"), all.x = TRUE)
  pe[is.na(novos), `:=`(novos = 0L, novos_aps = 0L)]
  pe[, `:=`(parcela_aps = novos_aps / novos, meses_obs = pmin(12L, 61L - mi_entr))]
  res <- pe[, .(mediana = median(parcela_aps, na.rm = TRUE),
                media = mean(parcela_aps, na.rm = TRUE),
                acima_20 = sum(parcela_aps > 0.20, na.rm = TRUE))]
  list(pe = pe, res = res)
}

# Tudo o que e comum as especificacoes: amostra (com checagem), painel, CS para os
# 3 desfechos, event study, placebo de -4 trimestres e primeiro estagio.
roda_spec <- function(spec, k = K_ENTR) {
  univ   <- monta_universo(d, k, spec)
  checa_amostra(univ, spec)
  painel <- monta_painel(univ, novos, spec)
  print(painel[, .N, by = .(coorte_t = g)][order(coorte_t)])

  cs <- lapply(names(DESF), function(y) roda_cs(painel, y))
  names(cs) <- names(DESF)
  for (y in names(DESF)) { cat("\n==", spec$rotulo, "|", DESF[[y]], "==\n"); print(summary(cs[[y]]$simple)) }

  cs_tab <- rbindlist(lapply(names(DESF), function(y) {
    r <- cs[[y]]
    data.table(y = y, att = r$simple$overall.att, se = r$simple$overall.se,
               p = 2 * pnorm(-abs(r$simple$overall.att / r$simple$overall.se)),
               n_mun = r$n_mun, wald_W = r$wald[["W"]], wald_gl = r$wald[["gl"]],
               wald_p = r$wald[["p"]], wald4_p = r$wald4[["p"]])
  }))
  print(cs_tab)

  es_tab <- rbindlist(lapply(names(DESF), function(y) {
    es <- cs[[y]]$es
    data.table(y = y, e = es$egt, att = es$att.egt, se = es$se.egt)
  }))
  es_tab[e == -1, se := 0]                       # referencia: zero por construcao
  es_tab[, `:=`(lo = att - 1.96 * se, hi = att + 1.96 * se)]

  pl     <- roda_placebo(painel, spec$t_min)
  pl_tab <- pl$tab
  pl     <- pl$cs
  print(pl_tab)

  pe <- primeiro_estagio(univ, novos)
  cat("\nPrimeiro estagio:\n"); print(pe$res)

  list(spec = spec, univ = univ, painel = painel, cs = cs, cs_tab = cs_tab,
       es_tab = es_tab, pl = pl, pl_tab = pl_tab, pe = pe$pe, pe_res = pe$res)
}

# --- 3. Estimacao: especificacoes ----------------------------------------------

res <- lapply(SPECS, roda_spec)
saveRDS(lapply(res, `[`, c("univ", "painel")), F_PAINEL)

# A partir daqui: TWFE, Sun-Abraham e robustez so na especificacao atual.
A      <- res$atual
univ   <- A$univ
painel <- A$painel
cs_tab <- A$cs_tab
pl_tab <- A$pl_tab

# 3.1 TWFE de referencia (EF de municipio e trimestre; EP cluster municipio)
twfe <- feols(c(y_tot, y_aps, y_out) ~ D | mun + t, cluster = ~ mun, data = painel)
etable(twfe)
twfe_tab <- rbindlist(lapply(seq_along(DESF), function(i) {
  ct <- coeftable(twfe[[i]])
  data.table(y = names(DESF)[i], att = ct["D", 1], se = ct["D", 2], p = ct["D", 4])
}))
cat("\nTWFE vs previa em R base (total +0,097 [0,060]; APS +0,505 [0,087]; fora +0,022 [0,059]):\n")
print(twfe_tab)

# 3.2 Poisson com Sun-Abraham em contagens: coorte de 2025 como controle e
# amostra cortada em 2024T4 (t <= 16).
# Obs.: em "via APS" quase nao ha usuarios antes da entrada (zero por
# construcao), o Poisson nao converge bem nos leads e o resultado nao e confiavel.
painel_sa <- painel[t <= 16L][, g_sa := fifelse(ano_entr == 2025L, 10000L, g)]
sa <- lapply(c(n_tot = "n_tot", n_aps = "n_aps", n_out = "n_out"), function(y)
  fepois(as.formula(paste(y, "~ sunab(g_sa, t) | mun + t")),
         cluster = ~ mun, data = painel_sa))

# fixest::wald() testa as interacoes coorte x periodo, nao os leads agregados.
# Aqui a agregacao por periodo relativo e refeita (pesos = obs. de cada coorte
# no periodo, como no fixest) para obter a vcov dos leads agregados. Confere com
# coef() e se() do fixest.
sa_agregado <- function(m, dat) {
  br <- coef(m, agg = FALSE); Vr <- vcov(m)
  pp <- strsplit(names(br), ":+")                  # "t::-3:cohort::9"
  ee <- as.integer(vapply(pp, `[`, "", 2))
  cc <- as.integer(vapply(pp, `[`, "", 4))
  dd <- copy(dat)[obs(m)][, rel := t - g_sa]
  w  <- dd[g_sa < 10000L, .N, by = .(g_sa, rel)][
          data.table(g_sa = cc, rel = ee), on = c("g_sa", "rel")]$N
  E  <- sort(unique(ee))
  A_ <- matrix(0, length(E), length(br))
  for (i in seq_along(E)) { j <- which(ee == E[i]); A_[i, j] <- w[j] / sum(w[j]) }
  b  <- drop(A_ %*% br); V <- A_ %*% Vr %*% t(A_)
  stopifnot(max(abs(b - coef(m))) < 1e-8, max(abs(sqrt(diag(V)) - se(m))) < 1e-8)
  list(b = b, V = V, e = E)
}
sa_wald <- function(m, dat, e_min = -Inf) {
  a <- sa_agregado(m, dat)
  l <- which(a$e < -1 & a$e >= e_min)
  wald_chi2(a$b[l], a$V[l, l, drop = FALSE])
}

sa_tab <- rbindlist(lapply(names(sa), function(y) {
  m  <- sa[[y]]
  ct <- coeftable(summary(m, agg = "ATT"))
  data.table(y = sub("^n_", "y_", y), att = ct["ATT", 1], se = ct["ATT", 2],
             p = ct["ATT", 4], n_mun = length(unique(painel_sa$mun[obs(m)])),
             wald_p = sa_wald(m, painel_sa)[["p"]],
             wald4_p = sa_wald(m, painel_sa, e_min = -4)[["p"]])
}))
cat("\nSun-Abraham (Poisson, coef. em log-pontos):\n"); print(sa_tab)

# --- 4. Robustez (especificacao atual) -----------------------------------------

# 4.1 Tratamento estrito: nos 12 meses apos a entrada, alguma dispensacao de APS
# sai de unidade nova (1a dispensacao da unidade no mes de entrada ou depois) ou
# com nome de atencao primaria (UBS/USF/CMS/Centro de Saude...).
RE_APS <- paste0("\\b(UBS|USF|CMS|UBSF|ESF|UAPS|UBASF)\\b|UNIDADE B[AÁ]SICA|",
                 "SA[UÚ]DE DA FAM[IÍ]LIA|CENTRO MUNICIPAL DE SA[UÚ]DE|",
                 "POSTO DE SA[UÚ]DE|CENTRO DE SA[UÚ]DE")
udm_ini <- d[, .(mi_ini_udm = min(mi)), by = codigo_udm]
x <- merge(d[aps == TRUE, .(mun, codigo_udm, nome_udm, mi)],
           univ[grupo == "amostra", .(mun, mi_entr)], by = "mun")
x <- merge(x[mi >= mi_entr & mi <= mi_entr + 11L], udm_ini, by = "codigo_udm")
x[, ok := mi_ini_udm >= mi_entr | grepl(RE_APS, toupper(nome_udm))]
mun_estrito <- x[, .(ok = any(ok)), by = mun][ok == TRUE, mun]
cat("\nMunicipios no tratamento estrito:", length(mun_estrito), "\n")

# 4.2 Regra de entrada com >= 5 dispensacoes de APS (sem checagem: a amostra muda)
univ5   <- monta_universo(d, 5L, SPECS$atual)
painel5 <- monta_painel(univ5, novos, SPECS$atual)
cat("Regra k = 5:", univ5[grupo == "amostra", .N], "municipios na amostra\n")

rob <- list(
  "Sem a coorte de 2025"             = roda_cs(painel[ano_entr < 2025L], "y_tot"),
  "Tratamento estrito"               = roda_cs(painel[mun %in% mun_estrito], "y_tot"),
  "Desfecho em nivel (n de novos)"   = roda_cs(painel, "n_tot"),
  "Entrada com >= 5 disp. de APS"    = roda_cs(painel5, "y_tot")
)
rob_tab <- rbindlist(lapply(names(rob), function(s) {
  r <- rob[[s]]
  data.table(spec = s, y = "y_tot", att = r$simple$overall.att,
             se = r$simple$overall.se, n_mun = r$n_mun, wald_p = r$wald[["p"]],
             wald4_p = r$wald4[["p"]])
}))
rob_tab[spec == "Desfecho em nivel (n de novos)", y := "n_tot"]
rob_tab[, p := 2 * pnorm(-abs(att / se))]

# --- 4b. Robustez da especificacao "inclui coorte 2022" ------------------------

B  <- res$inc2022
pB <- B$painel
fmt3 <- function(x) formatC(x, format = "f", digits = 3, decimal.mark = ",")
lead_txt <- function(es, ee = c(-6, -5)) {
  i <- match(ee, es$egt)
  paste0("e=", ee, ": ", fmt3(es$att.egt[i]), " (", fmt3(es$se.egt[i]), ")", collapse = "; ")
}

# (a) Sem 2021T1-2021T2 (segunda onda da COVID): painel a partir de 2021T3 (t = 3).
# No placebo, as coortes de 2022T1-T3 (placebo em t <= 3) ficam sem periodo pre.
T_COVID <- 3L
cs_sc <- roda_cs(pB[t >= T_COVID], "y_tot")
pl_sc <- roda_placebo(pB[t >= T_COVID], T_COVID,
                      rotulo = "[c/ 2022] Placebo -4 trim., sem 2021T1-T2")
vale_tab <- rbind(
  data.table(versao = "completo",        e = B$cs$y_tot$es$egt, att = B$cs$y_tot$es$att.egt, se = B$cs$y_tot$es$se.egt),
  data.table(versao = "sem 2021T1-T2",   e = cs_sc$es$egt,      att = cs_sc$es$att.egt,      se = cs_sc$es$se.egt))
cat("\nLeads e = -6/-5 (total, c/ 2022):\n"); print(vale_tab[e %in% c(-6, -5)])

# (b) Event study do total por ano de coorte (2022..2025). Agrega os ATT(g,t) do
# CS por e dentro de cada ano, com pesos = n de municipios de cada coorte g. EP
# pela funcao de influencia do did, tratando os pesos como fixos (o aggte do did
# acrescenta um termo pela estimacao dos pesos; aqui ele e omitido).
a_tot  <- B$cs$y_tot$attgt
tam_g  <- pB[t == min(t), .N, by = g]
agrega_gt <- function(a, j, w) {
  w   <- w / sum(w)
  ifc <- as.matrix(a$inffunc[, j, drop = FALSE]) %*% w
  c(att = sum(w * a$att[j]), se = sqrt(sum(ifc^2)) / nrow(a$inffunc))
}
# conferencia: para uma unica celula (g,t) o EP tem que bater com o do did
stopifnot(abs(agrega_gt(a_tot, 10L, 1)[["se"]] - a_tot$se[10]) < 1e-8)
# (a ultima coorte, 2025T4, nao tem ATT(g,t): o did a usa so como controle)
gt_tot <- merge(data.table(j = seq_along(a_tot$att), g = a_tot$group, t = a_tot$t)[
  , `:=`(e = t - g, ano = 2021L + (g - 1L) %/% 4L)], tam_g, by = "g")
es_coorte <- gt_tot[, as.list(agrega_gt(a_tot, j, N)), by = .(ano, e)][order(ano, e)]
es_coorte[e == -1, se := 0]
es_coorte[, `:=`(lo = att - 1.96 * se, hi = att + 1.96 * se)]
vale_coorte <- gt_tot[e %in% c(-6, -5), as.list(agrega_gt(a_tot, j, N)), by = ano][order(ano)]
vale_coorte[, `:=`(n_mun = tam_g[g %in% gt_tot[ano == .BY$ano, g], sum(N)],
                   nota = gt_tot[ano == .BY$ano & e %in% c(-6, -5),
                                 paste0("celulas (g,e): ", .N)]), by = ano]
cat("\nVale e = -6/-5 por ano de coorte:\n"); print(vale_coorte)

# (c) Antecipacao de 1 trimestre (anticipation = 1): periodo-base vira g - 2.
cs_ant <- lapply(setNames(names(DESF), names(DESF)), function(y) roda_cs(pB, y, antecip = 1L))

# (d) Efeito minimo detectavel do total (5%, poder 80%) e teto implicito do
# primeiro estagio. Teto: se todos os novos via APS fossem usuarios que nao
# existiriam sem a APS, o total subiria no maximo s/(1-s), isto e, -log(1-s) em
# log-pontos, com s = soma(novos_aps)/soma(novos) nos 12 meses apos a entrada.
se_tot   <- B$cs_tab[y == "y_tot", se]
mde_tot  <- (qnorm(0.975) + qnorm(0.80)) * se_tot
s_aps    <- B$pe[, sum(novos_aps) / sum(novos)]
teto_log <- -log(1 - s_aps)
cat(sprintf("\nMDE total = %.3f | parcela agregada APS = %.3f | teto = %.3f log-pontos\n",
            mde_tot, s_aps, teto_log))

# (e) HonestDiD, magnitudes relativas, no event study do total (janela e = -8..8,
# sem e = -1, que e a referencia). Alvo: media dos efeitos em e = 0..8.
es_t  <- B$cs$y_tot$es
V_t   <- crossprod(es_t$inf.function$dynamic.inf.func.e) / nrow(es_t$inf.function$dynamic.inf.func.e)^2
k_hd  <- which(es_t$egt >= -8 & es_t$egt <= 8 & es_t$egt != -1)
b_hd  <- es_t$att.egt[k_hd]; S_hd <- V_t[k_hd, k_hd]
npre  <- sum(es_t$egt[k_hd] < 0); npost <- sum(es_t$egt[k_hd] >= 0)
l_hd  <- rep(1 / npost, npost)
MBAR  <- c(0, 0.25, 0.5, 0.75, 1, 1.5, 2)
hd_rm <- HonestDiD::createSensitivityResults_relativeMagnitudes(
  betahat = b_hd, sigma = S_hd, numPrePeriods = npre, numPostPeriods = npost,
  Mbarvec = MBAR, l_vec = l_hd)
hd_or <- HonestDiD::constructOriginalCS(
  betahat = b_hd, sigma = S_hd, numPrePeriods = npre, numPostPeriods = npost, l_vec = l_hd)
hd_tab <- rbind(data.table(Mbar = NA_real_, lb = as.numeric(hd_or$lb), ub = as.numeric(hd_or$ub), metodo = "original"),
                data.table(Mbar = hd_rm$Mbar, lb = hd_rm$lb, ub = hd_rm$ub, metodo = "RM"))
print(hd_tab)
l_full <- c(rep(0, npre), l_hd)
att_hd <- sum(l_full * b_hd); se_hd <- sqrt(drop(t(l_full) %*% S_hd %*% l_full))

ic_txt <- function(m) { z <- hd_tab[metodo == "RM" & abs(Mbar - m) < 1e-9]
  paste0("Mbar=", m, ": [", fmt3(z$lb), "; ", fmt3(z$ub), "]") }
rob_b <- rbind(
  data.table(spec = "[c/ 2022] CS (referencia)", B$cs_tab[y == "y_tot", .(y, att, se, p, n_mun, wald_p, wald4_p)],
             nota = lead_txt(B$cs$y_tot$es)),
  data.table(spec = "[c/ 2022] Sem 2021T1-T2 (2a onda COVID)", y = "y_tot",
             att = cs_sc$simple$overall.att, se = cs_sc$simple$overall.se,
             p = 2 * pnorm(-abs(cs_sc$simple$overall.att / cs_sc$simple$overall.se)),
             n_mun = cs_sc$n_mun, wald_p = cs_sc$wald[["p"]], wald4_p = cs_sc$wald4[["p"]],
             nota = lead_txt(cs_sc$es)),
  B$pl_tab[, .(spec = "[c/ 2022] Placebo -4 trim. (referencia)", y, att, se, p, n_mun, wald_p, wald4_p, nota = "")],
  pl_sc$tab[, .(spec, y, att, se, p, n_mun, wald_p, wald4_p, nota = "")],
  rbindlist(lapply(names(cs_ant), function(y) { r <- cs_ant[[y]]
    data.table(spec = "[c/ 2022] Antecipacao = 1 trimestre", y = y,
               att = r$simple$overall.att, se = r$simple$overall.se,
               p = 2 * pnorm(-abs(r$simple$overall.att / r$simple$overall.se)),
               n_mun = r$n_mun, wald_p = r$wald[["p"]], wald4_p = r$wald4[["p"]],
               nota = "base g-2; leads testados: e <= -3 (e = -2 e a referencia)") })),
  vale_coorte[, .(spec = paste0("[c/ 2022] ES do total, coorte ", ano, ": media e=-6/-5"),
                  y = "y_tot", att, se, p = 2 * pnorm(-abs(att / se)), n_mun,
                  wald_p = NA_real_, wald4_p = NA_real_, nota)],
  data.table(spec = "[c/ 2022] Efeito minimo detectavel do total (5%, poder 80%)", y = "y_tot",
             att = mde_tot, se = NA_real_, p = NA_real_, n_mun = B$cs_tab[y == "y_tot", n_mun],
             wald_p = NA_real_, wald4_p = NA_real_, nota = paste0("2,80 x EP do CS (", fmt3(se_tot), ")")),
  data.table(spec = "[c/ 2022] Teto implicito do 1o estagio: -log(1-s)", y = "y_tot",
             att = teto_log, se = NA_real_, p = NA_real_, n_mun = nrow(B$pe),
             wald_p = NA_real_, wald4_p = NA_real_,
             nota = paste0("s = soma novos_aps / soma novos (12 meses) = ", fmt3(s_aps))),
  data.table(spec = "[c/ 2022] HonestDiD RM: media e=0..8 do total", y = "y_tot",
             att = att_hd, se = se_hd, p = 2 * pnorm(-abs(att_hd / se_hd)),
             n_mun = B$cs_tab[y == "y_tot", n_mun], wald_p = NA_real_, wald4_p = NA_real_,
             nota = paste(c(paste0("original: [", fmt3(as.numeric(hd_or$lb)), "; ", fmt3(as.numeric(hd_or$ub)), "]"),
                            ic_txt(0.5), ic_txt(1)), collapse = "; "))
)
print(rob_b)

# --- 5. Tabelas e figuras (salvar em OUTDIR) -----------------------------------

fmt <- function(x, k = 3) formatC(x, format = "f", digits = k, decimal.mark = ",")
estrelas <- function(p) fcase(p < 0.01, "***", p < 0.05, "**", p < 0.10, "*", default = "")

# 5.1 Tabela principal (especificacao atual): CS para os 3 desfechos
fwrite(cbind(cs_tab, desfecho = DESF[cs_tab$y]), file.path(OUTDIR, "q5_att_principal.csv"))
tab_princ <- data.frame(
  ` ` = c("ATT (CS)", "", "N de municipios", "p-valor Wald: todos os leads",
          "p-valor Wald: leads -4 a -2"),
  check.names = FALSE
)
for (i in seq_len(nrow(cs_tab))) {
  r <- cs_tab[i]
  tab_princ[[DESF[[r$y]]]] <- c(paste0(fmt(r$att), estrelas(r$p)), paste0("(", fmt(r$se), ")"),
                               as.character(r$n_mun), fmt(r$wald_p), fmt(r$wald4_p))
}
datasummary_df(tab_princ, output = file.path(OUTDIR, "q5_att_principal.tex"),
               title = "Efeito da entrada da PrEP na APS sobre usuarios novos (Callaway-Sant'Anna)",
               notes = c("Desfechos em log(1+n). Painel municipio x trimestre, 2022T1-2025T4.",
                         "Controles: nao-tratados-ainda; periodo-base universal. EP clusterizado por municipio entre parenteses.",
                         "* p<0,10; ** p<0,05; *** p<0,01."))

# 5.2 Tabela de robustez e falsificacao (especificacao atual)
rob_all <- rbind(
  data.table(spec = "CS principal", cs_tab[, .(y, att, se, p, n_mun, wald_p, wald4_p)]),
  data.table(spec = "TWFE (EF municipio e trimestre)", twfe_tab, n_mun = uniqueN(painel$mun), wald_p = NA_real_,
             wald4_p = NA_real_),
  data.table(spec = "Poisson Sun-Abraham (controle = coorte 2025; ate 2024T4)", sa_tab),
  pl_tab[, .(spec, y, att, se, p, n_mun, wald_p, wald4_p)],
  rob_tab[, .(spec, y, att, se, p, n_mun, wald_p, wald4_p)]
)
rob_all[, nota := ""]
rob_all <- rbind(rob_all, rob_b[, names(rob_all), with = FALSE])
rob_all[, desfecho := fcase(y == "y_tot", "Total (log)", y == "y_aps", "Via APS (log)",
                            y == "y_out", "Fora da APS (log)", y == "n_tot", "Total (nivel)")]
fwrite(rob_all, file.path(OUTDIR, "q5_robustez.csv"))
txt_na <- function(x, f) ifelse(is.na(x), "", f(x))
datasummary_df(
  data.frame(Especificacao = rob_all$spec, Desfecho = rob_all$desfecho,
             ATT = paste0(fmt(rob_all$att), txt_na(rob_all$p, estrelas)),
             EP = txt_na(rob_all$se, function(x) paste0("(", fmt(x), ")")), `N mun.` = rob_all$n_mun,
             `p Wald (todos os leads)` = txt_na(rob_all$wald_p, fmt),
             `p Wald (leads -4 a -2)` = txt_na(rob_all$wald4_p, fmt),
             Nota = rob_all$nota,
             check.names = FALSE),
  output = file.path(OUTDIR, "q5_robustez.tex"),
  title = "Robustez e falsificacao",
  notes = c("EP clusterizado por municipio. Sun-Abraham: Poisson em contagens, coeficientes em log-pontos.",
            "Sun-Abraham via APS: quase nao ha novos via APS antes da entrada; leads do Poisson instaveis, nao interpretar.",
            "Wald com todos os leads e mal condicionado em amostras pequenas (ex.: tratamento estrito).",
            "Placebo: media do event study em e = 0..3 com a adocao deslocada 4 trimestres para tras.",
            "[c/ 2022]: especificacao com painel 2021T1-2025T4 e coortes 2022-2025 (48 municipios).",
            "ES por coorte: EP com pesos tratados como fixos. MDE e teto: na coluna ATT, em log-pontos.",
            "HonestDiD: magnitudes relativas (Rambachan-Roth), IC robusto para a media dos efeitos em e = 0..8.",
            "* p<0,10; ** p<0,05; *** p<0,01."))

# Saidas auxiliares da robustez c/ 2022
fwrite(vale_tab,  file.path(OUTDIR, "q5_vale_covid_inc2022.csv"))
fwrite(es_coorte, file.path(OUTDIR, "q5_event_study_coortes_inc2022.csv"))
fwrite(hd_tab,    file.path(OUTDIR, "q5_honestdid_inc2022.csv"))
fig_coorte <- ggplot(es_coorte[e >= -8 & e <= 8], aes(x = e, y = att)) +
  geom_hline(yintercept = 0, linetype = "dashed", colour = "grey40") +
  geom_vline(xintercept = -0.5, linetype = "dotted", colour = "grey40") +
  annotate("rect", xmin = -6.5, xmax = -4.5, ymin = -Inf, ymax = Inf, alpha = 0.12) +
  geom_ribbon(aes(ymin = lo, ymax = hi), fill = "grey80") +
  geom_point() + geom_line() +
  facet_wrap(~ paste("Coorte", ano), nrow = 1) +
  labs(x = "Trimestres desde a entrada da PrEP na APS",
       y = "ATT em log(1 + novos), IC 95%",
       caption = "Especificacao c/ 2022. Faixa sombreada: e = -6 e -5.") +
  theme_minimal(base_size = 10)
print(fig_coorte)
ggsave(file.path(OUTDIR, "q5_event_study_coortes_inc2022.pdf"), fig_coorte, width = 10, height = 3.4)
ggsave(file.path(OUTDIR, "q5_event_study_coortes_inc2022.png"), fig_coorte, width = 10, height = 3.4, dpi = 300)

# 5.3 Comparacao lado a lado: atual (77) x inclui coorte 2022 (48)
comp <- rbindlist(lapply(res, function(r) rbind(
  r$cs_tab[, .(y, att, se, p, n_mun, wald4_p, wald_p)],
  r$pl_tab[, .(y = "placebo", att, se, p, n_mun, wald4_p, wald_p)]
)), idcol = "spec")
comp[, desfecho := fcase(y == "y_tot", "Total de novos", y == "y_aps", "Novos via APS",
                         y == "y_out", "Novos fora da APS",
                         y == "placebo", "Placebo -4 trim. (total)")]
fwrite(comp, file.path(OUTDIR, "q5_comparacao_specs.csv"))
tab_comp <- data.frame(Desfecho = comp[spec == "atual", desfecho], check.names = FALSE)
for (s in names(SPECS)) {
  z  <- comp[spec == s]
  lb <- if (s == "atual") "atual" else "c/ 2022"
  tab_comp[[paste("ATT", lb)]]    <- paste0(fmt(z$att), estrelas(z$p))
  tab_comp[[paste("EP", lb)]]     <- paste0("(", fmt(z$se), ")")
  tab_comp[[paste("N", lb)]]      <- as.character(z$n_mun)
  tab_comp[[paste("p Wald", lb)]] <- fmt(z$wald4_p)
}
datasummary_df(
  tab_comp, output = file.path(OUTDIR, "q5_comparacao_specs.tex"),
  title = "Callaway-Sant'Anna: especificacao atual x inclui coorte 2022",
  notes = c("Atual: painel 2022T1-2025T4, dispensacao antes de 2023, entrada na APS em 2023-2025 (77 municipios).",
            "C/ 2022: painel 2021T1-2025T4, dispensacao antes de 2021, entrada na APS em 2022-2025 (48 municipios).",
            "Desfechos em log(1+n). p Wald: leads e = -4 a -2 conjuntamente nulos. EP clusterizado por municipio.",
            "Placebo: adocao deslocada 4 trimestres para tras; media do event study em e = 0..3; N = municipios usados.",
            "* p<0,10; ** p<0,05; *** p<0,01."))

# 5.4 Event study (CS) e primeiro estagio, para cada especificacao
for (r in res) {
  sf <- r$spec$sufixo
  fwrite(r$es_tab, file.path(OUTDIR, paste0("q5_event_study", sf, ".csv")))
  fig_es <- ggplot(r$es_tab[y %in% c("y_tot", "y_aps") & e >= -8 & e <= 8][, painel := DESF[y]],
                   aes(x = e, y = att)) +
    geom_hline(yintercept = 0, linetype = "dashed", colour = "grey40") +
    geom_vline(xintercept = -0.5, linetype = "dotted", colour = "grey40") +
    geom_ribbon(aes(ymin = lo, ymax = hi), fill = "grey80") +
    geom_point() + geom_line() +
    facet_wrap(~ factor(painel, levels = DESF[c("y_tot", "y_aps")]), scales = "free_y") +
    labs(x = "Trimestres desde a entrada da PrEP na APS",
         y = "ATT em log(1 + novos), IC 95%") +
    theme_minimal(base_size = 11)
  print(fig_es)
  ggsave(file.path(OUTDIR, paste0("q5_event_study", sf, ".pdf")), fig_es, width = 8, height = 3.6)
  ggsave(file.path(OUTDIR, paste0("q5_event_study", sf, ".png")), fig_es, width = 8, height = 3.6, dpi = 300)

  fwrite(r$pe, file.path(OUTDIR, paste0("q5_primeiro_estagio", sf, ".csv")))
  fig_pe <- ggplot(r$pe[!is.na(parcela_aps)], aes(x = parcela_aps)) +
    geom_histogram(binwidth = 0.05, boundary = 0, fill = "grey55", colour = "white") +
    geom_vline(xintercept = r$pe_res$mediana, linetype = "dashed") +
    scale_x_continuous(labels = function(x) paste0(100 * x, "%")) +
    labs(x = "Parcela dos usuarios novos que entram pela APS (12 meses apos a entrada)",
         y = "Municipios",
         caption = sprintf("Mediana %s%%; media %s%%; %d municipios acima de 20%%.",
                           fmt(100 * r$pe_res$mediana, 1), fmt(100 * r$pe_res$media, 1),
                           r$pe_res$acima_20)) +
    theme_minimal(base_size = 11)
  print(fig_pe)
  ggsave(file.path(OUTDIR, paste0("q5_primeiro_estagio", sf, ".pdf")), fig_pe, width = 7, height = 4)
  ggsave(file.path(OUTDIR, paste0("q5_primeiro_estagio", sf, ".png")), fig_pe, width = 7, height = 4, dpi = 300)
}

# 5.5 Versoes dos pacotes
writeLines(capture.output(sessionInfo()), file.path(OUTDIR, "q5_sessioninfo.txt"))
