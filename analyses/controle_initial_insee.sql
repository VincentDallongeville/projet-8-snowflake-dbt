-- Contrôle de l'accès à la source INSEE et du nombre de lignes par année.
-- Résultat attendu : 1 323 lignes pour chaque année de 2022 à 2025.

SELECT
    ANNEE,
    COUNT(*) AS nb_lignes
FROM {{ source('insee', 'insee_population_raw') }}
GROUP BY ANNEE
ORDER BY ANNEE