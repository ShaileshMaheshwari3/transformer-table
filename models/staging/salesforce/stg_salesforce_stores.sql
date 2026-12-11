-- stg_sap__stores.sql
with source as (
    select * from {{ source('salesforce', 'stores') }}
),

deduplicated as (
    select * from source
    qualify row_number() over (partition by store_id order by updated_at desc, _fivetran_synced desc) = 1
),

renamed_cleaned as (
    select
        store_id,
        coalesce({{ clean_text('store_name') }}, 'UNKNOWN')         as store_name,
        initcap({{ clean_text('city') }})                           as store_city,
        coalesce(initcap({{ clean_text('region') }}), 'Unknown')    as store_region,
        coalesce(_fivetran_deleted, false)                          as is_deleted,
        inserted_at,
        updated_at
    from deduplicated
),

final as (
    select *, {{ dbt_audit() }} from renamed_cleaned
)

select * from final