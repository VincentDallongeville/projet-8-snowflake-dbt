-- CONTRÔLE 1 : VOLUME DU MODÈLE STG_STUDENTS_DATA
-- Vérifie le nombre de lignes et d'étudiants distincts
-- après application du filtre sur la catégorie Data.

SELECT
    COUNT(*) AS nb_lignes,
    COUNT(DISTINCT USER_ID) AS nb_etudiants_distincts
FROM {{ ref('stg_students_data') }}


-- CONTRÔLE 2 : UNICITÉ OBSERVÉE ÉTUDIANT / CATÉGORIE / ANNÉE
-- Compare le nombre de lignes au nombre de combinaisons distinctes.
-- Vérifie également l'absence de NULL dans les colonnes contrôlées.

SELECT
    COUNT(*) AS nb_lignes,
    COUNT(DISTINCT
        USER_ID,
        PATH_CATEGORY_NAME,
        YEAR_PATH_STARTED
    ) AS nb_combinaisons_distinctes,
    COUNT(*) - COUNT(DISTINCT
        USER_ID,
        PATH_CATEGORY_NAME,
        YEAR_PATH_STARTED
    ) AS nb_lignes_en_plus,
    COUNT(*) - COUNT(USER_ID) AS nb_user_id_null,
    COUNT(*) - COUNT(PATH_CATEGORY_NAME) AS nb_categorie_null,
    COUNT(*) - COUNT(YEAR_PATH_STARTED) AS nb_annee_null
FROM {{ ref('stg_students_data') }}

-- CONTRÔLE 3 : IDENTIFIANT TECHNIQUE ET CONSERVATION DES VOLUMES
-- Vérifie l'absence de NULL et l'unicité du numéro technique.
-- Contrôle également la conservation du nombre de lignes
-- et du nombre d'étudiants distincts.

SELECT
    COUNT(*) AS nb_lignes,
    COUNT(DISTINCT USER_ID) AS nb_etudiants_distincts,
    COUNT(id_ligne_technique) AS nb_id_techniques_renseignes,
    COUNT(DISTINCT id_ligne_technique) AS nb_id_techniques_distincts,
    COUNT(*) - COUNT(id_ligne_technique) AS nb_id_techniques_null,
    COUNT(id_ligne_technique)
        - COUNT(DISTINCT id_ligne_technique) AS nb_id_techniques_en_plus,
    MIN(id_ligne_technique) AS premier_id_technique,
    MAX(id_ligne_technique) AS dernier_id_technique
FROM {{ ref('stg_students_data') }}