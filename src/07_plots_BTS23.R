# 07_plots
# ------------------------------------------------------------------------------

# PLOT 01 : DIAG CIRCULAIRE (PIE PLOT)

dtg01 =
    nbap23 |> 
    dplyr::filter(REGT == params$region) |> 
    pivot_longer(cols = c(FPE, FPH, FPT))

# Basic piechart

gbts01 =
    ggplot(dtg01, aes(x = "", y = value, fill = name)) +
    geom_bar(stat = "identity", width = 1, color = "white") +
    coord_polar("y", start = 0) +
    theme_void() +
    geom_text(aes(label = name), position = position_stack(vjust = 0.5)) +
    scale_fill_brewer(palette = "Set1") +
    labs(title = paste0("Agents publics en ", params$libreg),
         x = "", y = "",
         subtitle = "au 31/12/2023",
         caption = paste0(
                          "Source : Insee, BTS 23",
                          "\n",
                          "Métadonnées : ", rmesoperationBTS23)) +
    theme(
          plot.title = element_text(size = 12),
          plot.caption = element_text(hjust = 0),
          plot.background = element_rect(fill = 'white', colour = 'white')
    )

ggsave(filename = file.path(params$dir_out_img, "bts23_01.png"),
       width = 6,
       height = 6,
       plot = gbts01)
