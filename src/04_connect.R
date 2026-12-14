# 04_connect
# ------------------------------------------------------------------------------

conn = DBI::dbConnect(duckdb::duckdb(),
                      dbdir = ":memory:")

# RP
path_pind21 = "~/data/insee/RP2021_indcvi.parquet"
path_pind22 = "~/data/insee/RP2022_indcvi.parquet"
path_pind23 = "~/data/insee/RP2023_indcvi.parquet"
path_plog21 = "~/data/insee/RP2021_logemt.parquet"
path_plog22 = "~/data/insee/RP2022_logemt.parquet"
path_plog23 = "~/data/insee/RP2023_logemt.parquet"
path_migres23 = "~/data/insee/base-flux-mobilite-residentielle-2023.csv"

# BTS
path_bts23_poste = "~/data/insee/FD_POSTAN_2023.parquet"
path_bts23_salar = "~/data/insee/FD_SALAAN_2023.parquet"

# EEC
path_eec25 = "~/data/insee/FD_EEC_2025.parquet"

# DUCKDB
pind21 = duckdb::tbl_file(conn, file.path(path_pind21))
pind22 = duckdb::tbl_file(conn, file.path(path_pind22))
pind23 = duckdb::tbl_file(conn, file.path(path_pind23))
plog21 = duckdb::tbl_file(conn, file.path(path_plog21))
# plog22 = duckdb::tbl_file(conn, file.path(path_plog22))
# plog23 = duckdb::tbl_file(conn, file.path(path_plog23))
mres23 = duckdb::tbl_file(conn, file.path(path_migres23))
bts23p = duckdb::tbl_file(conn, file.path(path_bts23_poste))
bts23s = duckdb::tbl_file(conn, file.path(path_bts23_salar))
eec25 = duckdb::tbl_file(conn, file.path(path_eec25))
