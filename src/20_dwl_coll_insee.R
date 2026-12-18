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

mois_fr = c("janvier","février","mars","avril","mai","juin","juillet",
            "août","septembre","octobre","novembre","décembre")

nettoyer = function(x) trimws(gsub("\\s+", " ", gsub("\u00a0", " ", x)))

# --- extraire auteur ---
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

# --- date complète (ISO) ---
extraire_date = function(txt) {
  p = regexpr("Paru le", txt)
  if (p > 0) {
    s = substr(txt, p, p + 80)
    d = regmatches(s, regexpr("[0-9]{2}/[0-9]{2}/[0-9]{4}", s))
    if (length(d) == 1) return(format(as.Date(d, format = "%d/%m/%Y"), "%Y-%m-%d"))
  }
  # repli : "Juin 2023" (en-tête) -> 1er du mois
  m = regmatches(txt, regexpr(paste0("(", paste(mois_fr, collapse = "|"), ")\\s+(19|20)[0-9]{2}"),
                              txt, ignore.case = TRUE))
  if (length(m) == 1) {
    mm = match(tolower(sub("\\s.*$", "", m)), mois_fr)
    aa = sub("^.*\\s", "", m)
    return(sprintf("%s-%02d-01", aa, mm))
  }
  NA_character_
}

# --- résumé / chapo ---
extraire_resume = function(doc) {
  meta = xml_attr(xml_find_first(doc, "//meta[@name='description']"), "content")
  meta = if (is.na(meta)) NA_character_ else nettoyer(meta)

  # paragraphes situés entre le <h1> et le bloc "Paru le"
  ps = xml_find_all(doc, "//h1/following::p[following::*[contains(text(), 'Paru le')]]")
  paras = vapply(ps, function(p) nettoyer(xml_text(p)), character(1))
  paras = paras[nchar(paras) > 40 & !(grepl("\\(Insee\\)", paras) & nchar(paras) < 150)]
  chapo = if (length(paras) > 0) paste(paras, collapse = " ") else NA_character_

  list(resume_court = meta, resume = chapo)
}

# --- région : on retire "Insee Analyses", "Insee Flash", etc. ---
extraire_region = function(collection) {
  if (is.na(collection)) return(NA_character_)
  r = sub("^Insee\\s+(Analyses|Flash|Dossier|Résultats|Focus|Première|Références)\\s*", "", collection)
  if (identical(r, collection) || nchar(trimws(r)) == 0) NA_character_ else trimws(r)
}

parse_fichier = function(chemin) {
  doc = read_html(chemin, encoding = "UTF-8")
  t = nettoyer(xml_text(xml_find_first(doc, "//title")))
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
  txt = nettoyer(xml_text(xml_find_first(doc, "//body")))
  if (is.na(numero) || !grepl("^[0-9]+$", numero)) {
    m = regmatches(txt, regexpr("(n°|N°|No|Nº)\\s*[0-9]+", txt))
    numero = if (length(m) == 1) sub("^\\D+", "", m) else NA_character_
  }
  sigle = NA_character_
  if (!is.na(collection)) {
    mots = strsplit(collection, " ")[[1]]
    sigle = toupper(paste(substr(mots[1:min(2, length(mots))], 1, 1), collapse = ""))
  }
  date = extraire_date(txt)
  res = extraire_resume(doc)
  mk = xml_attr(xml_find_first(doc, "//meta[@name='keywords']"), "content")
  data.frame(
    id = sub("\\.html$", "", basename(chemin)),
    collection = collection,
    region = extraire_region(collection),
    numero = numero,
    ref = if (!is.na(sigle) && !is.na(numero)) paste(sigle, numero) else NA_character_,
    date = date,
    annee = substr(date, 1, 4),
    auteurs = extraire_auteurs(doc),
    etude = etude,
    resume_court = res$resume_court,
    resume = res$resume,
    mots_cles = if (is.na(mk)) NA_character_ else nettoyer(mk),
    stringsAsFactors = FALSE
  )
}

# ---------- 4. exécution ----------

# col 31 : insee analyse paca
# col 112 : insee flash paca
# col 85 : insee dossier paca
# col 116 : insee premiere
# col 1 : insee dossier
urlspaca = unique(unlist(lapply(c("31", "112", "85"), liste_collection)))
urlsip = unique(unlist(lapply(c("116"), liste_collection)))
urlsid = unique(unlist(lapply(c("1"), liste_collection)))

chemins = telecharger(urlsid, max_active = 8)

res = lapply(chemins, function(f) {
  tryCatch(parse_fichier(f), error = function(e) {
    message("échec parsing : ", f, " (", conditionMessage(e), ")"); NULL
  })
})

# publipaca = do.call(rbind, res)
# publiinseeprem = do.call(rbind, res)
publiinseedoss = do.call(rbind, res)

# table(publipaca$annee, useNA = "ifany")
# table(publiinseeprem$annee, useNA = "ifany")
table(publiinseedoss$annee, useNA = "ifany")

publiinseeprem |> 
    dplyr::as_tibble() |> 
    dplyr::arrange(desc(annee), desc(numero)) |> 
    tidyr::separate(ref, into = c("coll", "num"), sep = " ") |> 
    dplyr::select(-num) |> 
    write.csv2(file.path(params$dir_out, "publiinseeprem.csv"), row.names = F)

publipaca |> 
    dplyr::as_tibble() |> 
    dplyr::arrange(desc(annee), desc(numero)) |> 
    tidyr::separate(ref, into = c("coll", "num"), sep = " ") |> 
    dplyr::select(-num) |> 
    write.csv2(file.path(params$dir_out, "publipaca.csv"), row.names = F)

publiinseedoss |> 
    dplyr::as_tibble() |> 
    dplyr::arrange(desc(annee), desc(numero)) |> 
    tidyr::separate(ref, into = c("coll", "num"), sep = " ") |> 
    dplyr::select(-num) |> 
    write.csv2(file.path(params$dir_out, "publiinseedoss.csv"), row.names = F)
