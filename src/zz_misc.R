# zz_misc
# ------------------------------------------------------------------------------

varmod |> 
    filter(!COD_VAR %in% c("IRIS", "TRIRIS", "CANTVILLE")) |> 
    as_tibble() |> 
    arrange(COD_VAR, COD_MOD) |> 
    DT::datatable(filter="top")

# # download RP ind
# system2("curl", c(
#   "-fL",
#   "--http1.1",
#   "-v",
#   "--trace-time",
#   "-o", "RP2023_logemt.parquet",
#   shQuote(url_fichiers_log[["2023"]])
# ))

# install odpR & odpInsee

# pathodpR = "~/Downloads/odpR_0.2.1.tar.gz"
# pathodpInsee = "~/Downloads/odpInsee_2.4.1.tar.gz"
# install.packages(pathodpR, repos = NULL, type = "source")
# install.packages(pathodpInsee, repos = NULL, type = "source")
