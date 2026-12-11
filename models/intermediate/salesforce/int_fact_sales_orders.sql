-- fact_sales_orders.sql
{{ config(materialized='incremental', unique_key='order_id', incremental_strategy='merge',
          merge_exclude_columns=['dbt_inserted_at'], on_schema_change='append_new_columns') }}

with int_orders as (
    select * from {{ ref('int_orders_enriched') }}
)

select * from int_orders
{% if is_incremental() %}
where last_changed_at > (select max(last_changed_at) from {{ this }})
{% endif %}