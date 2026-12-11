-- stg_netsuite__payments.sql
with source as (
    select * from {{ source('salesforce', 'payments') }}
),

deduplicated as (
    select * from source
    qualify row_number() over (partition by payment_id order by updated_at desc, _fivetran_synced desc) = 1
),

renamed_cleaned as (
    select
        payment_id,
        order_id,
        upper({{ clean_text('payment_method') }})      as payment_method,
        case when amount > 0 then amount end           as payment_amount,   -- zero becomes NULL
        paid_ts,
        coalesce(_fivetran_deleted, false)             as is_deleted,
        inserted_at,
        updated_at
    from deduplicated
),

final as (
    select *, payment_amount is null as is_amount_invalid, {{ dbt_audit() }}
    from renamed_cleaned
)

select * from final