with int_products as (
    select * from {{ ref('int_products') }}      -- dim_product: int_products, dim_store: int_stores
)

select * from int_products