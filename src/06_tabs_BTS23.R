# 06_tabs
# ------------------------------------------------------------------------------

# nb d'agents publics (ap) en 2023 par région de travail
nbap23 =
    bts23s |> 
    filter(FILT == "1") |> 
    filter(!is.na(REGT)) |> 
    filter(REGT != "99") |> 
    filter(DOMEMPL_EM %in% c("1", "2", "3")) |> 
    summarise(n = sum(POND, na.rm = T), .by = c(REGT, DOMEMPL_EM)) |> 
    collect() |> 
    inner_join(y = co_fp, by = c("DOMEMPL_EM" = "code")) |> 
    pivot_wider(id_cols = REGT, names_from = libfp, values_from = n) |> 
    arrange(REGT) |> 
    inner_join(y = co_reg, by = c("REGT" = "REG")) |> 
    relocate(LIBELLE, .after = REGT)

nbap23cs =
    bts23s |> 
    filter(FILT == "1") |> 
    filter(DOMEMPL_EM %in% c("1", "2", "3")) |> 
    summarise(n = sum(POND, na.rm = T), .by = c(REGT, CS, DOMEMPL_EM)) |> 
    collect() |> 
    inner_join(y = co_fp, by = c("DOMEMPL_EM" = "code")) |> 
    pivot_wider(id_cols = c(REGT, CS), names_from = libfp, values_from = n, names_sort = T) |> 
    arrange(REGT, CS) |> 
    left_join(y = pcsn2, by = c("CS" = "code")) |> 
    relocate(libcs2, .after = CS)

