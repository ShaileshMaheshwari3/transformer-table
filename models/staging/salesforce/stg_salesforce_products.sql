-- stg_netsuite__products.sql
with source as (
    select * from {{ source('salesforce', 'products') }}
),

deduplicated as (
    select * from source
    qualify row_number() over (partition by product_id order by updated_at desc, _fivetran_synced desc) = 1
),

renamed_cleaned as (
    select
        product_id,
        coalesce({{ clean_text('product_name') }}, 'UNKNOWN')            as product_name,
        coalesce(initcap({{ clean_text('category') }}), 'Uncategorized') as product_category,
        case when price > 0 then price end                               as product_price,   -- negative becomes NULL
        coalesce(_fivetran_deleted, false)                               as is_deleted,
        inserted_at,
        updated_at
    from deduplicated
),

final as (
    select *, product_price is not null as is_price_valid, {{ dbt_audit() }}
    from renamed_cleaned
)

select * from final