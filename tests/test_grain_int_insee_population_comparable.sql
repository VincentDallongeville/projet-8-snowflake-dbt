SELECT
    ANNEE,
    TERRITOIRE,
    SEXE,
    classe_age_opc,
    COUNT(*) AS nb_occurrences
FROM {{ ref('int_insee_population_comparable') }}
GROUP BY
    ANNEE,
    TERRITOIRE,
    SEXE,
    classe_age_opc
HAVING
    COUNT(*) > 1
ORDER BY
    nb_occurrences