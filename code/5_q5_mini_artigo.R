# =============================================================================
# 5_q5_mini_artigo.R
# Objetivo: Q5 - Mini-artigo: terceiro filho e estabilidade conjugal
#           (IV com sexo dos dois primeiros filhos, Censo 2010)
# Autores:  Joao Lopes e João Guilherme Dias
# Data:     06/12/2026
# Inputs:   input/censobr/ (Censo 2010, amostra, pessoas; baixado pelo censobr)
# Outputs:  tmp/q5_base.rds; output/q5_*.tex, output/q5_*.pdf
# =============================================================================
# Rodar a partir do _master.R (caminhos INPDIR, TMPDIR, OUTDIR definidos la).
# Pacotes usados aqui: censobr, arrow, data.table, fixest, tidyverse.

set.seed(20261203)
# Silencia os avisos do fixest (ex.: "raca9 removida por colinearidade": a
# categoria 9 = ignorada some porque e rara; nao afeta as estimativas).
setFixest_notes(FALSE)

# --- 1. Leitura dos dados ------------------------------------------------------
# O censobr baixa o arquivo de pessoas da amostra do Censo 2010 (20,6 milhoes
# de linhas) uma unica vez e guarda em input/censobr/. O arquivo e lido de
# forma "preguicosa" (arrow): filtramos e escolhemos colunas ANTES de trazer
# para a memoria. O domicilio e identificado por (code_state, V0300).
#
# Variaveis do questionario da amostra usadas:
#   V0502 relacao com o responsavel: 1 responsavel; 2 conjuge de sexo
#         diferente; 3 conjuge do mesmo sexo; 4 filho do responsavel e do
#         conjuge; 5 filho so do responsavel; 6 enteado (filho so do conjuge)
#   V0601 sexo (1 homem, 2 mulher)      V6036 idade em anos
#   V0606 cor/raca                       V0010 peso amostral
#   V0637 vive com conjuge/companheiro (1 sim; 2 nao, mas ja viveu; 3 nunca)
#   V0640 estado civil (1 casada; 2 separada; 3 divorciada; 4 viuva; 5 solteira)

censobr::set_censobr_cache_dir(file.path(INPDIR, "censobr"))
pop <- censobr::read_population(year = 2010, as_data_frame = FALSE,
                                showProgress = FALSE)

# (a) Candidatas a mae: mulheres de 21 a 35 anos que sao responsaveis (1) ou
#     conjuges de sexo diferente (2). So nesses dois papeis conseguimos ligar
#     a mulher aos filhos pelo codigo de parentesco.
maes <- pop |>
  filter(V0601 == 2, V0502 %in% c(1, 2), V6036 >= 21, V6036 <= 35) |>
  select(code_state, code_muni, V0300, V0010, papel = V0502, idade_mae = V6036,
         raca = V0606, V0637, V0640,
         # Fecundidade (perguntas da mulher; codigos inferidos pelas
         # identidades V6633 = V6631 + V6632 e V6643 = V6641 + V6642):
         nv_total = V6633,                     # filhos nascidos vivos
         vivos_h = V6641, vivos_m = V6642) |>  # filhos vivos hoje, H e M
  collect() |>
  as.data.table()

# (b) Filhos no domicilio: codigos 4, 5 e 6, menores de 18 anos.
filhos <- pop |>
  filter(V0502 %in% c(4, 5, 6), V6036 < 18) |>
  select(code_state, V0300, parentesco = V0502, sexo = V0601, idade = V6036) |>
  collect() |>
  as.data.table()

# (c) Presenca de conjuge no domicilio (para chefia monoparental) e casais do
#     mesmo sexo (excluidos: nao da para saber de qual mulher e o filho).
conjuges <- pop |>
  filter(V0502 %in% c(2, 3)) |>
  group_by(code_state, V0300) |>
  summarise(tem_conjuge = TRUE, mesmo_sexo_casal = any(V0502 == 3)) |>
  collect() |>
  as.data.table()

rm(pop); gc()

# --- 2. Limpeza ----------------------------------------------------------------
# Liga cada mae aos SEUS filhos:
#   mae responsavel -> filhos com codigo 4 (do casal) ou 5 (so dela)
#   mae conjuge     -> filhos com codigo 4 (do casal) ou 6 (enteado do
#                      responsavel = filho so dela)
maes <- merge(maes, conjuges, by = c("code_state", "V0300"), all.x = TRUE)
maes[is.na(tem_conjuge), `:=`(tem_conjuge = FALSE, mesmo_sexo_casal = FALSE)]
maes <- maes[mesmo_sexo_casal == FALSE]
maes[, id_mae := .I]

