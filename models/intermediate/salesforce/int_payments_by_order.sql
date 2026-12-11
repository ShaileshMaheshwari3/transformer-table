-- int_payments_by_order.sql  (grain: one order. Collapse the MANY side first, then join)
with payments as (
    select * from {{ ref('stg_salesforce_payments') }} where not is_deleted and not is_amount_invalid
),

aggregated as (
    select
        order_id,
        count(*)            as payment_count,
        sum(payment_amount) as total_paid,
        max(paid_ts)        as last_paid_ts,
        max(updated_at)     as last_payment_updated_at
    from payments
    group by order_id
),

final as (
    select *, {{ dbt_audit() }} from aggregated
)

select * from final