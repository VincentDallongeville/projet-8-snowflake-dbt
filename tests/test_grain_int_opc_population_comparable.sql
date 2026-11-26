SELECT
    ANNEE,
    TERRITOIRE,
    SEXE,
    CLASSE_AGE_OPC,
    COUNT(*) AS nb_lignes
FROM {{ ref('int_opc_population_comparable') }}
GROUP BY
    ANNEE,
    TERRITOIRE,
    SEXE,
    CLASSE_AGE_OPC
HAVING
    COUNT(*) > 1