library("lorem")

# Générer 10 mots
ipsum_words(10)
# Générer 5 phrases
ipsum(sentences = 5)
# Générer 3 paragraphes
paste0(ipsum(paragraphs = 3))
writeLines(
  text = paste0(ipsum(paragraphs = 25)),
  con = file.path(params$dir_in, "texte.md"),
  sep = "\n\n"
)
