-- CONTRÔLES INITIAUX DE LA TABLE BRUTE STUDENTS_RAW
-- Ces requêtes ne modifient aucune donnée.
-- Chaque contrôle est exécuté séparément.
-- Les blocs reliés par UNION ALL constituent un seul contrôle.


-- Attention :
-- COUNT(DISTINCT colonne_1, colonne_2, ...)
-- ne compte pas les combinaisons contenant au moins un NULL.
-- Les contrôles d'unicité doivent donc être interprétés avec
-- les contrôles préalables de valeurs nulles.

-- CONTRÔLE 1 : VOLUME, IDENTIFIANTS ET PÉRIODE


SELECT
    COUNT(*) AS nb_lignes,
    COUNT(USER_ID) AS nb_identifiants_renseignes,
    COUNT(DISTINCT USER_ID) AS nb_etudiants_distincts,
    COUNT(*) - COUNT(USER_ID) AS nb_identifiants_null,
    MIN(YEAR_PATH_STARTED) AS premiere_annee,
    MAX(YEAR_PATH_STARTED) AS derniere_annee,
    COUNT(DISTINCT YEAR_PATH_STARTED) AS nb_annees_distinctes,
    COUNT(*) - COUNT(YEAR_PATH_STARTED) AS nb_annees_null
FROM {{ source('openclassrooms', 'students_raw') }}



-- CONTRÔLE 2 : IDENTIFIANTS RÉPÉTÉS
-- Compte les identifiants présents plusieurs fois et les lignes
-- supplémentaires par rapport à une occurrence par identifiant.

SELECT
    COUNT(*) AS nb_identifiants_repetes,
    SUM(nb_lignes_par_identifiant - 1) AS nb_lignes_en_plus
FROM (
    SELECT
        USER_ID,
        COUNT(*) AS nb_lignes_par_identifiant
    FROM {{ source('openclassrooms', 'students_raw') }}
    GROUP BY USER_ID
    HAVING COUNT(*) > 1
) AS identifiants_repetes



-- CONTRÔLE 4 : DISTRIBUTION DU NOMBRE D'OCCURRENCES
-- Regroupe les identifiants répétés selon leur nombre de lignes.

SELECT
    nb_lignes_par_identifiant,
    COUNT(*) AS nb_identifiants,
    SUM(nb_lignes_par_identifiant - 1) AS nb_lignes_en_plus
FROM (
    SELECT
        USER_ID,
        COUNT(*) AS nb_lignes_par_identifiant
    FROM {{ source('openclassrooms', 'students_raw') }}
    GROUP BY USER_ID
    HAVING COUNT(*) > 1
) AS occurrences_par_etudiant
GROUP BY nb_lignes_par_identifiant
ORDER BY nb_lignes_par_identifiant



-- CONTRÔLE 5 : COUPLE ÉTUDIANT / CATÉGORIE DE PARCOURS
-- Compare le nombre de lignes au nombre de couples distincts.
-- Le résultat décrit une unicité observée, pas une règle métier.

SELECT
    COUNT(*) AS nb_couples,
    COUNT(DISTINCT
        USER_ID,
        PATH_CATEGORY_NAME
    ) AS nb_couples_distincts,
    COUNT(*) - COUNT(DISTINCT
        USER_ID,
        PATH_CATEGORY_NAME
    ) AS nb_couples_en_plus
FROM {{ source('openclassrooms', 'students_raw') }}


-- CONTRÔLE 6 : COLONNES QUI VARIENT POUR UN MÊME ÉTUDIANT
-- Compte les identifiants répétés présentant plusieurs valeurs
-- pour chaque colonne contrôlée.
--
-- Une valeur renseignée et un NULL sont considérés comme différents.
-- Les NULL restent inchangés dans les données.
--
-- Un même identifiant peut être compté pour plusieurs colonnes :
-- les résultats ne doivent donc pas être additionnés.


SELECT
    'AGE_GROUP' AS colonne_controlee,
    COUNT(*) AS nb_identifiants_concernes
