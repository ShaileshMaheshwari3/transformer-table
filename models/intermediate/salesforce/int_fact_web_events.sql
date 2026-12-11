-- fact_web_events.sql
{{ config(materialized='incremental', unique_key='event_id', incremental_strategy='delete+insert', on_schema_change='append_new_columns') }}

with int_events as (
    select * from {{ ref('int_web_events') }}
)

select * from int_events
{% if is_incremental() %}
where updated_at > (select max(updated_at) from {{ this }})
{% endif %}