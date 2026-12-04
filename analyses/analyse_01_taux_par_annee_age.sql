-- Analyse 01 : taux d'étudiants Data pour 100 000 habitants,
-- par année et par classe d'âge (toutes régions confondues).

SELECT
    ANNEE,
    CLASSE_AGE_OPC,
    SUM(TOTAL_ETUDIANTS)          AS etudiants,
    SUM(POPULATION_TOTALE_INSEE)  AS population_insee,
    ROUND(
        SUM(TOTAL_ETUDIANTS) * 100000.0
        / NULLIF(SUM(POPULATION_TOTALE_INSEE), 0),
        2
    )                             AS ETUDIANTS_POUR_100K_HAB
FROM {{ ref('mart_analyse_opc_insee') }}
WHERE 
    CLASSE_AGE_OPC = '20 à 24 ans'
    OR 
    CLASSE_AGE_OPC = '40 à 45 ans'
GROUP BY ANNEE, CLASSE_AGE_OPC
ORDER BY ANNEE, CLASSE_AGE_OPC