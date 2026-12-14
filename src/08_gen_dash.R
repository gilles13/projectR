# 08_gen_dash
# ------------------------------------------------------------------------------

ft_equipe =
    equipeproj |> 
    left_join(y = co_fonc, by = c("fonc" = "code")) |> 
    relocate(libfonc, .after = fonc) |> 
    select(-fonc) |> 
    flextable() |> 
    autofit()

ft_arbo = 
    tabarchcode |> 
    mutate(dossier = gsub("/home/gilles/Documents/wip/", "~/", dossier)) |> 
    tot(where = "row") |> 
    flextable() |>
    font(fontname = "Courier New", part = "body") |>
    fontsize(size = 9, part = "body") |>
    padding(padding.top = 0, padding.bottom = 0, part = "body") |>
    border_remove() |>
    colformat_int(j = "lignes", big.mark = " ") |>
    autofit()

racine = "https://www.insee.fr/fr/statistiques/"

dt_publi =
    publiall |> 
    dplyr::as_tibble() |> 
    dplyr::mutate(link = paste0("https://www.insee.fr/fr/statistiques/", id)) |> 
    dplyr::mutate(url = sprintf('<a href="%s" target="_blank" rel="noopener noreferrer">%s</a>',
                                link, id)) |> 
    dplyr::select(-collection, -id, -link) |> 
    dplyr::relocate(url) |> 
    dplyr::arrange(desc(annee), desc(numero)) |> 
    DT::datatable(rownames = FALSE,
                  escape = FALSE,
                  filter   = "top",
                  options  = list(pageLength = 10,
                                  columnDefs = list(list(width = "60px",
                                                         targets = c(0, 1, 2, 3))),
                                  scrollX = TRUE,
                                  language = list(url = NULL)))

tabs = list(
  "Projet" = tagList(
    row(h = 4,
        col(box(md_file("input/projet.md")), w = 6),
        col(box(image_emb("input/assets/accueil.jpg", alt = "Logo du projet",
                          width = "800px", legende = "")), w = 6)),
    row(h = 1,
        col(box(title = "", 
                images_row(
                           c(
                             "input/assets/logos/logo_insee.svg",
                             "input/assets/logos/logo_region.jpg",
                             "input/assets/logos/logo_dares.png"
                             ),
                           height = "80px",
                           align = "left",
                           gap = "20px")
                )
            )
        )
   ),
  "Synthèse" = tagList(
    row(h = 1,
        col(kpi_icone("Bénéfice", "245 k€", icone_billet,
                      color = "#28a745", detail = "+8 % vs 2025"), w = 3),
        col(kpi_icone("Nb de ligne de code", nblignesAll,
                      color = "#F54925",
                      detail = "c'est beaucoup trop !",
                      detail_color = "#F54925",
                      icone_fichier("input/assets/saeba.jpg")), w = 3),
        col(box(title = "Avancement", jauge(72),
                content_class = "avec-jauge"),
            w = 6)),
    row(h = 4,
        col(box(title = "Équipe projet", ft_html(ft_equipe)), w = 6),
        col(box(title = "Journal", md_file("input/notes.txt")), w = 6))
  ),
  "Définitions" = row(
      col(w = 12,
          box(md_file("input/definitions.md"))
          )
),
  "Figures" = row(
  col(w = 3,
    box(image_emb("output/img/bts23_01.png", width = "60%")),
    box(image_emb("output/img/eec25_01.png", width = "60%"))
  ),
  col(w = 3,
    box(image_emb("output/img/map_01.png", width = "60%")),
    box(image_emb("output/img/map_02.png", width = "60%"))
  ),
  col(w = 6,
    box(image_emb("output/img/pind21_01.png", width = "80%"))
  )
),
  "Biblio" = tagList(
    row(h = 1,
        col(box(title = "PESP", bibliographie("input/biblio.bib")), w = 12)),
    row(h = 4,
        col(box(title = "Autres ressources", dt_publi, w = 12)))
    ),
  "Meta" = tagList(
    row(h = 1,
        col(box(title = "Date", sortie_print(Sys.time())),
            w = 6),
        col(box(title = "Sources", 
                liens(list(rmesserieRP, rmesoperationRP21, url_parquet_rpind21,
                           rmesserieBTS, rmesoperationBTS23, url_dico_bts23_pdf),
                      textes = c("Série RP", "Opération RP21", "Fichier parquet",
                                 "Série BTS", "Opération BTS23", "Dico des variables"))),
            w = 6)),
    row(h = 4,
#         col(box(title = "Session", sortie_print(sessionInfo())),
        col(box(title = "Session", sortie_print(Sys.info())),
            w = 6),
        col(box(title = "Fichiers", ft_html(ft_arbo)),
            w = 6)
    )
  )
)

build_dashboard(tabs, 
                css = "input/css2.css",
                file.path(params$dir_out_docs, "index.html"))
browseURL(file.path(params$dir_out_docs, "index.html"))
