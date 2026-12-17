# 08_gen_dash
# ------------------------------------------------------------------------------

set_flextable_defaults(
  nan_str = "NaN",
#   na_str = "NA",
  na_str = "",
  decimal.mark = ".",
  big.mark = " ",
  digits = 1,
  theme_fun = function(x) {
    x |>
      colformat_double() |> 
      align_text_col(align = "left", header = TRUE) |>
      align_nottext_col(align = "right", header = TRUE)
  }
)

ft_systime =
    systimeFR |> 
    as.data.frame() |> 
    flextable() |> 
    delete_part(part = "header") |> 
    autofit()

ft_sysinfo =
    sysall |> 
    filter(variable %in% 
           c(
             "system",
             "sysname",
             "release",
             "r",
             "nodename",
             "login")) |> 
    with(setNames(valeur, variable)) |>
    as.list() |>
    as.data.frame(check.names = FALSE) |> 
    select(sysname, system, release, r, nodename, login) |> 
    flextable() |> 
    theme_vanilla() |>
    autofit()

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

ft_tab02 =
    tab02 |> 
    filter(FDP != "0" | is.na(FDP)) |> 
    flextable() |> 
    fontsize(size = 8, part = "all") |>
    autofit() |> 
    bg(i = ~ REGION == params$region, bg = "#DCE6F1") |>
    color(i = ~ REGION == params$region, color = "#003366") |>
    bold(i = ~ REGION == params$region, bold = TRUE) |> 
    add_footer_lines(
    values = as_paragraph(
      as_chunk("Source : "),
      hyperlink_text(
        x = "Insee, recensement de la population 2021",
        url = rmesoperationRP21
      )
    )
  )

ft_tab03 =
    tab03 |> 
    left_join(y = co_dept, by = c("DEPT" = "DEP")) |> 
    relocate(LIBELLE, .after = DEPT) |> 
    flextable() |> 
    fontsize(size = 8, part = "all") |>
    autofit() |> 
    set_caption(
       paste0("Résidences principales par département de ",
              params$libreg)
       ) |> 
    add_footer_lines(values = 
                     c(
                       "Champ : résidences principales",
                       "Source : Insee, recensement de la population 2021."
                       )) |> 
    italic(italic = TRUE, part = "footer") |>
    align(align = "left", part = "footer")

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
    row(h = 8,
        col(box(title = "Équipe projet", ft_html(ft_equipe)), w = 6),
        col(box(title = "Journal", md_file("input/notes.txt")), w = 6))
  ),
#   "Définitions" = row(
#       col(w = 12,
#           box(md_file("input/definitions.md"))
#           )
# ),
  "Figures" = row(
  col(w = 3,
    box(image_emb("output/img/bts23_01.png", width = "80%")),
    box(image_emb("output/img/eec25_01.png", width = "80%"))
  ),
  col(w = 3,
    box(image_emb("output/img/map_01.png", width = "80%")),
    box(image_emb("output/img/map_02.png", width = "80%"))
  ),
  col(w = 6,
    box(image_emb("output/img/plog21_01.png", width = "80%"))
  )
),
  "Tableaux" = row(
  col(w = 6,
    box(title = "Tab1", ft_html(ft_tab02))
  ),
  col(w = 6,
    box(title = "Tab2", ft_html(ft_tab03))
  )
),
  "Bibliographie" = biblio_grid("input/biblio2.bib", n = 4, ncol = 2),
  "Références" = tagList(
#     row(h = 1,
#         col(box(title = "PESP", bibliographie("input/biblio.bib")), w = 12)),
    row(h = 4,
        col(box(title = "Autres ressources", dt_publi, w = 12)))
    ),
  ##############
  # METADONNEES
  ##############
  "Meta" = tagList(
    # LIGNE 1
    row(h = 1,
        col(box(title = "Date MAJ", ft_html(ft_systime)),
            w = 6),
        col(box(title = "Session", ft_html(ft_sysinfo)),
            w = 6)
        ),
    # LIGNE 2
    row(h = 4,
        col(box(title = "Sources", 
                liens(list(
                           rmesserieRP,
                           rmesserieBTS,
                           rmesserieEEC,
                           rmesoperationRP21,
                           rmesoperationBTS23,
                           rmesoperationEEC25,
                           url_parquet_rpind21,
                           url_dico_bts23_pdf),
                      textes = c("RP",
                                 "BTS",
                                 "EEC",
                                 "Opération RP21",
                                 "Opération BTS23",
                                 "Opération EEC25",
                                 "Fichier parquet pind21",
                                 "Dico des variables BTS23"))),
            w = 6),
        col(box(title = "Code", ft_html(ft_arbo)),
            w = 6)
    )
  )
)

build_dashboard(tabs, 
                css = "input/css2.css",
                file.path(params$dir_out_docs, "index.html"))
browseURL(file.path(params$dir_out_docs, "index.html"))
