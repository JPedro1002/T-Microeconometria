# =============================================================================
# 4_q4_mais_medicos.R
# Objetivo: Q4 - Event study TWFE e Callaway-Sant'Anna (Mais Médicos)
# Autores:  João Lopes e João Guilherme Dias
# Data:     06/12/2026
# Inputs:   input/q4_tabnet/*.html, input/q4_censo_2010.json,
#           input/q4_estimativas_ibge.json, input/q4_adesao_mattos_mazetto.dta,
#           input/q4_pmm_serie_historica.csv.zip
# Outputs:  tmp/q4_base.csv, output/q4_event_study.pdf,
#           output/q4_twfe.tex, output/q4_comparacao.tex
# =============================================================================
# Rodar a partir do _master.R (caminhos INPDIR, TMPDIR, OUTDIR definidos lá).

set.seed(20261203)

# --- 1. Leitura dos dados ------------------------------------------------------

anos_q4 <- 2010:2018
ufs_q4 <- strsplit("ac al am ap ba ce df es go ma mg ms mt pa pb pe pi pr rj rn ro rr rs sc se sp to", " ")[[1]]
arquivos_sia <- file.path(INPDIR, "q4_tabnet", paste0(ufs_q4, ".html"))
stopifnot("Coloque as 27 tabulações estaduais em input/q4_tabnet/" =
            all(file.exists(arquivos_sia)))

ler_sia_q4 <- function(arquivo) {
  linhas <- read_lines(arquivo, locale = locale(encoding = "Latin1"))
  cabecalho <- grep('^"Munic&iacute;pio";', linhas)
  fim <- grep('^"Total";', linhas)
  stopifnot("Verifique o formato e os filtros da tabulação do SIA" =
              length(cabecalho) == 1L && length(fim) == 1L && fim > cabecalho &&
              any(str_detect(linhas, fixed("Qtd.aprovada por Ano atendimento"))) &&
              any(str_detect(linhas, fixed("Aten&ccedil;&atilde;o B&aacute;sica"))))
  tabulacao <- read_delim(I(paste(linhas[cabecalho:(fim - 1L)], collapse = "\n")),
                          delim = ";", col_types = cols(.default = "c"))
  names(tabulacao)[1] <- "municipio"
  tabulacao |>
    mutate(cod6 = str_extract(municipio, "^\\d{6}(?= )")) |>
    filter(!is.na(cod6)) |>
    select(cod6, all_of(as.character(anos_q4))) |>
    pivot_longer(-cod6, names_to = "ano", values_to = "quantidade_aprovada") |>
    mutate(ano = as.integer(ano),
           quantidade_aprovada = parse_double(if_else(quantidade_aprovada == "-", "0",
                                                      quantidade_aprovada)))
}

sia_q4 <- map(arquivos_sia, ler_sia_q4) |> list_rbind()

ler_sidra_q4 <- function(arquivo) {
  dados <- jsonlite::fromJSON(file.path(INPDIR, arquivo))
  as_tibble(dados[-1L, ]) |>
    transmute(id_municipio = D1C, ano = as.integer(D3C),
              populacao = as.integer(na_if(V, "...")))
}

pop_q4 <- bind_rows(ler_sidra_q4("q4_censo_2010.json"),
                    ler_sidra_q4("q4_estimativas_ibge.json")) |>
  filter(ano %in% anos_q4)
formal_q4 <- haven::read_dta(file.path(INPDIR, "q4_adesao_mattos_mazetto.dta"),
                             col_select = c(cod_mun7, mes_adesao))

campos_pmm <- c("ibge", "dt_referencia", "prof_crm_brasil_pmmb",
                "prof_inter_pmmb", "prof_cooperados_pmmb")
historico_q4 <- read_delim(file.path(INPDIR, "q4_pmm_serie_historica.csv.zip"), delim = ";",
                           col_select = all_of(campos_pmm),
                           col_types = cols(ibge = col_character(),
                                            dt_referencia = col_date("%d/%m/%Y"),
                                            .default = col_integer()))
stop_for_problems(historico_q4)

# --- 2. Limpeza ----------------------------------------------------------------

# O SIA usa o código IBGE sem o dígito verificador.
stopifnot("Chave município-ano única nas duas fontes" =
            !anyDuplicated(sia_q4[c("cod6", "ano")]) &&
            !anyDuplicated(pop_q4[c("id_municipio", "ano")]),
          "Produção do SIA válida" =
            all(is.finite(sia_q4$quantidade_aprovada) & sia_q4$quantidade_aprovada >= 0))
