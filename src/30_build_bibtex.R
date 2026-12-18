# ---------- 1. fonctions utilitaires ----------
# échappe les caractères spéciaux de LaTeX
esc = function(x) gsub("([&%$#_])", "\\\\\\1", x)

# champ BibTeX, omis si la valeur est vide
champ = function(nom, val) {
  if (is.null(val) || length(val) == 0 || is.na(val) || !nzchar(trimws(val))) return(NULL)
  sprintf("  %s = {%s},", nom, val)
}

formater_auteurs = function(a) {
  if (is.na(a) || !nzchar(a)) return(NA_character_)
  noms = trimws(unlist(strsplit(a, ",| et | and ")))
  noms = noms[nzchar(noms)]
  if (length(noms) == 0) return(NA_character_)
  paste(noms, collapse = " and ")
}

# ---------- 2. une entrée ----------
entree_bib = function(r, cle) {
  auteur = formater_auteurs(r$auteurs)
  if (is.na(auteur)) auteur = "{Insee}"
  # mots-clés : thème(s) si présents, sinon meta keywords
  kw = NA_character_
  if ("theme" %in% names(r) && !is.na(r$theme)) kw = gsub(" \\| ", ", ", r$theme)
  else if (!is.na(r$mots_cles)) kw = r$mots_cles
  resume = if (!is.na(r$resume)) r$resume else r$resume_court
  l = c(
    sprintf("@techreport{%s,", cle),
    champ("author", auteur),
    champ("title", paste0("{", esc(r$etude), "}")),
    champ("institution", "Insee"),
    champ("type", r$collection),
    champ("number", r$numero),
    champ("year", r$annee),
    champ("date", r$date),
    champ("location", r$region),
    champ("url", paste0("https://www.insee.fr/fr/statistiques/", r$id)),
    champ("urldate", format(Sys.Date(), "%Y-%m-%d")),
    champ("abstract", if (is.na(resume)) NA_character_ else esc(resume)),
    champ("keywords", if (is.na(kw)) NA_character_ else esc(kw))
  )
  l[length(l)] = sub(",$", "", l[length(l)])      # pas de virgule après le dernier champ
  c(l, "}")
}

# ---------- 3. génération du fichier ----------
ecrire_bib = function(df, fichier = "biblio.bib") {
  cles = make.unique(paste0("insee", df$id))       # clés uniques : insee7636058, ...
  blocs = vapply(seq_len(nrow(df)), function(i) {
    paste(entree_bib(df[i, ], cles[i]), collapse = "\n")
  }, character(1))
  con = file(fichier, open = "w", encoding = "UTF-8")
  on.exit(close(con))
  writeLines(paste(blocs, collapse = "\n\n"), con)
  message(nrow(df), " entrées écrites dans ", fichier)
  invisible(cles)
}

# ---------- 4. utilisation ----------
ecrire_bib(publipaca,
           fichier = file.path(params$dir_in, "biblioPACA.bib"))

ecrire_bib(publiinseedoss,
           fichier = file.path(params$dir_in, "biblio_insee_dossier.bib"))

# # ou pour une année seulement
# ecrire_bib(publiinseeprem[!is.na(publiinseeprem$annee) & publiinseeprem$annee == "2019", ], 
#            fichier = file.path(params$dir_out, "biblio_2019.bib"))
