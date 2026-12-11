-- stg_shopify__events.sql
with source as (
    select * from {{ source('salesforce', 'events') }}
),

deduplicated as (
    select * from source
    qualify row_number() over (partition by event_id order by updated_at desc, _fivetran_synced desc) = 1
),

renamed_cleaned as (
    select
        event_id,
        customer_id,
        product_id,
        upper({{ clean_text('event_type') }})          as event_type,
        event_ts,
        coalesce(_fivetran_deleted, false)             as is_deleted,
        inserted_at,
        updated_at
    from deduplicated
),

final as (
    select
        *,
        customer_id is null as is_anonymous,        -- valid: visitor not logged in
        event_ts is null    as is_event_ts_missing,
        {{ dbt_audit() }}
    from renamed_cleaned
)

select * from final