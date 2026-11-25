-- Staging de la source INSEE.
-- Objectif : standardiser les colonnes et préparer la correspondance
-- des classes d'âge avec OPC, sans filtrer le périmètre d'analyse.

SELECT
    ANNEE,
    TERRITOIRE,
    SEXE,
    CLASSE_AGE,
    POPULATION,

    -- Correspondance des classes d'âge INSEE vers les libellés OPC.
    -- Les classes de moins de 20 ans ne sont pas comparables avec OPC.
    CASE
        WHEN CLASSE_AGE IN (
            '20 à 24 ans',
            '25 à 29 ans',
            '30 à 34 ans',
            '35 à 39 ans',
            '40 à 44 ans',
            '45 à 49 ans',
            '50 à 54 ans',
            '55 à 59 ans'
        ) THEN CLASSE_AGE

        WHEN CLASSE_AGE IN (
            '0 à 4 ans',
            '5 à 9 ans',
            '10 à 14 ans',
            '15 à 19 ans'
        ) THEN 'Non comparable OPC'

        WHEN CLASSE_AGE IN (
            '60 à 64 ans',
            '65 à 69 ans',
            '70 à 74 ans',
            '75 à 79 ans',
            '80 à 84 ans',
            '85 à 89 ans',
            '90 à 94 ans',
            '95 ans et plus'
        ) THEN '60 ans ou plus'

        WHEN CLASSE_AGE = 'Total' THEN CLASSE_AGE
    END AS classe_age_opc,

    -- Indique si la classe d'âge peut être comparée avec OPC.
    CASE
        WHEN classe_age_opc IN ('Non comparable OPC', 'Total') THEN FALSE
        ELSE TRUE
    END AS est_comparable_opc

FROM {{ source('insee', 'insee_population_raw') }}