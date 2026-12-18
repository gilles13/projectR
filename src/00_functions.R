# 00_functions
# ------------------------------------------------------------------------------

# biblio
`%||%` = function(a, b) if (is.null(a)) b else a

nettoyer_tex = function(x) {
  if (is.null(x)) return(NULL)
  x = gsub("\\\\%", "%", x)
  x = gsub("\\\\&", "&", x)
  x = gsub("\\\\_", "_", x)
  x = gsub("\\\\\\$", "$", x)
  x = gsub("\\\\#", "#", x)
  x = gsub("~", "\u00a0", x)
  x = gsub("--", "\u2013", x)
  x = gsub("\\\\(textit|emph|textbf)\\{([^}]*)\\}", "\\2", x)
  x = gsub("[{}]", "", x)
  x = gsub("\\s+", " ", x)
  trimws(x)
}

lire_bib = function(path) {
  refs = bibtex::read.bib(path, encoding = "UTF-8")
  lapply(seq_along(refs), function(i) {
    r = unclass(refs[i])[[1]]          # liste brute des champs de l'entrée i
    # g()    : champ nettoyé (texte affiché)
    # graw() : champ brut (pour url et doi)
    g = function(champ) { v = r[[champ]]; if (is.null(v)) NULL else nettoyer_tex(as.character(v)) }
    graw = function(champ) { v = r[[champ]]; if (is.null(v)) NULL else as.character(v) }
    list(
      cle         = names(refs)[i],
      author      = paste(format(refs[i]$author, include = c("given", "family")),
                          collapse = " and "),
      year        = g("year"),
      title       = g("title"),
      journal     = g("journal"),
      booktitle   = g("booktitle"),
      publisher   = g("publisher"),
      institution = g("institution"),
      volume      = g("volume"),
      pages       = g("pages"),
      abstract    = g("abstract"),
      url         = graw("url"),
      doi         = graw("doi")
    )
  })
}

# formater le champ auteurs
formater_auteurs = function(a) {
  if (is.null(a) || a == "") return("")
  aut = trimws(strsplit(a, "\\s+and\\s+")[[1]])
  if (length(aut) > 2)
    paste0(paste(aut[-length(aut)], collapse = ", "), " et ", aut[length(aut)])
  else paste(aut, collapse = " et ")
}

ref_html = function(r) {
  url = r$url
  if (is.null(url) && !is.null(r$doi))
    url = paste0("https://doi.org/", sub("^https?://(dx\\.)?doi\\.org/", "", r$doi))
  titre = if (!is.null(url))
    tags$a(href = url, target = "_blank", rel = "noopener noreferrer", r$title) else r$title
  support = r$journal %||% r$booktitle %||% r$publisher %||% r$howpublished
  details = paste(c(support,
                     if (!is.null(r$volume)) paste0("vol. ", r$volume),
                     if (!is.null(r$pages))  paste0("p. ", gsub("--", "–", r$pages))),
                   collapse = ", ")
  tags$li(id = r$cle,
          formater_auteurs(r$author), " (", r$year %||% "s.d.", "). ",
          titre, ". ", tags$em(details), ".")
}

bibliographie = function(path, trier = TRUE) {
  refs = lire_bib(path)
  if (trier) {
    ord = order(vapply(refs, function(r) tolower(r$author %||% ""), ""),
                 vapply(refs, function(r) r$year %||% "", ""))
    refs = refs[ord]
  }
  tags$ol(class = "biblio", lapply(refs, ref_html))
}

# Une référence = une box (titre cliquable, auteurs, année, support, résumé)
ref_box = function(r) {
  url = (r$url %||% if (!is.null(r$doi))
            paste0("https://doi.org/", sub("^https?://(dx\\.)?doi\\.org/", "", r$doi)))
  titre = if (!is.null(url))
    tags$a(href = url, target = "_blank", rel = "noopener noreferrer", r$title) else r$title
  support = r$journal %||% r$booktitle %||% r$publisher %||% r$institution
  div(class = "box ref-box", id = r$cle, style = "flex-grow:1",
      h3(titre),
      div(class = "ref-meta",
          formater_auteurs(r$author), " (", r$year %||% "s.d.", ")",
          if (!is.null(support)) tagList(" · ", tags$em(support))),
      div(class = "ref-abstract",
          if (!is.null(r$abstract)) r$abstract else em("Pas de résumé.")))
}

# Grille de boîtes : n références, ncol colonnes
biblio_grid = function(path, n = 4, ncol = 2) {
  refs   = head(lire_bib(path), n)
  boxes  = lapply(refs, ref_box)
  lignes = split(boxes, ceiling(seq_along(boxes) / ncol))
  tagList(lapply(lignes, function(l)
    do.call(row, c(lapply(l, function(b) col(b, w = 12 / ncol)), list(h = 1)))))
}

