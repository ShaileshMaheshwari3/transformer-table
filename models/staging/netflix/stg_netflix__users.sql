
{{ config(materialized='table') }}

SELECT
    TRIM(user_id) AS user_id,
    LOWER(TRIM(email)) AS email,
    TRIM(full_name) AS user_full_name,
    TRY_TO_DATE(signup_date) AS signup_date,
    CURRENT_TIMESTAMP() AS dbt_loaded_at,
    TRY_TO_DATE(birth_date) AS updated_birth_date,
    UPPER(country) AS user_country

FROM {{ source('netflix', 'users_raw') }}
