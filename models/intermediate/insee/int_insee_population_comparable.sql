SELECT 
    ANNEE,
    TERRITOIRE,
    SEXE,
    classe_age_opc,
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
 'Île-de-France' )
AND
    est_comparable_opc = TRUE
GROUP BY
    ANNEE,
    TERRITOIRE,
    SEXE,
    classe_age_opc
ORDER BY ANNEE, TERRITOIRE, SEXE, classe_age_opc