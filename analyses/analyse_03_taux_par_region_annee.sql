-- Analyse 03 : effectifs d'étudiants Data et taux pour 100 000 habitants,
-- par territoire et par année.
-- Le périmètre correspond aux 12 régions métropolitaines hors Corse, plus DROM.

SELECT
    TERRITOIRE,
    ANNEE,
    SUM(TOTAL_ETUDIANTS) AS TOTAL_ETUDIANTS,
    SUM(POPULATION_TOTALE_INSEE) AS POPULATION_TOTALE_REGION,
    ROUND(
        SUM(TOTAL_ETUDIANTS) * 100000.0
        / NULLIF(SUM(POPULATION_TOTALE_INSEE), 0),
        2
    )                             AS ETUDIANTS_POUR_100K_HAB
FROM {{ ref('mart_analyse_opc_insee') }}
GROUP BY 
    TERRITOIRE,
    ANNEE
ORDER BY
    TERRITOIRE,
    ANNEE