
SELECT
    user_id,
    email,
    signup_date,
    birth_date

FROM {{ ref('stg_netflix__users') }}

WHERE


    -- Signup date cannot be in the future
    (
        signup_date > CURRENT_DATE()
    )
