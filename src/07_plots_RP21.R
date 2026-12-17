# 07_plots
# ------------------------------------------------------------------------------

# PLOT 01 : DIAG BARRE PLOG21

dtglog01 = 
    nblog21 |> 
    select(REGION, eff) |> 
    left_join(y = co_reg, by = c("REGION" = "REG")) |> 
    relocate(LIBELLE, .after = REGION) |> 
    arrange(desc(eff))

myorder = 
    dtglog01 |> 
    arrange(desc(eff)) |> 
    pull(LIBELLE)

dtglog01 =
    dtglog01 |> 
    mutate(LIBELLE = factor(LIBELLE,
                           levels = rev(myorder),
                           ordered = TRUE))

glog01 = 
  ggplot(dtglog01,
         aes(x = eff,
             y = LIBELLE)) +
  geom_bar(stat = "identity",
           width = 1,
           color = "white") +
  scale_x_continuous(expand = expansion(mult = c(0, .05)),
                     labels = function(x) format(x, big.mark = " ", scientific = FALSE)) +
  labs(title = paste0("Résidences principales par région"),
       x = "", y = "",
       subtitle = "au 31/12/2021",
       caption = paste0(
         "Source : Insee, plog 21",
         "\n",
         "Métadonnées : ", rmesoperationRP21)) +
  theme_minimal() +
  theme(
    plot.title = element_text(size = 12),
    plot.caption = element_text(hjust = 0),
    plot.background = element_rect(fill = 'white', colour = 'white')
)

# glog01

ggsave(filename = file.path(params$dir_out_img, "plog21_01.png"),
#        width = 9,
#        height = 6,
       plot = glog01)

# ------------------------------------------------------------------------------

# PLOT 01 : DIAG BARRE PIND21

dtgind01 = 
    nbind21 |> 
    select(REGION, eff) |> 
    left_join(y = co_reg, by = c("REGION" = "REG")) |> 
    relocate(LIBELLE, .after = REGION) |> 
    arrange(desc(eff))

myorder = 
    dtgind01 |> 
    arrange(desc(eff)) |> 
    pull(LIBELLE)

dtgind01 =
    dtgind01 |> 
    mutate(LIBELLE = factor(LIBELLE,
                           levels = rev(myorder),
                           ordered = TRUE))

gind01 = 
  ggplot(dtgind01,
         aes(x = eff,
             y = LIBELLE)) +
  geom_bar(stat = "identity",
           width = 1,
           color = "white") +
  scale_x_continuous(expand = expansion(mult = c(0, .15)),
                     labels = function(x) format(x, big.mark = " ", scientific = FALSE)) +
  labs(title = paste0("Individus par région"),
       x = "", y = "",
       subtitle = "au 31/12/2021",
       caption = paste0(
         "Source : Insee, pind 21",
         "\n",
         "Métadonnées : ", rmesoperationRP21)) +
  theme_minimal() +
  theme(
    plot.title = element_text(size = 12),
    plot.caption = element_text(hjust = 0),
    plot.background = element_rect(fill = 'white', colour = 'white')
)

# gind01

ggsave(filename = file.path(params$dir_out_img, "pind21_01.png"),
#        width = 9,
#        height = 6,
       plot = gind01)

# ------------------------------------------------------------------------------
# ------------------------------------------------------------------------------

# MAPS

dtg01 =
    regFM |> 
    left_join(y = nbind21, by = c("code_insee" = "REGION"))

gmap01 = 
  ggplot() +
  geom_sf(data = dtg01, aes(fill = fd1)) +
  geom_sf_text(data = regFM, aes(label = nom_officiel), size = 2.5) +
  coord_sf(datum = NA,
           expand = FALSE) +
  labs(title = paste0("Régions de france métro"),
       x = "", y = "", fill = "",
       subtitle = "au 31/12/2026",
       caption = paste0(
         "Source : IGN ®, Insee"
         )) +
#   theme_minimal() +
  theme_void() +
  theme(
        plot.title = element_text(size = 12),
        plot.background = element_rect(fill = 'white', colour = 'white'),
        plot.margin = margin(0, 0, 0, 0),
        plot.caption = element_text(hjust = 0,
                                    colour = "grey50",
                                    size = 8),
        title = element_text(hjust = 1, colour = "grey20", size = 40),
        legend.key = element_rect(fill = NA, colour = NA, linewidth = 30),
        legend.key.size = unit(1.5, "lines"),
#         legend.position = "top",
        legend.text = element_text(colour = "grey20", size = 10))

# gmap01

ggsave(filename = file.path(params$dir_out_img, "map_01.png"),
       width = 6,
       height = 6,
       plot = gmap01)

gmap02 =
  ggplot() +
  geom_sf(data = depFM, fill = "lightblue") +
  coord_sf(datum = NA,
           expand = FALSE) +
  labs(title = paste0("Départements de france métro"),
       x = "", y = "",
       subtitle = "au 31/12/2026",
       caption = paste0(
         "Source : IGN ®, Insee"
         )) +
  theme_void() +
  theme(
        plot.title = element_text(size = 12),
        plot.background = element_rect(fill = 'white', colour = 'white'),
        plot.margin = margin(0, 0, 0, 0),
        plot.caption = element_text(hjust = 0,
                                    colour = "grey50",
                                    size = 8),
        title = element_text(hjust = 1, colour = "grey20", size = 40),
        legend.key = element_rect(fill = NA, colour = NA, linewidth = 30),
        legend.key.size = unit(1.5, "lines"),
        legend.position = "top",
        legend.text = element_text(colour = "grey20", size = 15))

# gmap02

ggsave(filename = file.path(params$dir_out_img, "map_02.png"),
       width = 6,
       height = 6,
       plot = gmap02)
