with int_fact_web_events as (
    select * from {{ ref('int_fact_web_events') }}      -- dim_product: int_products, dim_store: int_stores
)

select * from int_fact_web_events