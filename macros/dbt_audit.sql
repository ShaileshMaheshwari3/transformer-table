{% macro dbt_audit() -%}
    current_timestamp()::timestamp_ntz as dbt_inserted_at,
    current_timestamp()::timestamp_ntz as dbt_updated_at
{%- endmacro %}