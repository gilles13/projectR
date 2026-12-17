# 07_plots
# ------------------------------------------------------------------------------

# PLOT 01 : DIAG CIRCULAIRE (PIE PLOT)

dtg01 =
    eec25txchom |> 
    pivot_longer(cols = everything()) |> 
    filter(name != "tx_chom")

geec01 =
  ggplot(dtg01,
         aes(x = name,
             y = value)) +
  geom_bar(stat = "identity",
           width = 1,
           color = "white") +
  scale_y_continuous(expand = expansion(mult = c(0, .05)),
                     labels = function(x) format(x, big.mark = " ", scientific = FALSE)) +
  labs(title = paste0("Actifs, chômeurs, inactifs"),
       x = "", y = "",
       subtitle = "au 31/12/2025",
       caption = paste0(
         "Source : Insee, EEC 25",
         "\n",
         "Métadonnées : ", rmesoperationEEC25)) +
  theme_minimal() +
  theme(
    plot.title = element_text(size = 12),
    plot.caption = element_text(hjust = 0),
    plot.background = element_rect(fill = 'white', colour = 'white')
)

ggsave(filename = file.path(params$dir_out_img, "eec25_01.png"),
       width = 6,
       height = 6,
       plot = geec01)
