-- int_customers.sql  (grain: one customer)
with
    customers as (
        select * from {{ ref("stg_salesforce_customers") }} where not is_deleted
    ),

    regions as (select * from {{ ref("city_regions") }}),

    joined as (
        select
            c.customer_id,
            c.customer_name,
            c.customer_email,
            c.customer_phone,
            c.customer_city,
            r.state as customer_state,
            r.zone as customer_zone,
            c.signup_date,
            datediff(day, c.signup_date, current_date()) as tenure_days,
            c.is_email_valid,
            c.inserted_at,
            c.updated_at
        from customers c
        left join regions r on c.customer_city = r.city
    ),

    final as (
        select
            *,
            case
                when tenure_days >= 730
                then 'LOYAL'
                when tenure_days >= 180
                then 'ESTABLISHED'
                else 'NEW'
            end as customer_segment,
            {{ dbt_utils.generate_surrogate_key(["customer_id"]) }} as customer_key,
            {{ dbt_audit() }}
        from joined
    )

select *
from final
