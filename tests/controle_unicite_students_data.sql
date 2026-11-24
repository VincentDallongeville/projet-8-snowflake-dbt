{{ config(severity = 'warn') }}

-- Surveillance de l'unicité observée du triplet
-- USER_ID / PATH_CATEGORY_NAME / YEAR_PATH_STARTED.
--
-- Toute combinaison répétée est signalée.
-- Elle peut correspondre à plusieurs formations distinctes.

SELECT
    USER_ID,
    PATH_CATEGORY_NAME,
    YEAR_PATH_STARTED,
    COUNT(*) AS nb_occurrences
FROM {{ ref('stg_students_data') }}
GROUP BY
    USER_ID,
    PATH_CATEGORY_NAME,
    YEAR_PATH_STARTED
HAVING COUNT(*) > 1