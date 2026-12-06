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
  labs(title = paste0("Logements par région"),
       x = "", y = "",
       subtitle = "au 31/12/2021",
       caption = paste0(
         "Source : Insee, plog ", milrp,
         "\n",
         "Métadonnées : ", rmesoperation)) +
  theme_minimal() +
  theme(
    plot.title = element_text(size = 12),
    plot.caption = element_text(hjust = 0),
    plot.background = element_rect(fill = 'white', colour = 'white')
)

# glog01

ggsave(filename = file.path(params$dir_out_img, "plog21_01.png"), plot = glog01)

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
         "Source : Insee, pind ", milrp,
         "\n",
         "Métadonnées : ", rmesoperation)) +
  theme_minimal() +
  theme(
    plot.title = element_text(size = 12),
    plot.caption = element_text(hjust = 0),
    plot.background = element_rect(fill = 'white', colour = 'white')
)

# gind01

ggsave(filename = file.path(params$dir_out_img, "pind21_01.png"), plot = gind01)

# ------------------------------------------------------------------------------