# ------------------------------------------------------------------------------

# substr from right
substrRight = function(x, n){
  substr(x, nchar(x)-n+1, nchar(x))
}

# profil lignes / colonnes
mprof = function(x, denom = "col", sens = c("row", "col"), digits = 0, ...) { 
  x |> 
    janitor::adorn_totals(sens, ...) |> 
    janitor::adorn_percentages(denominator = denom) |> 
    dplyr::mutate( 
      dplyr::across(tidyselect::where(is.numeric), \(x) x * 100), 
      dplyr::across(tidyselect::where(is.numeric), \(x) round(x, digits = digits))) 
}

# tableau rapide
mkable = function(x, ...) {
  x |> knitr::kable(format.args = list(big.mark = " "), ...)
}

# totaux
tot = function(x, where = c("row", "col"), ...) {
  x |> janitor::adorn_totals(where = where, ...)
}

# arrondir méthode excel
round2 = function(x, n) {
  posneg = sign(x)
  z = abs(x)*10^n
  z = z + 0.5 + sqrt(.Machine$double.eps)
  z = trunc(z)
  z = z/10^n
  z*posneg
}

# ouvrir un fichier
ouvrir_fichier = function(path) {
  path = normalizePath(path, mustWork = TRUE)
  sys = Sys.info()[["sysname"]]
  if (sys == "Windows") {
    shell.exec(path)
  } else if (sys == "Darwin") {
    system2("open", shQuote(path), wait = FALSE)
  } else {
    system2("xdg-open", shQuote(path), wait = FALSE,
            stdout = FALSE, stderr = FALSE)
  }
  invisible(path)
}

# ------------------------------------------------------------------------------

# compter les bits
count_bits <- function(n)
{
  count = vector("integer", length(n))
  while(any(n) > 0) {
    count[n>0] = count[n>0] + 1
    n[n>0] = bitwAnd(n[n>0], n[n>0]-1)
  }
  count
}

# numéro de groupe
group_num <- function(x)
{
  ret = 0
  for (i in 1:length(x)) {
    # On décale à gauche
    ret = bitwShiftL(ret, 1)
    if (x[i]) {
      ret = bitwOr(ret, 1L)
      # et on met le dernier bit à 1 si TRUE
    }
  }
  2 ** length(x) - ret - 1
}

# ------------------------------------------------------------------------------

# pour légende graphique ggplot2
draw_key_fleche = function(data, params, size) {
    grid::segmentsGrob(
    x0 = 0.1, y0 = 0.5, x1 = 0.9, y1 = 0.5,
    gp = grid::gpar(
      col      = alpha(data$colour %||% "black", data$alpha),
      fill     = alpha(data$colour %||% "black", data$alpha),
      lwd      = (data$linewidth %||% 0.5) * .pt,
      lineend  = "butt",
      linejoin = "mitre"),
    arrow = arrow(length = unit(3, "mm"), angle = 25, type = "closed")
  )
}

# ------------------------------------------------------------------------------
# BUILD FLEXDASHBOARD
# ------------------------------------------------------------------------------
 
# --- Contenu -----------------------------------------------------------
# Texte / markdown -> HTML (commonmark ou markdown si disponibles, sinon <pre>)
md_file = function(path) {
  if (!file.exists(path)) return(p(em("Fichier introuvable : ", path)))
  txt = paste(readLines(path, encoding = "UTF-8", warn = FALSE), collapse = "\n")
  if (grepl("\\.md$", path, ignore.case = TRUE)) {
    if (requireNamespace("commonmark", quietly = TRUE))
      return(HTML(commonmark::markdown_html(txt)))
    if (requireNamespace("markdown", quietly = TRUE))
      return(HTML(markdown::mark_html(text = txt, template = FALSE)))
  }
  tags$pre(txt)
}

md_colonnes = function(path, n = 3, gap = "32px", regle = TRUE) {
  div(class = paste(c("md-colonnes", if (regle) "avec-regle"), collapse = " "),
      style = paste0("column-count:", n, ";column-gap:", gap, ";"),
      md_file(path))
}

ft_html = function(ft) htmltools_value(ft)

# Graphique (base R ou ggplot) -> <img> en base64
plot_html = function(expr, width = 700, height = 400, res = 100) {
  f = tempfile(fileext = ".png"); on.exit(unlink(f))
  png(f, width = width, height = height, res = res)
  r = eval.parent(substitute(expr))
  if(inherits(r, "ggplot")) print(r)
  dev.off()
  tags$img(src = base64enc::dataURI(file = f, mime = "image/png"),
           style = "max-width:100%;height:auto;")
}

