# 01_params
# ------------------------------------------------------------------------------

setwd("~/Documents/wip/insee/etude")

params = list(
              dir = "/home/gilles/Documents/wip/insee/etude",
              dir_out = "output",
              dir_out_img = "output/img",
              dir_out_docs = "output/docs",
              dir_in = "input",
              dir_templates = "input/templates",
              dir_assets = "input/assets",
              dir_data = "~/data/insee",
              dir_geo = "~/data/ign",
              region = "84"
)

dir.create(params$dir_out, recursive = T, showWarnings = F)
dir.create(params$dir_out_img, recursive = T, showWarnings = F)
dir.create(params$dir_out_docs, recursive = T, showWarnings = F)
dir.create(params$dir_in, recursive = T, showWarnings = F)
dir.create(params$dir_assets, recursive = T, showWarnings = F)

equipeproj =
    read.table(
  text = "
min;dir;fonc;nom;prenom;tel;mail
21;dir1;ce;nom;prenom;01.02.03.04.05;prenom.nom@dir1.fr
21;dir1;cp;smith;adam;01.02.03.04.06;adam.smith@dir1.fr
21;dir1;cd;ixe;agent;01.02.03.04.07;agent.ixe@dir1.fr
21;dir1;rc;delynx;oeil;01.02.03.04.08;oeil.delynx@dir1.fr
21;dir1;dr;boss;big;01.02.03.04.09;big.boss@dir1.fr
70;dir3;cd;do;john;01.02.03.04.00;john.do@dir3.fr
",
  header = TRUE,
  sep = ";",
  dec = ".",
  quote = "",
  comment.char = "",
  encoding = "UTF-8",
  stringsAsFactors = FALSE,
  check.names = FALSE,
  colClasses = "character",
  strip.white = TRUE,
  fill = FALSE,
  na.strings = character(0)
)
