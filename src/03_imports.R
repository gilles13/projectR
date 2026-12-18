# 02_import
# ------------------------------------------------------------------------------
## GEO

# sf::st_layers(file.path(params$dir_geo, "ADE-COG_4-0_GPKG_LAMB93_FXX-ED2025-01-01.gpkg"))

depFM = sf::st_read(file.path(params$dir_geo, "ADE-COG_4-0_GPKG_LAMB93_FXX-ED2025-01-01.gpkg"),
                    layer = "departement",
                    quiet = T)

regFM = sf::st_read(file.path(params$dir_geo, "ADE-COG_4-0_GPKG_LAMB93_FXX-ED2025-01-01.gpkg"),
                    layer = "region",
                    quiet = T)

# ------------------------------------------------------------------------------
## BASE COMMUNALE

pathgeo = "/home/gilles/data/insee/cog25"
geodep = read.csv(file.path(pathgeo, "v_departement_2025.csv"),
                  colClasses = "character")
georeg = read.csv(file.path(pathgeo, "v_region_2025.csv"),
                  colClasses = "character")
co_dept = geodep |> select(DEP, LIBELLE)
co_reg = georeg |> select(REG, LIBELLE)

co_depreg =
    geodep |> 
    distinct(REG, DEP) |> 
    arrange(REG, DEP)

libreg = 
    georeg |>
    filter(REG %in% params$region) |> 
    pull(LIBELLE)

depetude = 
    co_depreg |> 
    filter(REG == params$region) |> 
    pull(DEP)

params = append(params, list(departements = depetude,
                             libreg = libreg))

# ------------------------------------------------------------------------------
# DICO DES DONNEES

## RP
varmodrpind = read.csv2(file.path(params$dir_in, "varmod_indcvi_2021.csv"))
varmodrplog = read.csv2(file.path(params$dir_in, "varmod_logemt_2021.csv"))
varrpind = split(varmodrpind[c("COD_MOD", "LIB_MOD")], varmodrpind$COD_VAR)
varrplog = split(varmodrplog[c("COD_MOD", "LIB_MOD")], varmodrplog$COD_VAR)
# varrplog[["ACHL"]]
# varrpind[["REGION"]]

## EEC
varmodeec = read.csv2(file.path(params$dir_in, "Varmod_EEC_2025.csv"))
vareec = split(varmodeec[c("COD_MOD", "LIB_MOD")], varmodeec$COD_VAR)
# vareec[["ANCCHOM"]]


# ------------------------------------------------------------------------------
# PCS

pcsn2 = 
    readxl::read_xlsx(
        file.path(params$dir_in, "Nomenclature_N2_PCS2020.xlsx")) |> 
    janitor::clean_names() |> 
    rename(code = pcs_2020_n2,
           libcs2 = libelle_court_nomenclature_d_usage) |> 
    select(code, libcs2)

# ------------------------------------------------------------------------------
# publi paca IA/IF
publipaca = read.csv2(file.path(params$dir_out, "publipaca.csv"))
# publi IP
publiinseeprem = read.csv2(file.path(params$dir_out, "publiinseeprem.csv"))
# publi all
# publiall = rbind(publipaca, publiinseeprem)

# ------------------------------------------------------------------------------

co_fp = 
    read.table(
           header = T,
           colClasses = "character",
           sep = ";",
           text =
"
code;libfp
1;FPE
2;FPT
3;FPH
")

co_fonc = 
    read.table(
           header = T,
           colClasses = "character",
           sep = ";",
           quote = "",
           text =
"
code;libfonc
ce;Chargé d'études
cp;Chef de projets
cd;Chef de division
rc;Rédacteur en chef
cs;Chef de service
dr;Directrice régionale
dp;Directrice de publication
")

