SELECT
    ANNEE,
    TERRITOIRE,
    SEXE,
    CLASSE_AGE,
    COUNT(*) AS nb_occurrences
FROM {{ ref('stg_insee_population') }}
GROUP BY
    ANNEE,
    TERRITOIRE,
    SEXE,
    CLASSE_AGE
HAVING
    COUNT(*) > 1
ORDER BY
    nb_occurrences