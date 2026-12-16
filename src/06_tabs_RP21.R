# 06_tabs
# ------------------------------------------------------------------------------

# PIND 21
filt01 = group_num(c(REGION=T, TYPL=F, CATL=F, STOCD=F, CMBL=F))

nbind21 =
  cube_pind21 |>
  filter(grouping == filt01) |>
  collect() |> 
  select(REGION, eff) |> 
  arrange(desc(eff)) |> 
  left_join(y = co_reg, by = c("REGION" = "REG")) |> 
  relocate(LIBELLE, .after = REGION)

# generate fake data
# runif(10)
set.seed(124)
fake1 = sample(0:1000000, 17) / 1000000 * 100

nbind21 = 
    nbind21 |> 
    mutate(fd1 = fake1)

# --------------------------------------

# PLOG 21
filt01 = group_num(c(DOM=F,FDP=F,REGION=T,DEPT=F,TYPL=F,STOCD=F))

nblog21 =
  cube_plog21 |>
  filter(grouping == filt01) |>
  collect() |> 
  select(REGION, eff) |> 
  arrange(desc(eff)) |> 
  left_join(y = co_reg, by = c("REGION" = "REG")) |> 
  relocate(LIBELLE, .after = REGION)


# eff de résid ppales + tx france entière + france métro + fdp + reg
filt00 = group_num(c(DOM=F,FDP=F,REGION=F,DEPT=F,TYPL=F,STOCD=F))
filt01 = group_num(c(DOM=F,FDP=F,REGION=T,DEPT=F,TYPL=F,STOCD=F))
filt02 = group_num(c(DOM=T,FPD=F,REGION=F,DEPT=F,TYPL=F,STOCD=F))
filt03 = group_num(c(DOM=F,FPD=T,REGION=F,DEPT=F,TYPL=F,STOCD=F))
tab02 =
    cube_plog21 |> 
    filter(grouping %in% c(filt03, filt02, filt01, filt00)) |> 
    collect() |> 
    left_join(y = varrpind[["REGION"]],
              by = c("REGION" = "COD_MOD")) |> 
    relocate(LIB_MOD, .after = REGION) |> 
    select(DOM, FDP, REGION, LIB_MOD, eff, eff_fioul, starts_with("tx")) |> 
    arrange(DOM, FDP, REGION)

# eff de résid ppales + ... pour les départements de la région params$region
filt04 = group_num(c(DOM=F,FPD=F,REGION=F,DEPT=T,TYPL=F,STOCD=F))

tab03 =
    cube_plog21 |> 
    filter(grouping %in% c(filt04, filt01)) |> 
    filter(DEPT %in% params$departements | 
           is.na(DEPT)) |> 
    filter(is.na(REGION) | REGION == params$region) |> 
    collect() |> 
    select(REGION, DEPT, eff, eff_fioul, starts_with("tx")) |> 
    arrange(DEPT)

# ------------------------------------------------------------------------------

# MIGRATIONS RESIDENTIELLES
flux =
    mres23 |> 
    rename(n = NBFLUX_C23_POP01P,
           origine = DCRAN,
           destination = CODGEO) |> 
    select(origine, destination, n) |> 
    mutate(oridep = substr(origine, 1, 2),
           desdep = substr(destination, 1, 2)) |> 
    filter(oridep != desdep) |> 
    select(oridep, desdep, n) |> 
    rename(origine = oridep, 
           destination = desdep) |> 
    select(origine, destination, n) |> 
    group_by(origine, destination) |> 
    summarise(n = sum(n, na.rm = TRUE), .groups = "drop") |> 
    filter(origine %in% c("83", "84", "13", "06", "05", "04")) |> 
    filter(destination %in% c("83", "84", "13", "06", "05", "04")) |> 
    filter(!origine %in% c("04", "05")) |> 
    filter(destination %in% c("83", "84", "13", "06")) |> 
    filter(!(origine %in% c("06", "13") & destination %in% c("06", "13"))) |> 
    filter(!(origine %in% c("83", "84") & destination %in% c("83", "84"))) |> 
    filter(!(origine %in% c("06", "84") & destination %in% c("06", "84"))) |> 
    arrange(origine, destination) |> 
    collect()

# ------------------------------------------------------------------------------
