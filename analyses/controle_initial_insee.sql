-- Contrôle de l'accès à la source INSEE et du nombre de lignes par année.
-- Résultat attendu : 1 323 lignes pour chaque année de 2022 à 2025.

SELECT
    ANNEE,
    COUNT(*) AS nb_lignes
FROM {{ source('insee', 'insee_population_raw') }}
GROUP BY ANNEE
ORDER BY ANNEE

-- Contrôle 2 : recherche de valeurs NULL dans les cinq colonnes.

SELECT
    COUNT(*) AS nb_lignes,
    COUNT(*) - COUNT(ANNEE) AS nb_annee_null,
    COUNT(*) - COUNT(TERRITOIRE) AS nb_territoire_null,
    COUNT(*) - COUNT(SEXE) AS nb_sexe_null,
    COUNT(*) - COUNT(CLASSE_AGE) AS nb_classe_age_null,
    COUNT(*) - COUNT(POPULATION) AS nb_population_null
FROM {{ source('insee', 'insee_population_raw') }}

-- Contrôle 3 : vérification de l'unicité du grain de la table.
SELECT
    ANNEE,
    TERRITOIRE,
    SEXE,
    CLASSE_AGE,
    COUNT(*) AS nb_occurrences
FROM {{ source('insee', 'insee_population_raw') }}
GROUP BY
    ANNEE,
    TERRITOIRE,
    SEXE,
    CLASSE_AGE
HAVING COUNT(*) > 1
ORDER BY
    ANNEE,
    TERRITOIRE,
    SEXE,
    CLASSE_AGE

-- Contrôle 4 : vérification de la couverture des données par année.

SELECT
    ANNEE,
    COUNT(*) AS nb_lignes,
    COUNT(DISTINCT TERRITOIRE) AS nb_territoires,
    COUNT(DISTINCT SEXE) AS nb_modalites_sexe,
    COUNT(DISTINCT CLASSE_AGE) AS nb_modalites_age
FROM {{ source('insee', 'insee_population_raw') }}
GROUP BY ANNEE
ORDER BY ANNEE

-- Contrôle 5 : recherche de populations négatives ou non entières.

SELECT
    ANNEE,
    TERRITOIRE,
    SEXE,
    CLASSE_AGE,
    POPULATION
FROM {{ source('insee', 'insee_population_raw') }}
WHERE POPULATION < 0
   OR POPULATION <> FLOOR(POPULATION)
ORDER BY
    ANNEE,
    TERRITOIRE,
    SEXE,
    CLASSE_AGE

-- Contrôle 6 : comparaison de la population Ensemble
-- avec la somme des populations Hommes et Femmes.

SELECT
    ANNEE,
    TERRITOIRE,
    CLASSE_AGE,
    SUM(CASE WHEN SEXE = 'Ensemble' THEN POPULATION ELSE 0 END)
        AS population_ensemble,
    SUM(CASE WHEN SEXE IN ('Hommes', 'Femmes') THEN POPULATION ELSE 0 END)
        AS population_hommes_femmes
FROM {{ source('insee', 'insee_population_raw') }}
GROUP BY
    ANNEE,
    TERRITOIRE,
    CLASSE_AGE
HAVING population_ensemble <> population_hommes_femmes
ORDER BY
    ANNEE,
    TERRITOIRE,
    CLASSE_AGE

-- Contrôle 7 : comparaison du total tous âges
-- avec la somme des 20 classes d'âge détaillées.

SELECT
    ANNEE,
    TERRITOIRE,
    SEXE,
    SUM(CASE WHEN CLASSE_AGE = 'Total' THEN POPULATION ELSE 0 END)
        AS population_total,
    SUM(CASE WHEN CLASSE_AGE <> 'Total' THEN POPULATION ELSE 0 END)
        AS population_classes_age
FROM {{ source('insee', 'insee_population_raw') }}
GROUP BY
    ANNEE,
    TERRITOIRE,
    SEXE
    HAVING population_total <> population_classes_age
ORDER BY
    ANNEE,
    TERRITOIRE,
    SEXE