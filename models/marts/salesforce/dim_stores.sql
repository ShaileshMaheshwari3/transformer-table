with int_stores as (
    select * from {{ ref('int_stores') }}      -- dim_product: int_products, dim_store: int_stores
)

select * from int_stores