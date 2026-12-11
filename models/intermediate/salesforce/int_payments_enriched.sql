-- int_payments_enriched.sql  (grain: one payment)
with payments as (
    select * from {{ ref('stg_salesforce_payments') }} --where not is_deleted
),

orders as (
    select order_id, customer_id, order_amount from {{ ref('stg_salesforce_orders') }}
),

joined as (
    select
        p.payment_id, p.order_id,p.is_deleted, o.customer_id, p.payment_method, p.payment_amount, o.order_amount, p.paid_ts,
        o.order_id is null                       as is_orphan_payment,
        p.is_amount_invalid,
        date_trunc('month', p.paid_ts)::date     as payment_month,
        p.inserted_at, p.updated_at
    from payments p
    left join orders o on p.order_id = o.order_id
),

final as (
    select
        *,
        case when is_orphan_payment then 'ORPHAN' when is_amount_invalid then 'INVALID' else 'VALID' end as payment_quality,
        {{ dbt_audit() }}
    from joined
)

select * from final