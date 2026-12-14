# 20_dwl
# ------------------------------------------------------------------------------

library("httr2")
library("xml2")

base = "https://www.insee.fr"
ua = "Mozilla/5.0 (X11; Linux x86_64; rv:128.0) Gecko/20100101 Firefox/128.0"
dir.create("cache", showWarnings = FALSE)

# ---------- 1. liste des études d'une collection (séquentiel, 1 requête) ----------
liste_collection = function(id) {
  doc = request(sprintf("%s/fr/plan-du-site/collection/%s", base, id)) |>
    req_user_agent(ua) |> req_retry(max_tries = 3) |> req_perform() |>
    resp_body_string(encoding = "UTF-8") |> read_html()
  href = trimws(xml_attr(xml_find_all(doc, "//a[contains(@href,'/fr/statistiques/')]"), "href"))
  href = href[grepl("^(https://www\\.insee\\.fr)?/fr/statistiques/[0-9]+$", href)]
  href = ifelse(startsWith(href, "/"), paste0(base, href), href)
  unique(href)
}

# ---------- 2. téléchargement parallèle avec cache disque ----------
telecharger = function(urls, dossier = "cache", max_active = 8) {
  chemins = file.path(dossier, paste0(sub(".*/", "", urls), ".html"))
  a_faire = !file.exists(chemins)
  message(sum(a_faire), " pages à télécharger, ", sum(!a_faire), " déjà en cache")
  if (any(a_faire)) {
    reqs = lapply(urls[a_faire], function(u) {
      request(u) |> req_user_agent(ua) |> req_timeout(60)
    })
    resps = req_perform_parallel(reqs, max_active = max_active,
                                 on_error = "continue", progress = TRUE)
    cibles = chemins[a_faire]
    for (k in seq_along(resps)) {
      r = resps[[k]]
      if (inherits(r, "httr2_response") && resp_status(r) == 200) {
        writeLines(resp_body_string(r, encoding = "UTF-8"), cibles[k], useBytes = TRUE)
      }
    }
  }
  chemins[file.exists(chemins)]
}

# ---------- 3. extraction depuis le cache ----------
mois = "janvier|février|mars|avril|mai|juin|juillet|août|septembre|octobre|novembre|décembre"

extraire_auteurs = function(doc) {
  n = xml_find_all(doc, "//*[contains(normalize-space(.), 'Publication rédigée par')
                          and not(.//*[contains(normalize-space(.), 'Publication rédigée par')])]")
  if (length(n) > 0) {
    s = gsub("\\s+", " ", gsub("\u00a0", " ", xml_text(n[[1]])))
    s = sub("^.*Publication rédigée par ?:", "", s)
    s = sub(" ?(Sommaire|Résumé|Sources|Définitions|Pour en savoir plus|Méthodologie|Institut national).*$", "", s)
    s = trimws(gsub("\\s*\\(Insee\\)", "", s))
    if (nchar(s) > 0) return(s)
  }
  h1 = xml_find_first(doc, "//h1")
  if (!inherits(h1, "xml_missing")) {
    suiv = xml_find_all(h1, "following::*[self::p or self::div][position() <= 6]")
    for (x in suiv) {
      s = trimws(gsub("\\s+", " ", gsub("\u00a0", " ", xml_text(x))))
      if (nchar(s) > 0 && nchar(s) < 200 && grepl("\\(Insee\\)", s)) {
        return(trimws(gsub("\\s*\\(Insee\\)", "", s)))
      }
    }
  }
  NA_character_
}

parse_fichier = function(chemin) {
  doc = read_html(chemin, encoding = "UTF-8")
  # titre
  t = trimws(gsub("\\s+", " ", xml_text(xml_find_first(doc, "//title"))))
  parts = strsplit(t, " - ", fixed = TRUE)[[1]]
  numero = NA_character_
  if (length(parts) >= 3) {
    collection = trimws(parts[length(parts) - 1])
    numero = trimws(parts[length(parts)])
    etude = trimws(paste(parts[seq_len(length(parts) - 2)], collapse = " - "))
  } else {
    collection = NA_character_
    etude = t
  }
  txt = gsub("\\s+", " ", gsub("\u00a0", " ", xml_text(xml_find_first(doc, "//body"))))
  # repli : "n° 85" / "N°8" / "No 85" dans l'en-tête de la page
  if (is.na(numero) || !grepl("^[0-9]+$", numero)) {
    m = regmatches(txt, regexpr("(n°|N°|No|Nº)\\s*[0-9]+", txt))
    numero = if (length(m) == 1) sub("^\\D+", "", m) else NA_character_
  }
  # sigle : initiales de "Insee Analyses" -> IA, "Insee Flash" -> IF, etc.
  sigle = NA_character_
  if (!is.na(collection)) {
    mots = strsplit(collection, " ")[[1]]
    sigle = toupper(paste(substr(mots[1:min(2, length(mots))], 1, 1), collapse = ""))
  }
  ref = if (!is.na(sigle) && !is.na(numero)) paste(sigle, numero) else NA_character_
  # année : "Paru le jj/mm/aaaa", sinon "<mois> aaaa" de l'en-tête
  annee = NA_character_
  p = regexpr("Paru le", txt)
  if (p > 0) {
    s = substr(txt, p, p + 80)
    d = regmatches(s, regexpr("[0-9]{2}/[0-9]{2}/[0-9]{4}", s))
    if (length(d) == 1) annee = substr(d, 7, 10)
  }
  if (is.na(annee)) {
    m = regmatches(txt, regexpr(paste0("(", mois, ")\\s+(19|20)[0-9]{2}"), txt, ignore.case = TRUE))
    if (length(m) == 1) annee = sub("^.*\\s", "", m)
  }
  data.frame(id = sub("\\.html$", "", basename(chemin)),
             collection = collection, annee = annee,
             numero = numero, ref = ref,
             auteurs = extraire_auteurs(doc), etude = etude,
             stringsAsFactors = FALSE)
}

# ---------- 4. exécution ----------

# col 31 : insee analyse paca
# col 112 : insee flash paca
# col 85 : insee dossier paca
# col 116 : insee premiere
# urls = unique(unlist(lapply(c("31", "112", "85"), liste_collection)))
urls = unique(unlist(lapply(c("116"), liste_collection)))
chemins = telecharger(urls, max_active = 8)

res = lapply(chemins, function(f) {
  tryCatch(parse_fichier(f), error = function(e) {
    message("échec parsing : ", f, " (", conditionMessage(e), ")"); NULL
  })
})

# publipaca = do.call(rbind, res)
publiinseeprem = do.call(rbind, res)

# table(publipaca$annee, useNA = "ifany")
table(publiinseeprem$annee, useNA = "ifany")

# publipaca |> 
publiinseeprem |> 
    dplyr::as_tibble() |> 
    dplyr::arrange(desc(annee), desc(numero)) |> 
    tidyr::separate(ref, into = c("coll", "num"), sep = " ") |> 
    dplyr::select(-num) |> 
    print(n = 50)

# publipaca |> 
publiinseeprem |> 
    dplyr::as_tibble() |> 
    dplyr::arrange(desc(annee), desc(numero)) |> 
    tidyr::separate(ref, into = c("coll", "num"), sep = " ") |> 
    dplyr::select(-num) |> 
#     write.csv2(file.path(params$dir_out, "publipaca.csv"), row.names = F)
    write.csv2(file.path(params$dir_out, "publiinseeprem.csv"), row.names = F)
