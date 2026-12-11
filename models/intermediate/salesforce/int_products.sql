-- int_products.sql  (grain: one product)
with products as (
    select * from {{ ref('stg_salesforce_products') }} where not is_deleted
),

final as (
    select
        product_id, product_name, product_category, product_price, is_price_valid, inserted_at, updated_at,
        case when product_price is null then 'UNPRICED' when product_price < 100 then 'LOW'
             when product_price < 300 then 'MID' else 'HIGH' end        as price_band,
        {{ dbt_utils.generate_surrogate_key(['product_id']) }}          as product_key,
        {{ dbt_audit() }}
    from products
)

select * from final