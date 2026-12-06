render_report = function(region) {
  rmarkdown::render(
    input = file.path(params$dir_templates, "template1.Rmd"), 
    params = list(region = region),
    output_file = file.path(paste0("../../output/docs/report_", region, ".pdf"))
  )
}

render_report(region = params$region)

ouvrir_fichier(file.path(params$dir_out_docs, 
                         paste0("report_", params$region, ".pdf")))

# listreg = 
#     df |> 
#     dplyr::distinct(region) |> 
#     dplyr::pull()
# 
# for(i in listreg) {
#   render_report(i)
# }

