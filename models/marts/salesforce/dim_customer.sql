with int_customers as (
    select * from {{ ref('int_customers') }}      -- dim_product: int_products, dim_store: int_stores
)

select * from int_customers