fm <- merge(maes[, .(id_mae, code_state, V0300, papel)], filhos,
            by = c("code_state", "V0300"), allow.cartesian = TRUE)
fm <- fm[(papel == 1 & parentesco %in% c(4, 5)) |
         (papel == 2 & parentesco %in% c(4, 6))]

# Ordena os filhos do mais velho para o mais novo (empate: ordem arbitraria,
# o que so afeta gemeos no 1o parto e nao muda a composicao por sexo).
setorder(fm, id_mae, -idade)
fm[, ordem := seq_len(.N), by = id_mae]
kids <- fm[, .(n_filhos = .N,
               idade1 = idade[1], idade2 = idade[2], idade3 = idade[3],
               sexo1 = sexo[1], sexo2 = sexo[2],
               n_meninos_dom = sum(sexo == 1), n_meninas_dom = sum(sexo == 2),
               # filhos que nao sao do casal atual (codigos 5 e 6)
               n_outra_relacao = sum(parentesco != 4)),
           by = id_mae]

base <- merge(maes, kids, by = "id_mae")
n_passo <- c(maes_21_35 = nrow(maes), com_filho = nrow(base))

# Filtros da amostra (cada um explicado):
# (i) pelo menos 2 filhos no domicilio: o instrumento e o sexo dos 2 primeiros.
base <- base[n_filhos >= 2]
n_passo["dois_mais_filhos"] <- nrow(base)
# (ii) filho mais velho com menos de 18 anos ja garantido em (b): filhos mais
#      velhos tendem a sair de casa, e entao o "1o filho" observado seria o
#      errado. Por isso a mae tem no maximo 35 anos.
# (iii) idade da mae ao 1o filho >= 15: descarta ligacoes mae-filho
#       implausiveis (erro de declaracao ou de parentesco).
base[, idade_1filho := idade_mae - idade1]
base <- base[idade_1filho >= 15]
n_passo["idade_1filho_15"] <- nrow(base)
# (iv) exclui gemeos no 2o parto (2o e 3o filhos com a mesma idade): nesses
#      casos o 3o filho nao depende da composicao por sexo, e sim do parto.
base <- base[!(n_filhos >= 3 & idade2 == idade3)]
n_passo["sem_gemeos_2o_parto"] <- nrow(base)

# Variaveis do desenho
base[, `:=`(
  tres_mais    = as.integer(n_filhos >= 3),          # endogena
  menino1      = as.integer(sexo1 == 1),             # controle (sexo do 1o)
  dois_meninos = as.integer(sexo1 == 1 & sexo2 == 1),# instrumento 1
  duas_meninas = as.integer(sexo1 == 2 & sexo2 == 2),# instrumento 2
  # Outcomes
  # sem_conjuge: a mae nao vive com conjuge/companheiro.
  sem_conjuge  = as.integer(V0637 != 1),
  # separada_divorciada: ja viveu em uniao, nao vive mais, e nao e viuva
  # (captura dissolucao de uniao formal ou consensual).
  separada_divorciada = as.integer(V0637 == 2 & V0640 != 4),
  # nunca_uniao: nunca viveu com conjuge/companheiro e e solteira.
  # (chefe_monoparental foi descartado: nesta amostra e identico a
  # sem_conjuge, pois toda mae sem conjuge e responsavel pelo domicilio.)
  nunca_uniao  = as.integer(V0637 == 3 & V0640 == 5),
  raca = factor(raca),
  uf   = factor(code_state),
  peso = V0010
)]
base[, mesmo_sexo := dois_meninos + duas_meninas]

# Variaveis para a robustez (Resposta ao parecerista, secao 5):
base[, `:=`(
  # todos os filhos nascidos vivos estao no domicilio (filtro de Angrist e
  # Evans 1998): elimina erro na ordem dos filhos e a selecao pela guarda
  todos_em_casa   = as.integer(nv_total == n_filhos),
  # algum filho vivo fora do domicilio, no total e por sexo
  filho_fora      = as.integer(vivos_h + vivos_m > n_filhos),
  menino_fora     = as.integer(vivos_h > n_meninos_dom),
  menina_fora     = as.integer(vivos_m > n_meninas_dom),
  # familia recomposta: mae com conjuge e algum filho de outra relacao
  recomposta      = as.integer(tem_conjuge & n_outra_relacao > 0)
)]