FROM (
    SELECT
        USER_ID
    FROM {{ source('openclassrooms', 'students_raw') }}
    GROUP BY USER_ID
    HAVING COUNT(DISTINCT AGE_GROUP)
           + CASE WHEN COUNT(*) > COUNT(AGE_GROUP)
                  THEN 1 ELSE 0 END > 1
) AS variations_age

UNION ALL

SELECT
    'GENDER' AS colonne_controlee,
    COUNT(*) AS nb_identifiants_concernes
FROM (
    SELECT
        USER_ID
    FROM {{ source('openclassrooms', 'students_raw') }}
    GROUP BY USER_ID
    HAVING COUNT(DISTINCT GENDER)
           + CASE WHEN COUNT(*) > COUNT(GENDER)
                  THEN 1 ELSE 0 END > 1
) AS variations_genre

UNION ALL

SELECT
    'REGION' AS colonne_controlee,
    COUNT(*) AS nb_identifiants_concernes
FROM (
    SELECT
        USER_ID
    FROM {{ source('openclassrooms', 'students_raw') }}
    GROUP BY USER_ID
    HAVING COUNT(DISTINCT REGION)
           + CASE WHEN COUNT(*) > COUNT(REGION)
                  THEN 1 ELSE 0 END > 1
) AS variations_region

UNION ALL

SELECT
    'YEAR_PATH_STARTED' AS colonne_controlee,
    COUNT(*) AS nb_identifiants_concernes
FROM (
    SELECT
        USER_ID
    FROM {{ source('openclassrooms', 'students_raw') }}
    GROUP BY USER_ID
    HAVING COUNT(DISTINCT YEAR_PATH_STARTED)
           + CASE WHEN COUNT(*) > COUNT(YEAR_PATH_STARTED)
                  THEN 1 ELSE 0 END > 1
) AS variations_annee

-- CONTRÔLE 7 : COMBINAISON ÉTUDIANT / CATÉGORIE / ANNÉE
-- Vérifie l'unicité observée de la combinaison :
-- USER_ID / PATH_CATEGORY_NAME / YEAR_PATH_STARTED.
-- Ne constitue pas une validation de la clé métier :
-- deux débuts de parcours dans une même catégorie et une même
-- année pourraient être indiscernables avec ces seules colonnes.

SELECT
    COUNT(*) AS nb_lignes,
    COUNT(DISTINCT
        USER_ID,
        PATH_CATEGORY_NAME,
        YEAR_PATH_STARTED
    ) AS nb_cles_distinctes,
    COUNT(*) - COUNT(DISTINCT
        USER_ID,
        PATH_CATEGORY_NAME,
        YEAR_PATH_STARTED
    ) AS nb_cles_en_plus
FROM {{ source('openclassrooms', 'students_raw') }}

-- Décision de granularité :
-- La table de travail conservera une ligne par combinaison de
-- USER_ID, PATH_CATEGORY_NAME et YEAR_PATH_STARTED.
--
-- Cette combinaison représente un début de parcours observé.
-- Un même étudiant peut donc apparaître plusieurs fois s'il a
-- commencé plusieurs parcours, y compris dans une même année.
--
-- Cas particulier :
-- Deux parcours de même catégorie débutés la même année peuvent
-- produire deux lignes identiques avec les colonnes disponibles.
-- Ces lignes ne peuvent pas être distinguées et doivent être
-- conservées, car elles peuvent correspondre à deux parcours distincts.
--
-- Limite :
-- Cette règle repose sur les données actuellement disponibles.
-- Si d'autres catégories sont ajoutées à la source, un même étudiant
-- pourra également apparaître plusieurs fois la même année avec des
-- catégories de parcours différentes.


-- CONTRÔLE 8 : PÉRIMÈTRE DES CATÉGORIES DE PARCOURS

SELECT
    PATH_CATEGORY_NAME,
    COUNT(*) AS nb_lignes,
    COUNT(DISTINCT USER_ID) AS nb_etudiants_distincts
