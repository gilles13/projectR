library(flextable)
library(htmltools)

# --- Markdown -> HTML --------------------------------------------------
md_to_html <- function(path) {
  if (!file.exists(path)) return(div(class = "box", "Fichier introuvable : ", path))
  txt <- paste(readLines(path, encoding = "UTF-8", warn = FALSE), collapse = "\n")
  if (requireNamespace("commonmark", quietly = TRUE)) {
    HTML(commonmark::markdown_html(txt))
  } else if (requireNamespace("markdown", quietly = TRUE)) {
    HTML(markdown::mark_html(text = txt, template = FALSE))
  } else {
    tags$pre(txt)   # repli : texte brut si aucun convertisseur n'est disponible
  }
}

# --- Briques de mise en page -------------------------------------------
box   <- function(title, ...) div(class = "box", h3(title), ...)
grid  <- function(..., cols = "repeat(auto-fit, minmax(320px, 1fr))")
  div(class = "grid", style = paste0("grid-template-columns:", cols), ...)

kpi <- function(label, value, color = "#2c7be5")
  div(class = "kpi", style = paste0("border-left:6px solid ", color),
      div(class = "kpi-label", label), div(class = "kpi-value", value))

jauge <- function(valeur, max = 100, color = "#2c7be5") {
  pct <- round(100 * valeur / max)
  div(class = "jauge",
      div(class = "jauge-bar", style = sprintf("width:%d%%;background:%s", pct, color),
          paste0(pct, " %")))
}

ft_html <- function(ft) htmltools_value(ft)

# Graphique base R / ggplot -> <img> base64 (autonome)
plot_html <- function(expr, width = 600, height = 350) {
  f <- tempfile(fileext = ".png")
  png(f, width = width, height = height, res = 100)
  r <- eval.parent(substitute(expr))
  if (inherits(r, "ggplot")) print(r)
  dev.off()
  tags$img(src = knitr::image_uri(f), style = "max-width:100%;")
}

# --- Onglets -----------------------------------------------------------
make_tabs <- function(tabs) {
  ids <- paste0("tab-", seq_along(tabs))
  btns <- unname(Map(function(id, nm, i)
    tags$button(class = paste("tab-btn", if (i == 1) "active"),
                `data-target` = id, nm),
    ids, names(tabs), seq_along(tabs)))
  panels <- unname(Map(function(id, content, i)
    div(id = id, class = paste("tab-panel", if (i == 1) "active"), content),
    ids, tabs, seq_along(tabs)))
  tagList(div(class = "tab-bar", btns), panels)
}

css <- "
body{font-family:system-ui,sans-serif;margin:0;background:#f4f6f9;color:#222}
header{background:#1f2d3d;color:#fff;padding:14px 24px}
.tab-bar{display:flex;gap:4px;background:#fff;padding:0 24px;border-bottom:1px solid #ddd}
.tab-btn{border:0;background:none;padding:12px 18px;cursor:pointer;font-size:15px}
.tab-btn.active{border-bottom:3px solid #2c7be5;font-weight:600}
.tab-panel{display:none;padding:24px}.tab-panel.active{display:block}
.grid{display:grid;gap:16px;margin-bottom:16px}
.box{background:#fff;border-radius:8px;padding:16px;box-shadow:0 1px 3px #0002;overflow-x:auto}
.box h3{margin-top:0;font-size:16px}
.kpi{background:#fff;border-radius:8px;padding:14px 16px;box-shadow:0 1px 3px #0002}
.kpi-label{color:#666;font-size:13px}.kpi-value{font-size:28px;font-weight:700}
.jauge{background:#e9ecef;border-radius:6px;height:24px;overflow:hidden}
.jauge-bar{height:100%;color:#fff;text-align:center;line-height:24px;font-size:13px}
"
js <- "
document.querySelectorAll('.tab-btn').forEach(function(b){
  b.addEventListener('click',function(){
    document.querySelectorAll('.tab-btn,.tab-panel').forEach(function(e){e.classList.remove('active')});
    b.classList.add('active');
    document.getElementById(b.dataset.target).classList.add('active');
  });
});"

build_dashboard <- function(tabs, file = "output/dashboard.html", title = "Tableau de bord") {
  page <- tags$html(lang = "fr",
    tags$head(tags$meta(charset = "utf-8"), tags$title(title), tags$style(HTML(css))),
    tags$body(tags$header(h1(title)), make_tabs(tabs), tags$script(HTML(js))))
  dir.create(dirname(file), showWarnings = FALSE, recursive = TRUE)
  save_html(page, file)
  invisible(file)
}