base <- base[, .(id_mae, uf, code_muni, peso, papel, idade_mae, idade_1filho, raca,
                 n_filhos, menino1, dois_meninos, duas_meninas, mesmo_sexo,
                 tres_mais, sem_conjuge, separada_divorciada, nunca_uniao,
                 todos_em_casa, filho_fora, menino_fora, menina_fora,
                 recomposta)]
saveRDS(base, file.path(TMPDIR, "q5_base.rds"))

# (v) AMOSTRA PRINCIPAL (decisao do grupo apos o /brutal-reviewer): so maes
#     cujos filhos nascidos vivos moram TODOS no domicilio (filtro de Angrist
#     e Evans 1998). Sem isso, o sexo dos filhos presentes depende de quem
#     foi morar fora (p. ex., com o pai apos a separacao), o que liga a
#     entrada na amostra ao instrumento e ao outcome. A amostra completa
#     (base_full) vai para a tabela de robustez e para o teste de selecao.
base_full <- base
base <- base[todos_em_casa == 1]
n_passo["todos_filhos_em_casa"] <- nrow(base)

# Diagnostico rapido
cat("\nQ5 - tamanho da amostra a cada filtro:\n"); print(n_passo)
cat("\nQ5 - medias (sem peso):\n")
print(round(base[, lapply(.SD, mean),
                 .SDcols = c("tres_mais", "dois_meninos", "duas_meninas",
                             "sem_conjuge", "separada_divorciada",
                             "nunca_uniao")], 3))

# Primeiro estagio preliminar (a versao final vai para a secao 3)
fs_prelim <- feols(tres_mais ~ dois_meninos + duas_meninas + menino1 +
                     idade_mae + idade_1filho + raca | uf,
                   data = base, weights = ~peso, vcov = "hetero")
print(summary(fs_prelim, keep = c("dois_meninos", "duas_meninas", "menino1")))
cat("\nF conjunto dos dois instrumentos:\n")
wald(fs_prelim, keep = "^dois_meninos$|^duas_meninas$")

rm(maes, filhos, conjuges, fm, kids); gc()

# --- 3. Estimacao --------------------------------------------------------------
# Para cada outcome Y, quatro regressoes, todas com os mesmos controles
# (sexo do 1o filho, idade da mae, idade ao 1o filho, raca), efeito fixo de
# UF, peso amostral e erros robustos a heterocedasticidade:
#   MQO:              Y ~ tres_mais                     (associacao, viesada)
#   1o estagio:       tres_mais ~ dois_meninos + duas_meninas
#   Forma reduzida:   Y ~ dois_meninos + duas_meninas
#   2SLS:             Y ~ tres_mais instrumentado: tres especificacoes (a),
#                     (b), (c), descritas abaixo; (a) e a principal
# O coeficiente 2SLS e um LATE: efeito do 3o filho para as "compliers",
# maes que tiveram o 3o filho porque os dois primeiros eram do mesmo sexo.
# Com dois instrumentos para uma endogena, o modelo e sobreidentificado e da
# para testar se os dois instrumentos implicam o mesmo efeito (ligado a Dahl
# e Moretti: preferencia por meninos violaria a exclusao). O Sargan do
# fixest nao funciona com peso amostral (a estatistica sai negativa) e
# supoe homocedasticidade. Usamos a versao robusta equivalente: 2SLS so com
# dois_meninos como instrumento e duas_meninas como controle; sob a
# restricao de exclusao, o coeficiente de duas_meninas e zero.

outcomes  <- c(sem_conjuge = "Sem cônjuge",
               separada_divorciada = "Separada ou divorciada",
               nunca_uniao = "Nunca viveu em união")
controles <- "menino1 + idade_mae + idade_1filho + raca"

f_ctrl <- function(lhs, rhs, iv = NULL, ctrl = controles) {
  as.formula(paste(lhs, "~", rhs, "+", ctrl, "| uf", iv))
}
est <- function(fml) feols(fml, data = base, weights = ~peso, vcov = "hetero")

