with int_fact_sales_orders as (
    select * from {{ ref('int_fact_sales_orders') }}      -- dim_product: int_products, dim_store: int_stores
)

select * from int_fact_sales_orders