codigos_q4 <- pop_q4 |>
  distinct(id_municipio) |>
  mutate(cod6 = substr(id_municipio, 1, 6))
stopifnot("Prefixos IBGE sem ambiguidade" =
            all(str_detect(codigos_q4$id_municipio, "^\\d{7}$")) && !anyDuplicated(codigos_q4$cod6))

# As datas formais disponíveis ajudam a excluir adesões sem médico registrado.
# A série do Ministério define o início operacional nas três coortes.
adesao_q4 <- formal_q4 |>
  distinct(cod_mun7, mes_adesao) |>
  filter(str_detect(mes_adesao, "/\\d{2}$")) |>
  transmute(id_municipio = as.character(cod_mun7),
            ano_adesao = 2000L + as.integer(str_extract(mes_adesao, "\\d{2}$"))) |>
  summarise(ano_adesao = min(ano_adesao), .by = id_municipio)

# Usar somente os perfis PMMB. O identificador de DSEI tem menos de seis dígitos.
presenca_q4 <- historico_q4 |>
  filter(str_detect(ibge, "^\\d{6,7}$")) |>
  mutate(cod6 = substr(ibge, 1, 6),
         ano = lubridate::year(dt_referencia),
         com_medico = if_any(all_of(campos_pmm[-(1:2)]), ~ .x > 0L)) |>
  inner_join(codigos_q4, by = "cod6", relationship = "many-to-one") |>
  summarise(
    ano_primeiro_medico = if (any(com_medico, na.rm = TRUE)) min(ano[which(com_medico)]) else NA_integer_,
    observado = any(ano %in% 2013:2018 & !is.na(com_medico)),
    .by = id_municipio
  )

# Identificar os controles pela ausência de adesão e de médico no histórico.
grupos_q4 <- codigos_q4 |>
  left_join(adesao_q4, by = "id_municipio", relationship = "one-to-one") |>
  left_join(presenca_q4, by = "id_municipio", relationship = "one-to-one") |>
  mutate(g = case_when(
    ano_primeiro_medico %in% 2013:2015 ~ ano_primeiro_medico,
    is.na(ano_adesao) & observado & is.na(ano_primeiro_medico) ~ 0L
  ))

# Manter o mesmo painel balanceado nos dois estimadores.
base_q4 <- pop_q4 |>
  inner_join(grupos_q4, by = "id_municipio", relationship = "many-to-one") |>
  left_join(sia_q4, by = c("cod6", "ano"), relationship = "one-to-one") |>
  filter(!is.na(g), is.finite(populacao), populacao > 0, !is.na(quantidade_aprovada)) |>
  filter(n() == length(anos_q4), .by = id_municipio) |>
  mutate(id_mun = as.integer(id_municipio),
         atend = 1000 * quantidade_aprovada / populacao,
         # Usar a categoria de referência em todas as linhas dos controles,
         # para mantê-los na regressão com dummies de tempo relativo.
         ano_rel = if_else(g == 0L, -1L, ano - g)) |>
  select(id_municipio, id_mun, ano, quantidade_aprovada, populacao, atend,
         g, ano_rel, ano_adesao, ano_primeiro_medico) |>
  arrange(id_mun, ano)
stopifnot("O painel precisa conter controles e as três coortes" =
            setequal(unique(base_q4$g), c(0L, 2013:2015)))
glimpse(base_q4)
print(base_q4 |> distinct(id_municipio, g) |> count(g, name = "municipios"))
write_csv(base_q4, file.path(TMPDIR, "q4_base.csv"))

# --- 3. Estimação --------------------------------------------------------------

# Item 1: efeitos fixos de município e ano, com EP clusterizados por município.
ev_q4 <- fixest::feols(atend ~ i(ano_rel, ref = -1) | id_mun + ano,
                       cluster = ~id_mun, data = base_q4)
pre_twfe_q4 <- fixest::wald(ev_q4, keep = "^ano_rel::-[2-9][0-9]*$", print = FALSE)

# Item 2: controles nunca tratados e período-base g - 1 também no pré.
cs_q4 <- did::att_gt(yname = "atend", tname = "ano", idname = "id_mun", gname = "g",
                     control_group = "nevertreated", base_period = "universal",
                     clustervars = "id_mun", bstrap = TRUE, biters = 1000,
                     cband = TRUE, data = base_q4)
es_q4 <- did::aggte(cs_q4, type = "dynamic")
summary(es_q4)

# --- 4. Tabelas e figuras (salvar em OUTDIR) ------------------------------------

