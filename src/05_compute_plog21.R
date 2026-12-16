# 05_compute
# ------------------------------------------------------------------------------

dims = c("DOM", "FDP", "REGION", "DEPT", "TYPL", "STOCD")

# sort(colnames(plog21))

tbl_aggr_plog21 =
  plog21 |>
  filter(
         # on ne conserve que les rés. ppales
         CATL == "1"
         ) |> 
  mutate(DOM =
    case_when(
      COMMUNE > "97" ~ "1",
      COMMUNE < "97" ~ "0",
      .default = "anomalie")) |> 
  mutate(FDP =
    case_when(
       !REGION %in% c("01", "02", "03", "04", "06", "11") ~ "1",
       .default = "0")) |> 
  mutate(DEPT =
    case_when(
      COMMUNE > "97" ~ substr(COMMUNE, 1, 3),
      COMMUNE < "93" ~ substr(COMMUNE, 1, 2),
      .default = "anomalie")) |> 
#   group_by(across(all_of(dims))) |>
  group_by(
           DOM,
           FDP,
           REGION,
           DEPT,
           TYPL = 
               case_when(TYPL == "1" ~ "1",
                         TYPL == "2" ~ "2",
                         .default = "3"),
           STOCD
     ) |>
  summarise(
    eff = coalesce(sum(as.numeric(IPONDL), na.rm = TRUE), 0),
    eff_cu = coalesce(sum(as.numeric(IPONDL[CMBL == "1"]), na.rm = TRUE), 0),
    eff_gaz = coalesce(sum(as.numeric(IPONDL[CMBL %in% c("2", "5")]), na.rm = TRUE), 0),
    eff_fioul = coalesce(sum(as.numeric(IPONDL[CMBL %in% c("3")]), na.rm = TRUE), 0),
    eff_elec = coalesce(sum(as.numeric(IPONDL[CMBL %in% c("4")]), na.rm = TRUE), 0),
    eff_autre = coalesce(sum(as.numeric(IPONDL[CMBL %in% c("6")]), na.rm = TRUE), 0),
    # coalesce assure 0 au lieu de NA si pas de x
    .groups = "drop"
  ) |>
  compute(name = "aggr_plog21", overwrite = T, temporary = F)

# met en forme pour select SQL en séparant les dims par des ,
chr_dims = paste(dims, collapse = ",")

dbExecute(
  conn,
  glue::glue("
  create or replace table cube_plog21 as
  select
    grouping_id({chr_dims}) as grouping,
    {chr_dims},
    round(sum(eff))::integer as eff,
    round(sum(eff_cu))::integer as eff_cu,
    round(sum(eff_gaz))::integer as eff_gaz,
    round(sum(eff_fioul))::integer as eff_fioul,
    round(sum(eff_elec))::integer as eff_elec,
    round(sum(eff_autre))::integer as eff_autre,
  from aggr_plog21
  group by cube ({chr_dims})
  order by grouping, ({chr_dims})
  ")
)

cube_plog21 =
  tbl(conn, "cube_plog21") |>
  mutate(
         tx_cu = eff_cu/eff * 100,
         tx_gaz = eff_gaz/eff * 100,
         tx_fioul = eff_fioul/eff * 100,
         tx_elec = eff_elec/eff * 100,
         tx_autre = eff_autre/eff * 100) |> 
  compute()
