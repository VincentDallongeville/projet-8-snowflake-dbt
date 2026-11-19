-- Modèle de travail des étudiants inscrits aux parcours Data.
-- Grain : une ligne par combinaison de USER_ID,
-- PATH_CATEGORY_NAME et YEAR_PATH_STARTED.
--
-- La table conserve les débuts de parcours observés.
-- Un même étudiant peut apparaître plusieurs fois s'il a commencé
-- plusieurs parcours, y compris dans une même année.
--
-- Les lignes identiques sont conservées : avec les colonnes
-- disponibles, deux débuts de parcours de même catégorie et de
-- même année ne peuvent pas être distingués.
--
-- Les valeurs NULL de GENDER sont conservées sans remplacement.


SELECT
    ROW_NUMBER() OVER (
        ORDER BY
            USER_ID,
            PATH_CATEGORY_NAME,
            YEAR_PATH_STARTED
    ) AS id_ligne_technique,
    USER_ID,
    PATH_CATEGORY_NAME,
    YEAR_PATH_STARTED,
    AGE_GROUP,
    GENDER,
    REGION
FROM {{ source('openclassrooms', 'students_raw') }}
WHERE PATH_CATEGORY_NAME = 'Data'