m_fs  <- est(f_ctrl("tres_mais", "dois_meninos + duas_meninas"))
m_ols <- lapply(names(outcomes), \(y) est(f_ctrl(y, "tres_mais")))
m_rf  <- lapply(names(outcomes), \(y) est(f_ctrl(y, "dois_meninos + duas_meninas")))
# Tres especificacoes 2SLS para cada outcome:
#   (a) PRINCIPAL: so dois_meninos como instrumento, com duas_meninas como
#       controle. Junto com o controle menino1, a variacao usada vem so das
#       familias cujo 1o filho e menino: MM contra MF. Exige apenas que
#       dois_meninos satisfaca a exclusao.
#   (b) so duas_meninas como instrumento, com dois_meninos como controle:
#       compara FF contra FM (familias cujo 1o filho e menina). Suspeita:
#       Dahl e Moretti mostram que ter filhas afeta a uniao diretamente.
#   (c) os dois instrumentos juntos (sobreidentificado).
m_iv_a <- lapply(names(outcomes), \(y)
  est(f_ctrl(y, "duas_meninas", "| tres_mais ~ dois_meninos")))
m_iv_b <- lapply(names(outcomes), \(y)
  est(f_ctrl(y, "dois_meninos", "| tres_mais ~ duas_meninas")))
m_iv_c <- lapply(names(outcomes), \(y)
  est(f_ctrl(y, "1", "| tres_mais ~ dois_meninos + duas_meninas")))
names(m_ols) <- names(m_rf) <- names(m_iv_a) <- names(m_iv_b) <-
  names(m_iv_c) <- names(outcomes)

# Estatisticas de diagnostico do IV
# F robusto do 1o estagio (igual para os tres outcomes: mesmo 1o estagio)
f_1est <- sapply(list(a = m_iv_a, b = m_iv_b, c = m_iv_c),
                 \(m) fitstat(m[[1]], "ivwald1")[[1]]$stat)
# Teste de sobreidentificacao robusto da especificacao (c): em (a), o
# coeficiente do controle duas_meninas e zero sob a restricao de exclusao.
p_overid <- sapply(m_iv_a, \(m) pvalue(m)[["duas_meninas"]])
media_y  <- sapply(names(outcomes), \(y) weighted.mean(base[[y]], base$peso))

cat("\nQ5 - F robusto do 1o estagio (a, b, c):", round(f_1est, 1), "\n")
cat("Q5 - p-valor do teste de sobreidentificacao (robusto):\n")
print(round(p_overid, 3))
print(etable(c(m_ols, m_iv_a, m_iv_b, m_iv_c), keep = "tres_mais", se.below = TRUE))

# --- 4. Tabelas e figuras (salvar em OUTDIR) -----------------------------------
# Todas as tabelas sao escritas a mao em booktabs (tabular "nu"; o
# \begin{table}, o titulo e as notas ficam no main.tex do artigo).
# Padrao brasileiro nas tabelas: virgula decimal e ponto de milhar. Os numeros
# sao formatados com sprintf/format (ponto decimal, virgula de milhar) e
# convertidos aqui, na hora de gravar. "0.3pt" (espessura do \midrule) fica.
virgula <- function(l) {
  l <- gsub("(\\d),(\\d{3})", "\\1@MIL@\\2", l, perl = TRUE)
  l <- gsub("(\\d)\\.(\\d)(?!\\d*pt)", "\\1,\\2", l, perl = TRUE)
  gsub("@MIL@", ".", l, fixed = TRUE)
}
estrelas <-function(p) fcase(p < 0.01, "***", p < 0.05, "**", p < 0.10, "*",
                              default = "")
celula <- function(m, termo) {
  c(sprintf("%.4f%s", coef(m)[[termo]], estrelas(pvalue(m)[[termo]])),
    sprintf("(%.4f)", se(m)[[termo]]))
}

# Tabela 1: primeiro estagio (col. 1) e formas reduzidas (col. 2-4), com os
# mesmos regressores.
tab_fs <- c(list(tres_mais = m_fs), m_rf)
fs_lin <- c("\\begin{tabular}{lcccc}", "\\toprule",
            " & (1) & (2) & (3) & (4) \\\\",
            paste(" & Três filhos ou mais &", paste(outcomes, collapse = " & "), "\\\\"),
            "\\midrule")
rot_fs <- c(dois_meninos = "Dois meninos", duas_meninas = "Duas meninas",
            menino1 = "1º filho menino")
