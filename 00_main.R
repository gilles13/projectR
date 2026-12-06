# 00_main
# ------------------------------------------------------------------------------

library("dplyr")
library("duckdb")
library("ggplot2")
library("sf")
library("tidyr")

pathProject = "~/Documents/wip/insee/rp"

source(file = file.path(pathProject, "./src/01_params.R"), encoding = "UTF-8")
source(file = file.path(pathProject, "./src/02_imports.R"), encoding = "UTF-8")
source(file = file.path(pathProject, "./src/03_functions.R"), encoding = "UTF-8")
source(file = file.path(pathProject, "./src/04_connect.R"), encoding = "UTF-8")
source(file = file.path(pathProject, "./src/05_compute_pind21.R"), encoding = "UTF-8")
source(file = file.path(pathProject, "./src/05_compute_plog21.R"), encoding = "UTF-8")
source(file = file.path(pathProject, "./src/06_tabs.R"), encoding = "UTF-8")
source(file = file.path(pathProject, "./src/07_plots.R"), encoding = "UTF-8")
source(file = file.path(pathProject, "./src/07_plots_mig_res.R"), encoding = "UTF-8")

# GENERATE OUTPUT

## XLSX
source(file = file.path(pathProject, "./src/08_gen_xlsx.R"), encoding = "UTF-8")
## DASHBOARD
source(file = file.path(pathProject, "./src/08_gen_dash.R"), encoding = "UTF-8")
## PDF
source(file = file.path(pathProject, "./src/08_gen_pdf.R"), encoding = "UTF-8")
