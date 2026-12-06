
SELECT
    user_id,
    email,
    signup_date,
    birth_date

FROM {{ ref('stg_netflix__users') }}

WHERE

    -- Invalid email format
    (
        email IS NOT NULL
        AND NOT REGEXP_LIKE(
            email,
            '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'
        )
    )

    OR

    -- Signup date cannot be in the future
    (
        signup_date > CURRENT_DATE()
    )

    OR

    -- Birth date cannot be in the future
    (
        birth_date > CURRENT_DATE()
    )
