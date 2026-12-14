# 08_gen_diapo
# ------------------------------------------------------------------------------

library("odpR")
library("odpInsee")

# getNamespaceExports("odpInsee")
# help("add_page")
# help("generer_odp")
# help("print_odp")

myfile = file.path(params$dir_out, "diapo.odp")

my_pres = init_diaporama(titre = " Titre de la présentation",
                          pied_de_page = "Source: Insee")
my_pres = add_page(pres = my_pres, titre = "Première page")
my_pres = add_page(pres = my_pres, titre = "Deuxième page",
                    pied_de_page = "Source: Enquête spécifique")
my_pres = add_page(pres = my_pres, titre = "Chapitre", master = "Chapitre T")

print_odp(pres = my_pres, destination = myfile)
browseURL(url = myfile)