for (v in names(rot_fs)) {
  cs <- sapply(tab_fs, \(m) celula(m, v))
  fs_lin <- c(fs_lin, paste(rot_fs[[v]], "&", paste(cs[1, ], collapse = " & "), "\\\\"),
              paste("&", paste(cs[2, ], collapse = " & "), "\\\\"))
}
fs_lin <- c(fs_lin, "\\midrule",
  paste("Média da dep. &", paste(sprintf("%.3f", c(weighted.mean(base$tres_mais, base$peso),
                                                   media_y)), collapse = " & "), "\\\\"),
  "Controles e EF de UF & Sim & Sim & Sim & Sim \\\\",
  paste("Observações & \\multicolumn{4}{c}{", format(nobs(m_fs), big.mark = ","), "} \\\\"),
  "\\bottomrule", "\\end{tabular}")
writeLines(virgula(fs_lin), file.path(OUTDIR, "q5_primeiro_estagio.tex"))

# Tabela 2 (principal): um painel por outcome; colunas MQO e 2SLS (a), (b),
# (c).
linhas <- c("\\begin{tabular}{lcccc}", "\\toprule",
            " & (1) & (2) & (3) & (4) \\\\",
            " & MQO & 2SLS & 2SLS & 2SLS \\\\",
            "Instrumento & --- & Dois meninos & Duas meninas & Ambos \\\\",
            "\\midrule")
for (i in seq_along(outcomes)) {
  y  <- names(outcomes)[i]
  cs <- cbind(celula(m_ols[[y]], "tres_mais"), celula(m_iv_a[[y]], "fit_tres_mais"),
              celula(m_iv_b[[y]], "fit_tres_mais"), celula(m_iv_c[[y]], "fit_tres_mais"))
  linhas <- c(linhas,
    sprintf("\\multicolumn{5}{l}{\\textit{Painel %s: %s}} \\\\", LETTERS[i], outcomes[y]),
    paste("Três filhos ou mais &", paste(cs[1, ], collapse = " & "), "\\\\"),
    paste("&", paste(cs[2, ], collapse = " & "), "\\\\"),
    sprintf("p-valor sobreidentificação & & & & %.3f \\\\", p_overid[[y]]),
    sprintf("Média da dep. & \\multicolumn{4}{c}{%.3f} \\\\", media_y[[y]]),
    if (i < length(outcomes)) "\\midrule[0.3pt]" else NULL)
}
linhas <- c(linhas, "\\midrule",
  sprintf("F robusto do 1º estágio & & %.1f & %.1f & %.1f \\\\",
          f_1est[["a"]], f_1est[["b"]], f_1est[["c"]]),
  "Controles e EF de UF & Sim & Sim & Sim & Sim \\\\",
  sprintf("Observações & \\multicolumn{4}{c}{%s} \\\\",
          format(nrow(base), big.mark = ",")),
  "\\bottomrule", "\\end{tabular}")
writeLines(virgula(linhas), file.path(OUTDIR, "q5_resultados.tex"), useBytes = FALSE)

# Tabela 3 (falsificacao): balanceamento de caracteristicas predeterminadas.
# Se o sexo dos filhos e "como se aleatorio", os grupos comparados pelo
# instrumento devem ser parecidos em tudo que foi determinado antes do 2o
# filho. Medias com peso; diferenca testada por MQO com erro robusto; ao
# final, F conjunto do instrumento regredido em todas as caracteristicas
# (como no balanceamento da Q1).
#   - texto: MM contra MF (familias com 1o filho menino), o contraste da
#     especificacao principal;
#   - apendice: mesmo sexo contra sexo misto (instrumento de Angrist e Evans).
base[, `:=`(branca = as.integer(raca == "1"), preta = as.integer(raca == "2"),
            parda  = as.integer(raca == "4"))]
base_full[, `:=`(branca = as.integer(raca == "1"), preta = as.integer(raca == "2"),
                 parda  = as.integer(raca == "4"))]
vars_bal <- c(idade_mae = "Idade da mãe", idade_1filho = "Idade da mãe ao 1º filho",
              branca = "Branca", preta = "Preta", parda = "Parda")