FROM {{ source('openclassrooms', 'students_raw') }}
GROUP BY PATH_CATEGORY_NAME
ORDER BY nb_lignes DESC


-- Résultat du contrôle du 18/11/2026 :
-- Une seule catégorie présente : 'Data'.
-- 4 647 lignes et 4 010 étudiants distincts.
--
-- Décision de périmètre :
-- Les analyses du projet porteront sur PATH_CATEGORY_NAME = 'Data'.
-- Le filtre sera explicite dans la préparation des tables d'analyse,
-- même s'il ne retire actuellement aucune ligne.
-- Si d'autres catégories sont ajoutées à la source, leurs lignes
-- seront conservées dans RAW mais exclues de ces analyses.
--
-- Limite :
-- La catégorie 'Data' ne permet pas, à elle seule, de distinguer
-- le parcours Data Analyst des autres parcours de la filière Data.


-- CONTRÔLE 9 : VALEURS DES DIMENSIONS SOCIODÉMOGRAPHIQUES
-- Objectif :
-- lister les valeurs présentes et compter leurs occurrences.
-- Repérer notamment les valeurs vides ou les libellés inhabituels.

SELECT
    'AGE_GROUP' AS colonne_controlee,
    AGE_GROUP AS valeur,
    COUNT(*) AS nb_lignes
FROM {{ source('openclassrooms', 'students_raw') }}
GROUP BY AGE_GROUP

UNION ALL

SELECT
    'GENDER' AS colonne_controlee,
    GENDER AS valeur,
    COUNT(*) AS nb_lignes
FROM {{ source('openclassrooms', 'students_raw') }}
GROUP BY GENDER

UNION ALL

SELECT
    'REGION' AS colonne_controlee,
    REGION AS valeur,
    COUNT(*) AS nb_lignes
FROM {{ source('openclassrooms', 'students_raw') }}
GROUP BY REGION

ORDER BY colonne_controlee, valeur

-- CONTRÔLE 10 : NATURE DES VALEURS DE GENDER
-- Distinguer les NULL SQL, le texte 'NULL' et les chaînes vides.
-- Aucune modification des données.

SELECT
    COUNT(*) AS nb_lignes,
    SUM(
        CASE WHEN GENDER IS NULL
             THEN 1 ELSE 0 END
    ) AS nb_null_sql,
    SUM(
        CASE WHEN GENDER = 'NULL'
             THEN 1 ELSE 0 END
    ) AS nb_texte_null,
    SUM(
        CASE WHEN GENDER = ''
             THEN 1 ELSE 0 END
    ) AS nb_chaines_vides
FROM {{ source('openclassrooms', 'students_raw') }}

-- Décision :
-- Conserver GENDER et ses NULL sans remplacement.
-- Ne supprimer aucune ligne en raison du genre manquant.
--
-- Interprétation :
-- Le motif de l'absence n'est pas connu.
-- Un choix de non-réponse est possible, mais non démontré.
-- Ne pas assimiler NULL à un refus ou à une autre identité de genre.
--
-- Analyse :
-- Mesurer la fréquence des genres non disponibles par année.
-- Expliciter le dénominateur des proportions calculées.
-- Faire préciser le processus de collecte si possible.


-- CONTRÔLE 11 : GENRE NON RENSEIGNÉ PAR ANNÉE
-- Mesure le nombre et la part de lignes dont GENDER est NULL,
-- pour chaque année de début de parcours.
--
-- Les NULL de GENDER sont conservés sans remplacement.

SELECT
    YEAR_PATH_STARTED AS annee_debut_parcours,
    COUNT(*) AS nb_lignes,
    COUNT(GENDER) AS nb_genre_renseigne,
    COUNT(*) - COUNT(GENDER) AS nb_genre_non_renseigne,
    ROUND(
        (COUNT(*) - COUNT(GENDER)) / NULLIF(COUNT(*), 0) * 100, 2) AS part_genre_non_renseigne
FROM {{ source('openclassrooms', 'students_raw') }}
GROUP BY YEAR_PATH_STARTED
ORDER BY YEAR_PATH_STARTED