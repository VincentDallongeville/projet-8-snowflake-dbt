-- Analyse 02 : répartition des étudiants Data entre femmes et hommes,
-- comparée à la population INSEE de référence, par année.
-- Les parts sont calculées en pourcentage, toutes régions confondues.

SELECT
    ANNEE,
    SUM(EFFECTIF_FEMME_OPC) AS EFFECTIF_FEMME_OPC,
    SUM(EFFECTIF_HOMME_OPC) AS EFFECTIF_HOMME_OPC,
    ROUND(100 * SUM(EFFECTIF_FEMME_OPC)/
        NULLIF(SUM(TOTAL_ETUDIANTS),0),2) AS PART_FEMMES_OPC_PCT,
    ROUND(100 * SUM(POPULATION_FEMME_INSEE)/
        NULLIF(SUM(POPULATION_TOTALE_INSEE),0),2) AS PART_FEMMES_INSEE_PCT,    
    ROUND(100 * SUM(EFFECTIF_HOMME_OPC)/
        NULLIF(SUM(TOTAL_ETUDIANTS),0),2) AS PART_HOMMES_OPC_PCT,
    ROUND(100 * SUM(POPULATION_HOMME_INSEE)/
        NULLIF(SUM(POPULATION_TOTALE_INSEE),0),2) AS PART_HOMMES_INSEE_PCT
FROM {{ ref('mart_analyse_opc_insee') }}
GROUP BY 
    ANNEE
ORDER BY
    ANNEE