balanceamento <- function(dados, inst) {
  tab <- rbindlist(lapply(names(vars_bal), \(v) {
    m <- feols(as.formula(paste(v, "~", inst)), data = dados,
               weights = ~peso, vcov = "hetero")
    data.table(var = vars_bal[[v]],
               m0 = weighted.mean(dados[get(inst) == 0][[v]], dados[get(inst) == 0]$peso),
               m1 = weighted.mean(dados[get(inst) == 1][[v]], dados[get(inst) == 1]$peso),
               dif = coef(m)[[inst]], ep = se(m)[[inst]], p = pvalue(m)[[inst]])
  }))
  f <- wald(feols(as.formula(paste(inst, "~", paste(names(vars_bal), collapse = " + "))),
                  data = dados, weights = ~peso, vcov = "hetero"), print = FALSE)
  list(tab = tab, f = f, n0 = sum(dados[[inst]] == 0), n1 = sum(dados[[inst]] == 1))
}
bal_tex <- function(b, rot0, rot1, arquivo) {
  l <- c("\\begin{tabular}{lccccc}", "\\toprule",
         sprintf(" & %s & %s & Diferença & EP & p-valor \\\\", rot0, rot1), "\\midrule")
  for (j in seq_len(nrow(b$tab))) {
    r <- b$tab[j]
    l <- c(l, sprintf("%s & %.3f & %.3f & %.4f & (%.4f) & %.3f \\\\",
                      r$var, r$m0, r$m1, r$dif, r$ep, r$p))
  }
  l <- c(l, "\\midrule",
         sprintf("F conjunto & \\multicolumn{3}{c}{%.2f} & & %.3f \\\\", b$f$stat, b$f$p),
         sprintf("Observações & %s & %s & & & \\\\",
                 format(b$n0, big.mark = ","), format(b$n1, big.mark = ",")),
         "\\bottomrule", "\\end{tabular}")
  writeLines(virgula(l), file.path(OUTDIR, arquivo))
}
bal_mm  <- balanceamento(base[menino1 == 1], "dois_meninos")
bal_ff  <- balanceamento(base[menino1 == 0], "duas_meninas")
bal_ms  <- balanceamento(base, "mesmo_sexo")
for (b in list(list("MM x MF", bal_mm), list("FF x FM", bal_ff),
               list("mesmo sexo x misto", bal_ms))) {
  cat("\nQ5 - balanceamento", b[[1]], ":\n"); print(b[[2]]$tab, digits = 3)
  cat("F conjunto:", round(b[[2]]$f$stat, 2), " p =", round(b[[2]]$f$p, 3), "\n")
}
bal_tex(bal_mm, "MF", "MM", "q5_balanceamento.tex")
bal_tex(bal_ms, "Sexo misto", "Mesmo sexo", "q5_balanceamento_apendice.tex")

# Figura: proporcao de tres_mais e de sem_conjuge por composicao dos dois
# primeiros filhos (M = menino, F = menina), com IC de 95% (com peso, EP
# robusto). Mostra o 1o estagio (MM e FF acima de MF e FM) e a forma
# reduzida lado a lado.
base[, composicao := factor(fcase(
  dois_meninos == 1, "MM", duas_meninas == 1, "FF",
  menino1 == 1, "MF", default = "FM"), levels = c("MF", "FM", "MM", "FF"))]
fig_vars <- c("Três filhos ou mais" = "tres_mais", "Sem cônjuge" = "sem_conjuge")
fig_dt <- rbindlist(lapply(fig_vars, \(y) {
    m <- feols(as.formula(paste(y, "~ 0 + composicao")), data = base,
               weights = ~peso, vcov = "hetero")
    data.table(composicao = sub("composicao", "", names(coef(m))),
               media = coef(m), ep = se(m))
  }), idcol = "outcome")
fig_dt[, composicao := factor(composicao, levels = c("MF", "FM", "MM", "FF"))]
fig_dt[, outcome := factor(outcome, levels = names(fig_vars))]
fig_dt[, tipo := fifelse(composicao %in% c("MM", "FF"), "Mesmo sexo", "Sexo misto")]

g <- ggplot(fig_dt, aes(composicao, media, shape = tipo)) +
  geom_pointrange(aes(ymin = media - 1.96 * ep, ymax = media + 1.96 * ep)) +
  facet_wrap(~ outcome, scales = "free_y") +
  scale_y_continuous(labels = scales::label_percent(accuracy = 0.1,
                                                    decimal.mark = ",")) +
  labs(title = NULL, x = "Sexo dos dois primeiros filhos (M = menino, F = menina)",
       y = "Proporção", shape = NULL) +
  theme_minimal(base_family = "serif", base_size = 14) +
  theme(legend.position = "bottom",
        strip.text = element_text(size = 15, face = "bold"),
        axis.text = element_text(size = 13),
        axis.title = element_text(size = 14),
        legend.text = element_text(size = 13))
