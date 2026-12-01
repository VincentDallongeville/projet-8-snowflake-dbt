SELECT
    YEAR_PATH_STARTED AS ANNEE,
    CASE
        WHEN REGION = 'Centre-Val de Loire'
        THEN 'Centre-Val-de-Loire'
        ELSE REGION
    END AS TERRITOIRE,
    CASE
        WHEN GENDER = 'M' THEN 'Hommes'
        WHEN GENDER = 'F' THEN 'Femmes'
    END AS SEXE,
    CASE
        WHEN AGE_GROUP = '20-24 ans' THEN '20 à 24 ans'
        WHEN AGE_GROUP = '25-29 ans' THEN '25 à 29 ans'
        WHEN AGE_GROUP = '30-34 ans' THEN '30 à 34 ans'
        WHEN AGE_GROUP = '35-39 ans' THEN '35 à 39 ans'
        WHEN AGE_GROUP = '40-44 ans' THEN '40 à 44 ans'
        WHEN AGE_GROUP = '45-49 ans' THEN '45 à 49 ans'
        WHEN AGE_GROUP = '50-54 ans' THEN '50 à 54 ans'
        WHEN AGE_GROUP = '55-59 ans' THEN '55 à 59 ans'
        WHEN AGE_GROUP = '60 ans ou plus' THEN '60 ans ou plus'
    END AS CLASSE_AGE_OPC,
    COUNT(*) AS EFFECTIF_OPC
FROM {{ ref('stg_students_data') }}
WHERE
    GENDER IN ('M', 'F')
GROUP BY
    ANNEE,
    TERRITOIRE,
    SEXE,
    CLASSE_AGE_OPC
ORDER BY
    ANNEE,
    TERRITOIRE,
    SEXE,
    CLASSE_AGE_OPC