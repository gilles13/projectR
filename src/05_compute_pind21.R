# 05_compute
# ------------------------------------------------------------------------------

dims = c("REGION", "TYPL", "CATL", "STOCD", "CMBL")

# sort(colnames(pind21))

tbl_aggr_pind21 =
  pind21 |>
  # filter() |> 
  group_by(across(all_of(dims))) |>
  summarise(
    eff = coalesce(sum(as.numeric(IPONDI), na.rm = TRUE), 0),
    # coalesce assure 0 au lieu de NA si pas de x
    .groups = "drop"
  ) |>
  compute(name = "aggr_pind21", overwrite = T, temporary = F)

# met en forme pour select SQL en séparant les dims par des ,
chr_dims = paste(dims, collapse = ",")

dbExecute(
  conn,
  glue::glue("
  create or replace table cube_pind21 as
  select
    grouping_id({chr_dims}) as grouping,
    {chr_dims},
    round(sum(eff))::integer as eff
  from aggr_pind21
  group by cube ({chr_dims})
  order by grouping, ({chr_dims})
  ")
)

cube_pind21 =
  tbl(conn, "cube_pind21") |>
  compute()
