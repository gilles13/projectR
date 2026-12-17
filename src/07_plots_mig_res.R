regions = regFM

regions =
    regions |> 
    rename(code = code_insee) |> 
    filter(code == "93")

deps = 
    depFM  |> 
    rename(code = code_insee,
           nom = nom_officiel) |> 
    filter(code %in% c("04", "05", "06", "13", "83", "84"))

# 2) Centroïdes -----------------------------------------------------------
xy = st_coordinates(st_point_on_surface(st_geometry(deps)))

centres =
    deps |>
    st_drop_geometry() |>
    select(code, nom) |>
    mutate(x = xy[, 1], y = xy[, 2])

# 3) Jointure des coordonnées --------------------------------------------

flux_geo =
    flux |>
    filter(origine != destination) |>           # on retire les flux internes
    left_join(centres |> select(code, x_o = x, y_o = y),
              by = c("origine" = "code")) |>
    left_join(centres |> select(code, x_d = x, y_d = y),
              by = c("destination" = "code"))

# 4) Décalage perpendiculaire + raccourcissement --------------------------
decalage = 4000     # mètres : écart entre la flèche aller et la flèche retour
debut    = 0.12     # la flèche commence à 12 % de l'axe...
fin      = 0.88     # ...et finit à 88 % (la pointe reste visible)

flux_geoxy =
    flux_geo |>
    mutate(
           dx  = x_d - x_o,
           dy  = y_d - y_o,
           len = sqrt(dx^2 + dy^2),
           nx  = -dy / len,
           ny  =  dx / len,
           x0  = x_o + debut * dx + decalage * nx,
           y0  = y_o + debut * dy + decalage * ny,
           x1  = x_o + fin   * dx + decalage * nx,
           y1  = y_o + fin   * dy + decalage * ny
    )


# 4) Carte

gmigres = 
    ggplot() +
    geom_sf(data = deps, fill = "grey85", colour = "white", linewidth = 0.6) +
    geom_segment(data = flux_geoxy |> arrange(desc(n)),
                 aes(x = x0, y = y0, xend = x1, yend = y1, linewidth = n),
                 colour = "firebrick", 
                 alpha = 1,
                 arrow = arrow(length = unit(7, "mm"),
                               angle = 25, type = "closed"),
                 linejoin = "mitre", lineend = "butt") +
    scale_linewidth_continuous(range = c(0.3, 5), name = "Flux (personnes)") +
    scale_alpha_continuous(range = c(0.4, 0.9), guide = "none") +
    coord_sf(expand = FALSE) +
    labs(title = "Flux d'habitants entre 2022 et 2023",
         subtitle = "",
         caption = "Source : Insee, recensements ...") +
    theme_void() +
    theme(legend.key.height = unit(10, "mm"),
          legend.key.width  = unit(14, "mm"),
          legend.text = element_text(margin = margin(l = 8, unit = "mm")),
          plot.background = element_rect(fill = "white"))

# gmigres

ggsave(filename = file.path(params$dir_out_img, "mig_res21_01.png"),
       width = 6,
       height = 6,
       dpi = 300,
       plot = gmigres)

# file.path(params$dir_out, "mig_res21_01.png")
# system2("sxiv", c(file.path(params$dir_out, "mig_res21_01.png")))
# system2("firefox", c(file.path("~/Documents/wip/insee/rp", params$dir_out, "mig_res21_01.svg")))
