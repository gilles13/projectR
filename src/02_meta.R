# 02_meta
# ------------------------------------------------------------------------------

# INFO SYS

sysinfo = data.frame(
  variable = names(Sys.info()),
  valeur = unname(Sys.info())
)

s = sessionInfo()

sessioninfo = data.frame(
  variable = c("r", "plateform", "system", "locale"),
  valeur = c(
    s$R.version$version.string,
    s$platform,
    s$running,
    s$locale
  )
)

sysall = rbind(sysinfo, sessioninfo)

systimeISO = format(Sys.time(), "%Y-%m-%d %H:%M:%S")
systimeFR = format(Sys.time(), "%d %B %Y, %H:%M:%S")

# pkgs = c(s$otherPkgs, s$loadedOnly)
# packages = data.frame(
#   package = names(pkgs),
#   version = unname(sapply(pkgs, function(x) x$Version))
# )

# --------------------------------------

# CODE

fichiers = list.files(params$current, full.names = T, recursive = T)
fichiersR = fichiers[grepl("\\.(R|Rmd)$", fichiers)]
nblignes = sapply(fichiersR, function(f) length(readLines(f, warn = FALSE)))

tabarchcode = data.frame(
  dossier = fichiersR,
  lignes  = nblignes,
  row.names = NULL
)

nblignesAll = sum(tabarchcode$lignes)

# arbo = system2("tree", args = c("-L2", params$dir), stdout = TRUE)
# Écriture dans un fichier : une ligne par élément, quelle que soit la largeur
# writeLines(arbo, file.path(params$dir, "output/arbo.txt"))

# --------------------------------------

# INSEE SOURCES

# RMES
rmesserieRP = "https://www.insee.fr/fr/metadonnees/source/serie/s1321"
rmesserieBTS = "https://www.insee.fr/fr/metadonnees/source/serie/s1998"
rmesserieEEC = "https://www.insee.fr/fr/metadonnees/source/serie/s1223"
rmesoperationRP21 = "https://www.insee.fr/fr/metadonnees/source/operation/s2150/presentation"
rmesoperationBTS23 = "https://www.insee.fr/fr/metadonnees/source/operation/s2219/presentation"
rmesoperationEEC25 = "https://www.insee.fr/fr/metadonnees/source/operation/s2227/presentation"

# RP DETAIL
url_rp_detail = "https://www.insee.fr/fr/recherche/recherche-statistiques?q=recensement&taille=20&debut=0&geo=ICQ-1&collection=4"

# RP INDIVIDUS
url_parquet_rpind21 = "https://www.insee.fr/fr/statistiques/8268848"
url_parquet_rpind22 = "https://www.insee.fr/fr/statistiques/8647104"
url_parquet_rpind23 = "https://www.insee.fr/fr/statistiques/9075625"
url_fichier_rpind23 = "https://www.insee.fr/fr/statistiques/fichier/9075625/RP2023_indcvi.parquet"
url_fichier_rpind22 = "https://www.insee.fr/fr/statistiques/fichier/8647104/RP2022_indcvi.parquet"
url_fichier_rpind21 = "https://www.insee.fr/fr/statistiques/fichier/8268848/RP2021_indcvi.parquet"
url_fichiers_ind = 
    list("2023" = url_fichier_rpind23,
         "2022" = url_fichier_rpind22,
         "2021" = url_fichier_rpind21)

# RP LOG
url_doc_rplog = "https://www.insee.fr/fr/information/2383228"

url_fichier_rplog23 = "https://www.insee.fr/fr/statistiques/fichier/9070285/RP2023_logemt.parquet"
url_fichier_rplog22 = "https://www.insee.fr/fr/statistiques/fichier/8647099/RP2022_logemt.parquet"
url_fichier_rplog21 = "https://www.insee.fr/fr/statistiques/fichier/8268903/RP2021_logemt.parquet"
url_fichiers_log = 
    list("2023" = url_fichier_rplog23,
         "2022" = url_fichier_rplog22,
         "2021" = url_fichier_rplog21)

# MIG RES
migresmeta = "https://www.insee.fr/fr/statistiques/8998241"

# BTS
url_bts23 = "https://www.insee.fr/fr/statistiques/8730395"
url_dico_bts23_pdf = "https://www.insee.fr/fr/statistiques/fichier/8730395/Descriptif%20des%20variables%20des%20fichiers%20de%20diffusion%20super-anonymises_2023.pdf"
url_fichier_bts23_poste = "https://www.insee.fr/fr/statistiques/fichier/8730395/FD_POSTAN_2023.parquet"
url_fichier_bts23_salar = "https://www.insee.fr/fr/statistiques/fichier/8730395/FD_SALAAN_2023.parquet"

# EEC
url_eec = "https://www.insee.fr/fr/statistiques/9034119"
url_fichier_eec25 = "https://www.insee.fr/fr/statistiques/fichier/9034119/FD_EEC_2025.parquet"
