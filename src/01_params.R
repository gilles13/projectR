# 01_params
# ------------------------------------------------------------------------------

setwd("~/Documents/wip/insee/rp")

params = list(
              dir_out = "output",
              dir_out_img = "output/img",
              dir_out_docs = "output/docs",
              dir_in = "input",
              dir_templates = "input/templates",
              dir_assets = "input/assets",
              dir_data = "~/data/insee",
              dir_geo = "~/data/ign",
              region = "93"
)

dir.create(params$dir_out, recursive = T, showWarnings = F)
dir.create(params$dir_out_img, recursive = T, showWarnings = F)
dir.create(params$dir_out_docs, recursive = T, showWarnings = F)
dir.create(params$dir_in, recursive = T, showWarnings = F)
dir.create(params$dir_assets, recursive = T, showWarnings = F)

milrp = "2021"
milmigres = "2023"
migresmeta = "https://www.insee.fr/fr/statistiques/8998241"
rmesserie = "https://www.insee.fr/fr/metadonnees/source/serie/s1321"
rmesoperation = "https://www.insee.fr/fr/metadonnees/source/operation/s2150/presentation"
