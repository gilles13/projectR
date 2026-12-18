# 20_dwl
# ------------------------------------------------------------------------------

# voir aussi https://simpleicons.org/

version = "0.468.0"
archive = tempfile(fileext = ".tar.gz")
destination = "/tmp/lucide"
racineico = paste0("lucide-", version)
dossier = file.path(destination, racineico, "icons")

url = sprintf(
  "https://github.com/lucide-icons/lucide/archive/refs/tags/%s.tar.gz",
  version
)

# Téléchargement
stopifnot(system2("curl", c(
  "-fL",
  "--retry", "3",
  "--connect-timeout", "15",
  "-o", shQuote(archive),
  shQuote(url)
)) == 0L)

dir.create(destination, recursive = TRUE,
           showWarnings = FALSE)

# Extraction des SVG et de la licence uniquement
stopifnot(system2("tar", c(
  "-xzf", shQuote(archive),
  "-C", shQuote(destination),
  "--wildcards",
  shQuote(paste0(racineico, "/icons/*.svg")),
  shQuote(paste0(racineico, "/LICENSE"))
)) == 0L)

selection = grep(
  "/icons/[^/]+\\.svg$|/LICENSE$",
  fichiers, value = TRUE
)

# suppression de l'archive
unlink(archive)

icones = list.files(dossier, "\\.svg$", full.names = TRUE)

d = data.frame(
  nom = tools::file_path_sans_ext(basename(icones)),
  fichier = basename(icones),
  categorie = "Autres"
)

familles = c(
  "Fichiers et dossiers" = "^(file|folder|archive|clipboard)",
  "Statistiques et données" = "^(chart|table|database|trending|sigma)",
  "Économie et finance" = "^(euro|dollar|wallet|coins|banknote|receipt|currency|credit|piggy|percent)",
  "Multimédia" = "^(audio|video|music|image|camera|volume|mic|film|play)",
  "Navigation" = "^(arrow|chevron|menu|panel|layout|zoom)",
  "Informatique" = "^(code|terminal|git|server|cpu|monitor|wifi|network)",
  "Géographie" = "^(map|globe|earth|route|locate|navigation)",
  "Météorologie" = "^(cloud|sun|moon|wind|snow|thermometer)",
  "Calendrier et temps" = "^(calendar|clock|timer|alarm|hourglass)",
  "Transports" = "^(car|bus|train|plane|ship|truck|bike)",
  "Utilisateurs" = "^(user|contact|person|people)",
  "Sécurité" = "^(lock|shield|key|fingerprint)",
  "Sciences" = "^(flask|atom|microscope|telescope|dna|magnet)",
  "Actions" = "^(search|download|upload|save|print|copy|trash|edit|refresh)"
)

for (f in names(familles)) {
  d$categorie[grepl(familles[[f]], d$nom)] = f
}
table(d$categorie)

html = c(
  '<!DOCTYPE html>',
  '<html lang="fr">',
  '<meta charset="UTF-8">',
  '<title>Catalogue Lucide</title>',
  '<style>
    body {
      font-family: sans-serif;
      margin: 25px;
    }
    .grille {
      display: grid;
      grid-template-columns: repeat(auto-fill, minmax(125px, 1fr));
      gap: 8px;
    }
    .icone {
      text-align: center;
      padding: 15px 5px;
      border: 1px solid #ddd;
      border-radius: 6px;
      font-size: 11px;
      overflow-wrap: anywhere;
    }
    .icone:hover {
      background: #e8f0fe;
    }
    img {
      width: 36px;
      height: 36px;
      margin-bottom: 8px;
    }
  </style>',
  sprintf("<h1>Catalogue Lucide — %s icônes</h1>", nrow(d))
)

for (categorie in sort(unique(d$categorie))) {
  x = subset(d, d$categorie == categorie)
  html = c(
    html,
    sprintf("<h2>%s (%s)</h2>", categorie, nrow(x)),
    '<div class="grille">',
    sprintf(
      '<div class="icone"><img src="%s"><div>%s</div></div>',
      x$fichier, x$nom
    ),
    '</div>'
  )
}

sortie = file.path(dossier, "index.html")
writeLines(enc2utf8(c(html, "</html>")), sortie)
system2("firefox", shQuote(sortie), wait = FALSE)

# copier les svg dans ~/Documents/wip/insee/etude/input/assets/icones
destfinale = path.expand("~/Documents/wip/insee/etude/input/assets/icones")

dir.create(destination, recursive = TRUE,
           showWarnings = FALSE)

system2("cp", c(
  "-n",
  shQuote(list.files(dossier, "\\.svg$", full.names = TRUE)),
  shQuote(destfinale)
))

# svg = readLines(file.path(dossier, "folder.svg"))
# svg = gsub("currentColor", "#2563eb", svg,
#            fixed = TRUE)
# svg = gsub('stroke-width="2"',
#            'stroke-width="1.5"', svg,
#            fixed = TRUE)
# writeLines(svg, "/tmp/dossier_bleu.svg")
# system2("xdg-open", "/tmp/dossier_bleu.svg",
#         wait = FALSE)