ggsave(file.path(OUTDIR, "q5_composicao.pdf"), g, width = 7, height = 3.5)

# --- 5. Robustez: Resposta ao parecerista --------------------------------------
# Responde as 3 criticas principais do /brutal-reviewer (quality_reports/
# 2026-12-06_brutal-reviewer_strategy.md).

# (5.1) Critica 1 -- selecao pela guarda dos filhos. Teste direto: o sexo dos
# dois primeiros filhos preve ter algum filho vivo fora do domicilio? Se
# preve, a entrada na amostra depende do instrumento.
# A 4a coluna (todos os filhos em casa) e o criterio de entrada na amostra
# principal: se o instrumento o preve, a amostra principal e selecionada por
# uma variavel afetada pelo instrumento (critica do Revisor 2).
dep_sel <- c(filho_fora = "Algum filho fora", menino_fora = "Menino fora",
             menina_fora = "Menina fora", todos_em_casa = "Todos em casa")
#   Roda na AMOSTRA COMPLETA (base_full): na amostra principal, por
#   construcao, ninguem tem filho fora de casa.
est_em <- function(fml, dados) feols(fml, data = dados, weights = ~peso,
                                     vcov = "hetero")
m_sel <- lapply(names(dep_sel), \(y)
  est_em(f_ctrl(y, "dois_meninos + duas_meninas"), base_full))
names(m_sel) <- names(dep_sel)
cat("\nQ5 - teste de selecao (filho vivo fora do domicilio, amostra completa):\n")
print(etable(m_sel, keep = c("dois_meninos", "duas_meninas"), se.below = TRUE))
# Leitura (c) da estrategia: maes sem conjuge tem mais menino fora de casa?
cat("\nQ5 - filho fora de casa por situacao conjugal (media com peso):\n")
print(base_full[, .(menino_fora = weighted.mean(menino_fora, peso, na.rm = TRUE),
                    menina_fora = weighted.mean(menina_fora, peso, na.rm = TRUE),
                    N = .N), by = sem_conjuge])

# (5.2) Reestima as especificacoes (a) e (b) em variacoes:
#   - Principal: todos os filhos nascidos vivos moram com a mae (Angrist e
#     Evans 1998).
#   - Amostra completa: a amostra antiga, sem esse filtro.
#   - Sem familia recomposta: tira maes com conjuge e filho de outra relacao
#     (critica 2). Para maes sem conjuge nao da para saber o pai dos filhos.
#   - Sem controle de idade ao 1o filho: amostra principal, tirando o unico
#     controle desbalanceado entre MM e MF (critica 4).
#   - Erro-padrao por municipio: amostra principal, erros agrupados por
#     municipio (o Censo sorteia domicilios dentro de areas geograficas;
#     critica 7). O coeficiente e o mesmo do painel A; so o EP muda.
ctrl_sem_idade1 <- "menino1 + idade_mae + raca"
amostras <- list(
  "Principal: todos os filhos em casa" = list(d = base, ctrl = controles, vc = "hetero"),
  "Amostra completa"                    = list(d = base_full, ctrl = controles, vc = "hetero"),
  "Sem família recomposta"              = list(d = base[recomposta == 0], ctrl = controles, vc = "hetero"),
  "Principal sem controle de idade ao 1º filho" = list(d = base, ctrl = ctrl_sem_idade1, vc = "hetero"),
  "Principal com erro-padrão por município"     = list(d = base, ctrl = controles, vc = ~code_muni))
