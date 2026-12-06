# 04_connect
# ------------------------------------------------------------------------------

conn = DBI::dbConnect(duckdb::duckdb(),
                      dbdir = ":memory:")

# RP 2021
path_pind21 = "~/data/insee/RP2021_indcvi.parquet"
path_plog21 = "~/data/insee/RP2021_logemt.parquet"
path_migres23 = "~/data/insee/base-flux-mobilite-residentielle-2023.csv"

# DUCKDB
pind21 = duckdb::tbl_file(conn, file.path(path_pind21))
plog21 = duckdb::tbl_file(conn, file.path(path_plog21))
mres23 = duckdb::tbl_file(conn, file.path(path_migres23))
