# Extraction des estimations de population INSEE
# Fichier source : estim-pop-nreg-sexe-aq-1975-2026.xlsx
# Années extraites : 2022 à 2025
# Objectif : produire un CSV structuré en lignes
# (année, territoire, sexe, classe d'âge, population)

# Packages nécessaires
library(readxl)
library(dplyr)
library(tidyr)
library(stringr)
library(readr)
library(here)


# Chemins relatifs au dossier "Projet 8"
chemin_xlsx <- here::here("data", "raw", "estim-pop-nreg-sexe-aq-1975-2026.xlsx")
chemin_csv  <- here::here("data", "extract", "insee_population_region_sexe_age_2022_2025.csv")

# Vérification de l'existence du fichier source
if (!file.exists(chemin_xlsx)) {
  stop("Le fichier xlsx INSEE est introuvable : ", chemin_xlsx)
}

# Liste des feuilles disponibles
feuilles <- excel_sheets(chemin_xlsx)

# Affichage des feuilles disponibles
feuilles

# Années à extraire
annees <- c("2022", "2023", "2024", "2025")

# Vérification que les feuilles nécessaires existent
feuilles_attendues <- annees
feuilles_manquantes <- setdiff(feuilles_attendues, feuilles)

if (length(feuilles_manquantes) > 0) {
  stop(
    "Feuilles manquantes dans le fichier xlsx : ",
    paste(feuilles_manquantes, collapse = ", ")
  )
}

# Lecture des quatre feuilles et ajout de l'année
donnees_brutes <- lapply(annees, function(annee) {
  
  read_excel(
    path = chemin_xlsx,
    sheet = annee,
    col_names = FALSE
  ) |>
    mutate(annee = as.integer(annee))
  
})

# Assemblage des quatre feuilles
donnees_brutes <- bind_rows(donnees_brutes)

# Contrôle du nombre de lignes extraites
nrow(donnees_brutes)

# Contrôle de la structure des feuilles extraites
# Affichage des premières lignes de chaque année
donnees_brutes |>
  group_by(annee) |>
  group_split() |>
  lapply(function(table_annee) {
    
    cat("\n--- Année :", unique(table_annee$annee), "---\n")
    
    table_annee |>
      select(1:10) |>
      print(n = 30)
    
  })

# Classes d'âge présentes dans le fichier INSEE
classes_age <- c(
  "0 à 4 ans",
  "5 à 9 ans",
  "10 à 14 ans",
  "15 à 19 ans",
  "20 à 24 ans",
  "25 à 29 ans",
  "30 à 34 ans",
  "35 à 39 ans",
  "40 à 44 ans",
  "45 à 49 ans",
  "50 à 54 ans",
  "55 à 59 ans",
  "60 à 64 ans",
  "65 à 69 ans",
  "70 à 74 ans",
  "75 à 79 ans",
  "80 à 84 ans",
  "85 à 89 ans",
  "90 à 94 ans",
  "95 ans et plus"
)

# Construction du tableau long
# Une ligne = une combinaison année / territoire / sexe / classe d'âge

insee_population_long <- donnees_brutes |>
  group_by(annee) |>
  filter(row_number() %in% 6:26) |>
  ungroup() |>
  select(
    territoire = 1,
    everything()
  ) |>
  pivot_longer(
    cols = 2:64,
    names_to = "colonne_source",
    values_to = "population"
  ) |>
  mutate(
    numero_colonne = as.integer(str_remove(colonne_source, "\\.\\.\\.")),
    
    indice_age = case_when(
      numero_colonne %in% 2:21 ~ numero_colonne - 1,
      numero_colonne %in% 23:42 ~ numero_colonne - 22,
      numero_colonne %in% 44:63 ~ numero_colonne - 43,
      .default = NA_integer_
    ),
    
    sexe = case_when(
      numero_colonne %in% 2:22 ~ "Ensemble",
      numero_colonne %in% 23:43 ~ "Hommes",
      numero_colonne %in% 44:64 ~ "Femmes"
    ),
    
    classe_age = if_else(
      is.na(indice_age),
      "Total",
      classes_age[indice_age]
    )
  ) |>
  select(
    annee,
    territoire,
    sexe,
    classe_age,
    population
  )

# Contrôle du nombre de lignes du tableau long
nrow(insee_population_long)

# Contrôle des modalités de sexe
insee_population_long |>
  count(sexe)

# Contrôle des modalités de classe d'âge
insee_population_long |>
  count(classe_age)

# Écriture du CSV dérivé
write_csv(
  x = insee_population_long,
  file = chemin_csv,
  na = ""
)

# Vérification de l'existence du CSV produit
if (!file.exists(chemin_csv)) {
  stop("Le CSV n'a pas été créé : ", chemin_csv)
}

# Contrôle du nombre de lignes écrites dans le CSV
csv_controle <- read_csv(
  file = chemin_csv,
  show_col_types = FALSE
)

nrow(csv_controle)

# Contrôle des colonnes du CSV
names(csv_controle)

# Contrôle des années présentes dans le CSV
csv_controle |>
  count(annee)

# Contrôle des territoires présents dans le CSV
csv_controle |>
  count(territoire)

# Aperçu des premières lignes du CSV
csv_controle |>
  head(10)