# Graphique ggplot -> SVG en ligne, s'étire à 100 % de la largeur du conteneur
plot_full = function(p, width = 10, height = 6) {
  f = tempfile(fileext = ".svg"); on.exit(unlink(f))
  svg(f, width = width, height = height)        # dimensions en pouces
  print(p)
  dev.off()
  svg_txt <- paste(readLines(f, warn = FALSE), collapse = "\n")
  div(class = "plot-full", HTML(svg_txt))
}

plot_full_png = function(p, width = 1600, height = 900, res = 150) {
  f = tempfile(fileext = ".png"); on.exit(unlink(f))
  png(f, width = width, height = height, res = res)
  print(p); dev.off()
  div(class = "plot-full",
      tags$img(src = base64enc::dataURI(file = f, mime = "image/png")))
}

# Sorties consoles
sortie_print = function(x) {
  tags$pre(paste(capture.output(print(x)), collapse = "\n"))
}

# Un lien cliquable (s'ouvre dans un nouvel onglet)
lien = function(url, texte = url)
  tags$a(href = url, texte, target = "_blank", rel = "noopener noreferrer")

# Liste de liens, les uns sous les autres
# urls : vecteur (ou liste) d'URL ; textes : libellés optionnels (même longueur)
liens = function(urls, textes = NULL) {
  urls = unlist(urls, use.names = FALSE)
  if(is.null(textes)) textes = urls
  tags$ul(class = "liens",
          Map(function(u, t) tags$li(lien(u, t)), urls, textes) |> unname())
}

# Image locale embarquée en base64 (HTML autonome)
image_emb = function(path, alt = "", width = "100%", legende = NULL) {
  if (!file.exists(path)) return(p(em("Image introuvable : ", path)))
  ext  = tolower(tools::file_ext(path))
  mime = switch(ext,
    png = "image/png", jpg = , jpeg = "image/jpeg", gif = "image/gif",
    svg = "image/svg+xml", webp = "image/webp", "application/octet-stream")
  src = base64enc::dataURI(file = path, mime = mime)
  tags$figure(class = "figure",
    tags$img(src = src, alt = alt, style = paste0("max-width:", width, ";height:auto;")),
    if (!is.null(legende)) tags$figcaption(legende))
}

# Image distante (URL) : non embarquée, nécessite une connexion
image_url = function(url, alt = "", width = "100%", legende = NULL)
  tags$figure(class = "figure",
    tags$img(src = url, alt = alt, style = paste0("max-width:", width, ";height:auto;")),
    if (!is.null(legende)) tags$figcaption(legende))

# Plusieurs images côte à côte ; elles se partagent la largeur de la box
images_row = function(paths, height = "100px", gap = "2px",
                       align = c("left", "center", "right"), alts = NULL) {
  align = match.arg(align)
  just  = c(left = "flex-start", center = "center", right = "flex-end")[[align]]
  if (is.null(alts)) alts = basename(paths)
  imgs = Map(function(p, a) {
    ext = tolower(tools::file_ext(p))
    mime = switch(ext, png = "image/png", jpg = , jpeg = "image/jpeg",
                   gif = "image/gif", svg = "image/svg+xml",
                   webp = "image/webp", "application/octet-stream")
    tags$img(src = base64enc::dataURI(file = p, mime = mime), alt = a,
             style = paste0("display:block;margin:0;padding:0;height:", height,
                            ";width:auto;max-width:none;flex:0 0 auto;"))
  }, paths, alts)
  div(style = paste0("display:flex;flex-wrap:wrap;align-items:flex-start;",
                     "justify-content:", just, ";gap:", gap, ";"),
      unname(imgs))
}

# Icône issue d'un fichier image (logo, png, svg...)
icone_fichier = function(path, taille = "44px") {
  ext  = tolower(tools::file_ext(path))
  mime = switch(ext, svg = "image/svg+xml", jpg = , jpeg = "image/jpeg", "image/png")
  tags$img(src = base64enc::dataURI(file = path, mime = mime),
           style = paste0("width:", taille, ";height:", taille, ";object-fit:contain;"))
}

# Répartit une liste de KPI en lignes de ncol éléments
kpi_lignes = function(kpis, ncol = 3) {
  groupes = split(kpis, ceiling(seq_along(kpis) / ncol))
  unname(lapply(groupes, function(g)
    do.call(row, c(lapply(g, function(k) col(k, w = 12 / ncol)),
                   list(h = 1)))))
}

