ft = 
    dtgind01 |> 
    tot(where = "row") |> 
    flextable() |> 
#     colformat_num(j = "Montant", big.mark = " ", decimal.mark = ",", digits = 2) |>
    colformat_int(j = "eff", big.mark = " ") |>
    theme_zebra() |> 
    autofit()

tabs = list(
  "Projet" = row(col(box(md_file("input/projet.md")), w = 6),
                 col(box(image_emb("input/assets/saeba.jpg", alt = "Logo du projet",
                          width = "300px", legende = "Logo du projet")), w = 6)),
  "Synthèse" = tagList(
    row(col(kpi("Prix de l'étude", "1 245 k€", "#28a745"), w = 3),
        col(kpi("Nb de ligne de code", "3 280 K"),               w = 3),
        col(box(title = "Avancement", jauge(72)),  w = 6)),
    row(col(box(title = "Données",   ft_html(ft)), w = 6),
        col(box(title = "Graphique", plot_html(gind01)), w = 6))
  ),
  "Notes" = row(col(box(title = "Journal", md_file("input/notes.txt")), w = 12)),
  "Meta" = tagList(
    row(
        col(box(title = "Date", sortie_print(Sys.time())), w = 6),
        col(box(title = "Sources", liens(list(rmesserie, rmesoperation),
                                         textes = c("Série", "Opération"))),
            w = 6)),
    row(col(box(title = "Session", sortie_print(sessionInfo())),
            w = 12))
    )
)

build_dashboard(tabs, file.path(params$dir_out_docs, "dashboard.html"))

browseURL(file.path(params$dir_out_docs, "dashboard.html"))
