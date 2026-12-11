-- stg_netsuite__customers.sql
with source as (
    select * from {{ source('salesforce', 'customers') }}
),

deduplicated as (
    select * from source
    qualify row_number() over (partition by customer_id order by updated_at desc, _fivetran_synced desc) = 1
),

renamed_cleaned as (
    select
        customer_id,
        coalesce({{ clean_text('customer_name') }}, 'UNKNOWN')   as customer_name,
        lower({{ clean_text('email') }})                         as customer_email,
        regexp_replace(phone, '[^0-9]', '')                      as customer_phone,   -- digits only
        initcap({{ clean_text('city') }})                        as customer_city,
        signup_date,
        coalesce(_fivetran_deleted, false)                       as is_deleted,
        inserted_at,
        updated_at
    from deduplicated
),

final as (
    select
        *,
        coalesce(regexp_like(customer_email, '[a-z0-9._%+-]+@[a-z0-9.-]+[.][a-z]{2,}'), false) as is_email_valid,
        {{ dbt_audit() }}
    from renamed_cleaned
)

select * from final