# 06_tabs
# ------------------------------------------------------------------------------

# glimpse(eec25)

# tx de chomage
eec25txchom =
    eec25 |> 
    filter(ANNEE == "2025") |> 
    filter(METRODOM == "1") |> 
    summarise(
      n_emp = sum(EXTRIAN[ACTEU %in% c("1")], na.rm = T),
      n_chom = sum(EXTRIAN[ACTEU %in% c("2")], na.rm = T),
      n_inact = sum(EXTRIAN[ACTEU %in% c("3")], na.rm = T)) |> 
    mutate(tx_chom = n_chom/(n_emp + n_chom) * 100) |> 
    collect()

# # fonction publique
# eec25 |> 
#     filter(PUB3FP %in% c("1", "2", "3")) |> 
#     summarise(n = sum(EXTRIAN, na.rm = T), .by = PUB3FP)

# emploi par natio
eec25natio =
    eec25 |> 
    filter(ANNEE == "2025") |> 
    filter(METRODOM == "1") |> 
    summarise(n = coalesce(sum(EXTRIAN, na.rm = T), 0), .by = c(ACTEU, NATIO)) |> 
    arrange(ACTEU, NATIO) |> 
    collect() |>
    inner_join(y = vareec[["ACTEU"]], by = c("ACTEU" = "COD_MOD")) |> 
    rename(libacteu = LIB_MOD) |> 
    inner_join(y = vareec[["NATIO"]], by = c("NATIO" = "COD_MOD")) |> 
    rename(libnatio = LIB_MOD) |> 
    relocate(libacteu, .after = ACTEU) |> 
    relocate(libnatio, .after = NATIO) |> 
    select(-ACTEU, -NATIO) |> 
    pivot_wider(id_cols = libnatio, names_from = libacteu, values_from = n) |> 
    mutate(Chômage = coalesce(Chômage, 0L)) |> 
    mutate(txchom = Chômage/(Emploi + Chômage) * 100)

