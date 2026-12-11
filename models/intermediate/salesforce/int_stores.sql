-- int_stores.sql  (grain: one store)
with stores as (
    select * from {{ ref('stg_salesforce_stores') }} where not is_deleted
),

final as (
    select
        store_id, store_name, store_city, store_region, inserted_at, updated_at,
        store_city in ('Mumbai', 'Delhi', 'Bengaluru')                  as is_metro_store,
        {{ dbt_utils.generate_surrogate_key(['store_id']) }}            as store_key,
        {{ dbt_audit() }}
    from stores
)

select * from final