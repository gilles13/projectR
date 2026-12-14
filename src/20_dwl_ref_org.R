# 20_dwl
# ------------------------------------------------------------------------------

url = paste0(
  "https://echanges.dila.gouv.fr/OPENDATA/",
  "RefOrgaAdminEtat/FluxAnneeCourante/",
  "dila_refOrga_admin_Etat_fr_latest.zip"
)

fichier = "/tmp/reforga.zip"
dossier = "/tmp/reforga"

system2("curl", c(
  "-fL",
  "--retry", "3",
  "--connect-timeout", "30",
  "-o", shQuote(fichier),
  shQuote(url)
))

unzip(fichier, exdir = dossier)

fichiers = list.files(
  dossier,
  pattern = "\\.json$",
  recursive = TRUE,
  full.names = TRUE
)

d = jsonlite::fromJSON(
  fichiers,
  simplifyVector = TRUE
)

# str(d, max.level = 2)

services = 
    d$service |>
    select(id, itm_identifiant, type_organisme,
           nom, sigle, siren, siret) |> 
    rename(type = type_organisme)

# str(d$service$hierarchie, max.level = 2, list.len = 5)

hierarchie = lapply(seq_len(nrow(d$service)), function(i) {
  h = d$service$hierarchie[[i]]
  if (nrow(h) == 0L)
    return(NULL)
  data.frame(
    id_parent = d$service$id[i],
    id_enfant = h$service,
    type = h$type_hierarchie
  )
}) |>
  bind_rows()

hierarchie |> count(type, sort = TRUE)

relations = hierarchie |>
  filter(type == "Service Fils") |>
  left_join(
    services |> select(id, nom_parent = nom),
    by = c("id_parent" = "id")
  ) |>
  left_join(
    services |> select(id, nom_enfant = nom),
    by = c("id_enfant" = "id")
  )

relations |>
  filter(grepl("statistique et des études économiques",
               nom_enfant, ignore.case = TRUE))

id_minef = 
    relations |>
    filter(grepl("statistique et des études économiques",
                 nom_enfant, ignore.case = TRUE)) |> 
    pull(id_parent)

relations |> 
    filter(id_parent == id_minef) |> 
    as_tibble() |> 
    select(-id_parent, -id_enfant, -type, -nom_parent)
