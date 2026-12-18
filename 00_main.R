# 00_main
# ------------------------------------------------------------------------------

library("dplyr")
library("duckdb")
library("ggplot2")
library("sf")
library("tidyr")
library("flextable")
library("htmltools")

options(digits = 2)
options(scipen = 999)
options(pillar.sigfig = 3)
options(pillar.max_dec_width = 30)

pathProject = "~/Documents/wip/insee/etude"

source(file = file.path(pathProject, "./src/00_functions.R"), encoding = "UTF-8")
source(file = file.path(pathProject, "./src/01_params.R"), encoding = "UTF-8")
source(file = file.path(pathProject, "./src/02_meta.R"), encoding = "UTF-8")
source(file = file.path(pathProject, "./src/03_imports.R"), encoding = "UTF-8")
source(file = file.path(pathProject, "./src/04_connect.R"), encoding = "UTF-8")
source(file = file.path(pathProject, "./src/05_compute_pind21.R"), encoding = "UTF-8")
source(file = file.path(pathProject, "./src/05_compute_plog21.R"), encoding = "UTF-8")
source(file = file.path(pathProject, "./src/06_tabs_RP21.R"), encoding = "UTF-8")
source(file = file.path(pathProject, "./src/06_tabs_BTS23.R"), encoding = "UTF-8")
source(file = file.path(pathProject, "./src/06_tabs_EEC25.R"), encoding = "UTF-8")
source(file = file.path(pathProject, "./src/07_plots_RP21.R"), encoding = "UTF-8")
source(file = file.path(pathProject, "./src/07_plots_BTS23.R"), encoding = "UTF-8")
source(file = file.path(pathProject, "./src/07_plots_EEC25.R"), encoding = "UTF-8")
source(file = file.path(pathProject, "./src/07_plots_mig_res.R"), encoding = "UTF-8")

# GENERATE OUTPUT

## XLSX
source(file = file.path(pathProject, "./src/08_gen_xlsx.R"), encoding = "UTF-8")
## DASHBOARD
source(file = file.path(pathProject, "./src/08_gen_dash.R"), encoding = "UTF-8")
## PDF
source(file = file.path(pathProject, "./src/08_gen_pdf.R"), encoding = "UTF-8")
## DIAPO
source(file = file.path(pathProject, "./src/08_gen_diapo.R"), encoding = "UTF-8")

# GITHUB DEPLOY
dir.create("docs", showWarnings = FALSE)
file.copy("output/docs/index.html", "docs/index.html", overwrite = TRUE)
file.copy("output/docs/lib", "docs", recursive = TRUE, overwrite = TRUE)
file.create("docs/.nojekyll")   # évite le traitement Jekyll
