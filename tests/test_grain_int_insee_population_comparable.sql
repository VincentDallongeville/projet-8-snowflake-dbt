SELECT
    ANNEE,
    TERRITOIRE,
    SEXE,
    CLASSE_AGE_OPC,
    COUNT(*) AS nb_occurrences
FROM {{ ref('int_insee_population_comparable') }}
GROUP BY
    ANNEE,
    TERRITOIRE,
    SEXE,
    CLASSE_AGE_OPC
HAVING
    COUNT(*) > 1
ORDER BY
    nb_occurrences