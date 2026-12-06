# 02_import
# ------------------------------------------------------------------------------
## GEO

sf::st_layers(file.path(params$dir_geo, "ADE-COG_4-0_GPKG_LAMB93_FXX-ED2025-01-01.gpkg"))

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