tab_2col = function(kpis_g, bloc_g, kpi_d, bloc_d,
                    w = c(8, 4),          # largeurs des 2 colonnes (sur 12)
                    ncol = 3,             # KPI par ligne, colonne de gauche
                    h_g = c(1, 3),        # hauteurs relatives, colonne de gauche
                    h_d = c(1, 5)) {      # hauteurs relatives, colonne de droite
  row(h = 1,
    col(w = w[1],
      row(h = h_g[1], do.call(col, c(kpi_lignes(kpis_g, ncol), list(w = 12)))),
      row(h = h_g[2], col(bloc_g, w = 12))),
    col(w = w[2],
      row(h = h_d[1], col(kpi_d, w = 12)),
      row(h = h_d[2], col(bloc_d, w = 12))))
}

# KPI avec icône : label, valeur, détail optionnel
kpi_icone = function(label, value, icone, color = "#28a745",
                      detail = NULL, detail_color = color, url = NULL) {
  cliquable(
  div(class = "kpi kpi-icone", style = paste0("border-left:6px solid ", color),
      div(class = "kpi-texte",
          div(class = "kpi-label", label),
          div(class = "kpi-value", value),
          if (!is.null(detail))
            div(class = "kpi-detail",
                style = paste0("color:", detail_color), detail)),
      div(class = "kpi-icone-img", style = paste0("color:", color), icone)),
  url
  )
}


# --- Widgets -----------------------------------------------------------
kpi = function(label, value, color = "#2c7be5", url = NULL) {
  cliquable(
  div(class = "kpi", style = paste0("border-left:6px solid ", color),
      div(class = "kpi-label", label), div(class = "kpi-value", value))
  )

}

jauge = function(valeur, max = 100, color = "#2c7be5") {
  pct = round(100 * valeur / max)
  div(class = "jauge",
      div(class = "jauge-bar",
          style = sprintf("width:%d%%;background:%s", pct, color), paste0(pct, " %")))
}

# --- Enveloppe cliquable -----------------------------------------------
# Enveloppe un élément dans un lien couvrant toute la carte
cliquable = function(x, url = NULL, nouvel_onglet = TRUE) {
  if (is.null(url) || is.na(url) || url == "") return(x)
  tags$a(href = url, class = "kpi-lien",
         target = if (nouvel_onglet) "_blank",
         rel = if (nouvel_onglet) "noopener noreferrer",
         x)
}

# --- Positionnement ----------------------------------------------------
# box : titre, contenu défilant, hauteur relative (h), mode bord à bord (flush)
box = function(..., title = NULL, h = 1, flush = FALSE, class = NULL,
                content_class = NULL, pos = c("center", "left", "right"), 
                url = NULL) {
  pos = match.arg(pos)
  b = div(class = paste(c("box", if (flush) "flush", class), collapse = " "),
      style = paste0("flex-grow:", h),
      if (!is.null(title)) h3(title),
      div(class = paste(c("box-contenu", paste0("pos-", pos), content_class), collapse = " "), ...))
  cliquable(b, url)
}

# col : n colonnes sur 12 ; les box empilées se partagent la hauteur selon leur h
col = function(..., w = 12)
  div(class = "col", style = paste0("grid-column: span ", w), ...)

# row : ligne de la grille ; h = poids relatif de la hauteur dans l'onglet
row = function(..., h = 1)
  div(class = "row", style = paste0("flex-grow:", h), ...)

# --- Onglets -----------------------------------------------------------

make_tabs = function(tabs, scroll = character()) {
  ids = paste0("tab-", seq_along(tabs))
  btns = Map(function(id, nm, i)
    tags$button(class = paste("tab-btn", if (i == 1) "active"), `data-target` = id, nm),
    ids, names(tabs), seq_along(tabs))
  panels <- Map(function(id, nm, content, i)
    div(id = id,
        class = paste(c("tab-panel", if (i == 1) "active",
                        if (nm %in% scroll) "scroll"), collapse = " "),
        content),
    ids, names(tabs), tabs, seq_along(tabs))
  tagList(div(class = "tab-bar", unname(btns)), unname(panels))
}

build_dashboard = function(tabs,
                           file = "output/dashboard.html",
                           css_file = "input/css1.css",
                           js_file  = "input/tabs.js",
                           title = "Tableau de bord") {
    lire = function(f) paste(readLines(f, encoding = "UTF-8", warn = FALSE), collapse = "\n")
    page = tags$html(lang = "fr",
    tags$head(tags$meta(charset = "utf-8"), tags$title(title),
              tags$style(HTML(lire(css_file)))),
    tags$body(tags$header(h1(title)), make_tabs(tabs),
              tags$script(HTML(lire(js_file)))))
    dir.create(dirname(file), showWarnings = FALSE, recursive = TRUE)
    save_html(page, file, libdir = "lib")
    invisible(file)
}
