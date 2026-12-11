with int_fact_payments as (
    select * from {{ ref('int_fact_payments') }}      -- dim_product: int_products, dim_store: int_stores
)

select * from int_fact_payments