rob <- rbindlist(lapply(names(amostras), \(a) {
  d <- amostras[[a]]$d; ct <- amostras[[a]]$ctrl; vc <- amostras[[a]]$vc
  rbindlist(lapply(names(outcomes), \(y) {
    ma <- feols(f_ctrl(y, "duas_meninas", "| tres_mais ~ dois_meninos", ct),
                data = d, weights = ~peso, vcov = vc)
    mb <- feols(f_ctrl(y, "dois_meninos", "| tres_mais ~ duas_meninas", ct),
                data = d, weights = ~peso, vcov = vc)
    data.table(amostra = a, outcome = y,
               b_a = coef(ma)[["fit_tres_mais"]], se_a = se(ma)[["fit_tres_mais"]],
               p_a = pvalue(ma)[["fit_tres_mais"]],
               b_b = coef(mb)[["fit_tres_mais"]], se_b = se(mb)[["fit_tres_mais"]],
               p_b = pvalue(mb)[["fit_tres_mais"]],
               p_overid = pvalue(ma)[["duas_meninas"]],
               f_a = fitstat(ma, "ivwald1")[[1]]$stat, n = nobs(ma))
  }))
}))
cat("\nQ5 - robustez (2SLS (a) dois meninos e (b) duas meninas):\n")
print(rob, digits = 3)

# (5.3) Critica 3 -- testes multiplos: Holm nos p-valores dos tres outcomes
# da especificacao principal (amostra principal).
p_holm <- p.adjust(rob[amostra == names(amostras)[1], p_a], method = "holm")
names(p_holm) <- names(outcomes)
cat("\nQ5 - p-valores de Holm, especificacao principal:\n"); print(round(p_holm, 3))

# Tabela de robustez: painel por amostra; colunas = 2SLS (a) e (b) por outcome.
cel <- function(b, s, p) c(sprintf("%.4f%s", b, estrelas(p)), sprintf("(%.4f)", s))
lin <- c("\\begin{tabular}{lcccccc}", "\\toprule",
         paste(" &", paste(sprintf("\\multicolumn{2}{c}{%s}", outcomes),
                           collapse = " & "), "\\\\"),
         "\\cmidrule(lr){2-3}\\cmidrule(lr){4-5}\\cmidrule(lr){6-7}",
         "Instrumento & MM & FF & MM & FF & MM & FF \\\\", "\\midrule")
for (k in seq_along(amostras)) {
  a  <- names(amostras)[k]; r <- rob[amostra == a]
  cs <- do.call(cbind, lapply(seq_len(nrow(r)), \(j)
    cbind(cel(r$b_a[j], r$se_a[j], r$p_a[j]), cel(r$b_b[j], r$se_b[j], r$p_b[j]))))
  lin <- c(lin,
    sprintf("\\multicolumn{7}{l}{\\textit{Painel %s: %s (N = %s)}} \\\\",
            LETTERS[k], a, format(r$n[1], big.mark = ",")),
    paste("Três filhos ou mais &", paste(cs[1, ], collapse = " & "), "\\\\"),
    paste("&", paste(cs[2, ], collapse = " & "), "\\\\"),
    paste("p-valor sobreidentificação &",
          paste(sprintf("\\multicolumn{2}{c}{%.3f}", r$p_overid), collapse = " & "),
          "\\\\"),
    if (k < length(amostras)) "\\midrule[0.3pt]" else NULL)
}
lin <- c(lin, "\\bottomrule", "\\end{tabular}")
writeLines(virgula(lin), file.path(OUTDIR, "q5_robustez.tex"))

# Tabela do teste de selecao
sel_lin <- c("\\begin{tabular}{lcccc}", "\\toprule",
             paste(" &", paste(dep_sel, collapse = " & "), "\\\\"), "\\midrule")
for (v in c("dois_meninos", "duas_meninas")) {
  cs <- sapply(m_sel, \(m) cel(coef(m)[[v]], se(m)[[v]], pvalue(m)[[v]]))
  sel_lin <- c(sel_lin,
    paste(c(dois_meninos = "Dois meninos", duas_meninas = "Duas meninas")[[v]], "&",
          paste(cs[1, ], collapse = " & "), "\\\\"),
    paste("&", paste(cs[2, ], collapse = " & "), "\\\\"))
}
media_sel <- sapply(names(dep_sel), \(y) weighted.mean(base_full[[y]], base_full$peso, na.rm = TRUE))
sel_lin <- c(sel_lin, "\\midrule",
  paste("Média da dep. &", paste(sprintf("%.3f", media_sel), collapse = " & "), "\\\\"),
  paste("Observações &", paste(format(sapply(m_sel, nobs), big.mark = ","),
                               collapse = " & "), "\\\\"),
  "\\bottomrule", "\\end{tabular}")
writeLines(virgula(sel_lin), file.path(OUTDIR, "q5_selecao.tex"))

