-- fact_payments.sql
{{ config(materialized='incremental', incremental_strategy='append', on_schema_change='append_new_columns') }}

with int_payments as (
    select * from {{ ref('int_payments_enriched') }}
)

select * from int_payments
{% if is_incremental() %}
where updated_at > (select max(updated_at) from {{ this }})
{% endif %}