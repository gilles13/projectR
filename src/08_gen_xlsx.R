# 08_export
# ------------------------------------------------------------------------------

# FORMATS
format_int = openxlsx::createStyle(numFmt = "# ##0")
format_taux1 = openxlsx::createStyle(numFmt = "0.0")
format_taux2 = openxlsx::createStyle(numFmt = "0.00")
format_red = openxlsx::createStyle(fontColour = "red")
format_header = openxlsx::createStyle(
  wrapText = TRUE,
  halign = "center",
  valign = "top",
  textDecoration = "bold"
)

# OPEN WORKBOOK
wb = openxlsx::loadWorkbook("input/modele.xlsx")

# ------------------------------------------------------------------------------

onglet = "logements"

# red_rows = which(tab1$ind_red) + 3
# openxlsx::addStyle(wb, onglet, style = format_header, rows = 3, cols = 1:5, gridExpand = T)
# openxlsx::addStyle(wb, onglet, style = format_int, rows = 0:nrow(tab1)+4, cols = 3:5, gridExpand = T)
# openxlsx::addStyle(wb, onglet, style = format_red, red_rows, cols = 1:(ncol(tab1)-1), gridExpand = T, stack = T)

openxlsx::writeData(wb, onglet, nblog21 |> tot(where = "row"), colNames = T, startCol = "A", startRow = 3)

openxlsx::insertImage(
  wb,
  sheet     = onglet,
  file      = file.path(params$dir_out_img, "plog21_01.png"),
  startRow  = 4,
  startCol  = 5,
  width     = 7,
  height    = 5,
  units     = "in",
  dpi       = 300
)

# ------------------------------------------------------------------------------

onglet = "individus"

openxlsx::writeData(wb, onglet, nbind21 |> tot(where = "row"), colNames = T, startCol = "A", startRow = 3)

openxlsx::insertImage(
  wb,
  sheet     = onglet,
  file      = file.path(params$dir_out_img, "pind21_01.png"),
  startRow  = 4,
  startCol  = 5,
  width     = 7,
  height    = 5,
  units     = "in",
  dpi       = 300
)

# ------------------------------------------------------------------------------

onglet = "mig_res"

# red_rows = which(tab1$ind_red) + 3
# openxlsx::addStyle(wb, onglet, style = format_header, rows = 3, cols = 1:5, gridExpand = T)
# openxlsx::addStyle(wb, onglet, style = format_int, rows = 0:nrow(tab1)+4, cols = 3:5, gridExpand = T)
# openxlsx::addStyle(wb, onglet, style = format_red, red_rows, cols = 1:(ncol(tab1)-1), gridExpand = T, stack = T)

openxlsx::writeData(wb, onglet, flux_geo |> select(1:3), colNames = T, startCol = "A", startRow = 3)

openxlsx::insertImage(
  wb,
  sheet     = onglet,
  file      = file.path(params$dir_out_img, "mig_res21_01.png"),
  startRow  = 3,
  startCol  = 5,
  width     = 7,
  height    = 5,
  units     = "in",
  dpi       = 300
)

# ------------------------------------------------------------------------------

# EXPORT

# Focus sur le premier onglet
openxlsx::activeSheet(wb) = "Sommaire"
openxlsx::saveWorkbook(
  wb,
  file.path(params$dir_out_docs, paste0("00_tab_", params$region, ".xlsx")),
  overwrite = T
)

