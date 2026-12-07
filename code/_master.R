# =============================================================================
# Master, Microeconometria (Graduacao) 2026.2
# Autores: Joao Lopes e João Guilherme Dias
# Roda todo o trabalho, na ordem. Abrir o projeto pelo microeconometria.Rproj.
# =============================================================================

if (!require("pacman")) install.packages("pacman")

# tidyverse por ultimo, para dplyr vencer os conflitos de nomes
pacman::p_load(here, haven, modelsummary, fixest, car, pwr, marginaleffects,
               survival, MatchIt, cobalt, DoubleML, mlr3, mlr3learners, ranger,
               did, HonestDiD, data.table, jsonlite, censobr, arrow, tidyverse)

set.seed(20261203)

# Caminhos relativos a raiz do projeto (funciona no computador dos dois)
ROOT   <- here::here()
INPDIR <- file.path(ROOT, "input")
OUTDIR <- file.path(ROOT, "output")
TMPDIR <- file.path(ROOT, "tmp")
CODDIR <- file.path(ROOT, "code")

source(file.path(CODDIR, "1_q1_progresa.R"))
source(file.path(CODDIR, "2_q2_rais.R"))
source(file.path(CODDIR, "3_q3_matching_dml.R"))
source(file.path(CODDIR, "4_q4_mais_medicos.R"))
source(file.path(CODDIR, "5_q5_mini_artigo.R"))
