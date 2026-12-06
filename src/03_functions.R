# 03_functions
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
 
library(flextable)
library(htmltools)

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

# --- Widgets -----------------------------------------------------------
kpi = function(label, value, color = "#2c7be5")
  div(class = "kpi", style = paste0("border-left:6px solid ", color),
      div(class = "kpi-label", label), div(class = "kpi-value", value))

jauge = function(valeur, max = 100, color = "#2c7be5") {
  pct = round(100 * valeur / max)
  div(class = "jauge",
      div(class = "jauge-bar",
          style = sprintf("width:%d%%;background:%s", pct, color), paste0(pct, " %")))
}

# --- Positionnement ----------------------------------------------------
# box() : carte avec titre optionnel
box = function(..., title = NULL)
  div(class = "box", if (!is.null(title)) h3(title), ...)

# col() : élément occupant n colonnes sur 12 ; row() : ligne de la grille
col = function(..., w = 12) div(class = "col", style = paste0("grid-column: span ", w), ...)
row = function(...) div(class = "row", ...)

# --- Onglets -----------------------------------------------------------
make_tabs = function(tabs) {
  ids = paste0("tab-", seq_along(tabs))
  btns = Map(function(id, nm, i)
    tags$button(class = paste("tab-btn", if (i == 1) "active"), `data-target` = id, nm),
    ids, names(tabs), seq_along(tabs))
  panels = Map(function(id, content, i)
    div(id = id, class = paste("tab-panel", if (i == 1) "active"), content),
    ids, tabs, seq_along(tabs))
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
    save_html(page, file)
    invisible(file)
}

