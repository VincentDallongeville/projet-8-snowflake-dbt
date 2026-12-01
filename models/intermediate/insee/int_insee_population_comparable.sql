SELECT 
    ANNEE,
     CASE 
        WHEN TERRITOIRE = 'DOM' THEN 'DROM'
        ELSE TERRITOIRE
    END AS TERRITOIRE,
    SEXE,
    classe_age_opc AS CLASSE_AGE_OPC,
    SUM(POPULATION) AS POPULATION
FROM {{ ref('stg_insee_population') }}
WHERE TERRITOIRE IN ('Auvergne-Rhône-Alpes',
 'Bourgogne-Franche-Comté', 
 'Bretagne', 
 'Centre-Val-de-Loire', 
 'Grand Est', 
 'Hauts-de-France', 
 'Normandie', 
 'Nouvelle-Aquitaine', 
 'Occitanie', 
 'Pays de la Loire', 
 'Provence-Alpes-Côte d''Azur',
 'Île-de-France',
 'DOM')
AND
    est_comparable_opc = TRUE
GROUP BY
    ANNEE,
    CASE 
        WHEN TERRITOIRE = 'DOM' THEN 'DROM'
        ELSE TERRITOIRE
    END,
    SEXE,
    CLASSE_AGE_OPC
ORDER BY 
    ANNEE,
    TERRITOIRE, 
    SEXE, 
    CLASSE_AGE_OPC