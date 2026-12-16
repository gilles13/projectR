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
onglet = "Sheet1"

openxlsx::writeFormula(wb, onglet, 
                       x = sprintf('HYPERLINK("%s", "%s")', rmesoperationRP21, "Population 2021"),
                       startCol = "A", startRow = 1)
openxlsx::writeData(wb, onglet, rmesoperationRP21, colNames = F,
                    startCol = "A", startRow = 2)
openxlsx::writeData(wb, onglet, nbind21 |> tot(where = "row"),
                    colNames = T, startCol = "A", startRow = 4)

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
onglet = "Sheet2"

# red_rows = which(tab1$ind_red) + 3
# openxlsx::addStyle(wb, onglet, style = format_header, rows = 3, cols = 1:5, gridExpand = T)
# openxlsx::addStyle(wb, onglet, style = format_int, rows = 0:nrow(tab1)+4, cols = 3:5, gridExpand = T)
# openxlsx::addStyle(wb, onglet, style = format_red, red_rows, cols = 1:(ncol(tab1)-1), gridExpand = T, stack = T)

openxlsx::writeFormula(wb, onglet, 
                       x = sprintf('HYPERLINK("%s", "%s")',
                                   rmesoperationRP21,
                                   "Résidences principales 2021"),
                       startCol = "A", startRow = 1)
openxlsx::writeData(wb, onglet, rmesoperationRP21, colNames = F, startCol = "A", startRow = 2)
openxlsx::writeData(wb, onglet, nblog21 |> tot(where = "row"),
                    colNames = T, startCol = "A", startRow = 4)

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
onglet = "Sheet3"

openxlsx::writeData(wb, onglet, "Migrations résidentielles",
                    colNames = F, startCol = "A", startRow = 1)
openxlsx::writeData(wb, onglet, migresmeta, colNames = F,
                    startCol = "A", startRow = 2)
openxlsx::writeData(wb, onglet, flux_geo |> select(1:3), colNames = T,
                    startCol = "A", startRow = 4)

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
onglet = "Sheet4"

openxlsx::writeFormula(wb, onglet, 
                       x = sprintf('HYPERLINK("%s", "%s")', rmesoperationBTS23, "Agents de la FP en 2023"),
                       startCol = "A", startRow = 1)
openxlsx::writeData(wb, onglet, rmesoperationBTS23, colNames = F,
                    startCol = "A", startRow = 2)
openxlsx::writeData(wb, onglet, nbap23 |> tot(), colNames = T,
                    startCol = "A", startRow = 4)
openxlsx::writeData(wb, onglet, nbap23 |> mprof(denom = "row"),
                    colNames = T, startCol = "H", startRow = 4)

# ------------------------------------------------------------------------------
onglet = "Sheet5"

openxlsx::writeFormula(wb, onglet,
                       x = sprintf('HYPERLINK("%s", "%s")', rmesoperationBTS23, "BTS23"),
                       startCol = "A", startRow = 1)
openxlsx::writeData(wb, onglet, rmesoperationBTS23, colNames = F,
                    startCol = "A", startRow = 2)
openxlsx::writeData(wb, onglet, nbap23cs |> tot(), colNames = T,
                    startCol = "A", startRow = 4)

# ------------------------------------------------------------------------------
onglet = "Sheet6"

openxlsx::writeFormula(wb, onglet, 
                       x = sprintf('HYPERLINK("%s", "%s")', rmesoperationEEC25, "EEC25"),
                       startCol = "A", startRow = 1)
openxlsx::writeData(wb, onglet, rmesoperationEEC25, colNames = F,
                    startCol = "A", startRow = 2)
openxlsx::writeData(wb, onglet, eec25txchom, colNames = T,
                    startCol = "A", startRow = 4)

# ------------------------------------------------------------------------------
# EXPORT

# Focus sur le premier onglet
openxlsx::activeSheet(wb) = "Sheet1"
openxlsx::saveWorkbook(
  wb,
#   file.path(params$dir_out_docs, paste0("00_tab_", params$region, ".xlsx")),
  file.path(params$dir_out_docs, paste0("00_tab.xlsx")),
  overwrite = T
)

# browseURL(url = file.path(params$dir_out_docs, "00_tab.xlsx"))
openxlsx::openXL(file.path(params$dir_out_docs, "00_tab.xlsx"))
