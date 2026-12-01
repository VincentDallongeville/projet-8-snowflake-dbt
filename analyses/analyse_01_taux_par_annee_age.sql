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
GROUP BY ANNEE, CLASSE_AGE_OPC
ORDER BY ANNEE, CLASSE_AGE_OPC