ic_twfe_q4 <- confint(ev_q4)
din_twfe_q4 <- tibble(
  ano_rel = as.integer(sub("^ano_rel::", "", names(coef(ev_q4)))),
  efeito = unname(coef(ev_q4)), erro_padrao = unname(fixest::se(ev_q4)),
  inferior = ic_twfe_q4[, 1], superior = ic_twfe_q4[, 2]
) |>
  add_row(ano_rel = -1L, efeito = 0, inferior = 0, superior = 0)

din_cs_q4 <- tibble(
  ano_rel = es_q4$egt, efeito = es_q4$att.egt,
  inferior = if_else(ano_rel == -1L, 0, efeito - es_q4$crit.val.egt * es_q4$se.egt),
  superior = if_else(ano_rel == -1L, 0, efeito + es_q4$crit.val.egt * es_q4$se.egt)
)

rotulos_q4 <- c("TWFE (IC pontuais de 95%)", "Callaway-Sant'Anna (banda simultânea de 95%)")
grafico_q4 <- bind_rows(din_twfe_q4, din_cs_q4,
                        .id = "metodo") |>
  mutate(metodo = factor(metodo, levels = c("1", "2"), labels = rotulos_q4)) |>
  ggplot(aes(ano_rel, efeito)) +
  geom_hline(yintercept = 0, colour = "grey55") +
  geom_vline(xintercept = -0.5, linetype = "dashed", colour = "grey55") +
  geom_pointrange(aes(ymin = inferior, ymax = superior), colour = "#176183", linewidth = 0.4) +
  facet_wrap(~metodo, ncol = 1) +
  scale_x_continuous(breaks = sort(unique(base_q4$ano_rel))) +
  labs(x = "Anos em relação ao primeiro médico registrado",
       y = "Procedimentos aprovados por mil habitantes") +
  theme_minimal(base_size = 11)
ggsave(file.path(OUTDIR, "q4_event_study.pdf"), grafico_q4,
       width = 7, height = 6)

# Item 1: detalhar a inferência do TWFE, inclusive o teste conjunto dos leads.
tabela_twfe_q4 <- din_twfe_q4 |>
  arrange(ano_rel) |>
  transmute(
    `Ano relativo` = as.character(ano_rel),
    Coeficiente = sprintf("%.1f", efeito),
    `Erro-padrão` = if_else(ano_rel == -1L, "—", sprintf("%.1f", erro_padrao)),
    `IC pontual de 95%` = if_else(ano_rel == -1L, "—", sprintf("[%.1f, %.1f]", inferior, superior))
  )
modelsummary::datasummary_df(
  tabela_twfe_q4, title = "Estudo de evento TWFE",
  notes = c(paste("Procedimentos por mil habitantes. Efeitos fixos de município e de ano.",
                  "Erros-padrão agrupados por município. Ano -1 é a referência."),
            sprintf("Teste conjunto dos coeficientes anteriores ao ano -1. F(%d, %d) = %.2f, p = %.3f.",
                    pre_twfe_q4[["df1"]], pre_twfe_q4[["df2"]],
                    pre_twfe_q4[["stat"]], pre_twfe_q4[["p"]])),
  output = file.path(OUTDIR, "q4_twfe.tex")
)

# Item 2: comparar as estimativas e reportar a banda simultânea do ATT dinâmico.
tabela_q4 <- din_cs_q4 |>
  full_join(select(din_twfe_q4, ano_rel, twfe = efeito),
            by = "ano_rel", relationship = "one-to-one") |>
  arrange(ano_rel) |>
  transmute(
    `Ano relativo` = as.character(ano_rel),
    TWFE = sprintf("%.1f", twfe),
    `Callaway-Sant'Anna` = sprintf("%.1f", efeito),
    `Banda simultânea de 95%` = if_else(ano_rel == -1L, "—", sprintf("[%.1f, %.1f]", inferior, superior))
  )
ic_att_q4 <- es_q4$overall.att + c(-1, 1) * qnorm(0.975) * es_q4$overall.se
modelsummary::datasummary_df(
  tabela_q4, title = "Mais Médicos e produção ambulatorial da atenção básica",
  notes = c("Procedimentos por mil habitantes. O ano -1 é a referência. A banda corresponde ao ATT dinâmico.",
            sprintf("ATT agregado de Callaway-Sant'Anna %.1f (IC pontual de 95%% [%.1f, %.1f]).",
                    es_q4$overall.att, ic_att_q4[1], ic_att_q4[2]),
            sprintf("Testes conjuntos do pré-tratamento. TWFE p = %.3f e Callaway-Sant'Anna p = %.3f.",
                    pre_twfe_q4[["p"]], cs_q4$Wpval)),
  output = file.path(OUTDIR, "q4_comparacao.tex")
)
