-- int_orders_enriched.sql  (grain: one order)
with orders as (
    select * from {{ ref('stg_salesforce_orders') }}-- where not is_deleted
),

customers as (
    select customer_id, customer_name, customer_city, customer_zone, customer_segment from {{ ref('int_customers') }}
),

stores as (
    select store_id, store_name, store_region, is_metro_store from {{ ref('int_stores') }}
),

payments as (
    select * from {{ ref('int_payments_by_order') }}
),

statuses as (
    select * from {{ ref('order_status_lookup') }}
),

joined as (
    select
        o.order_id, o.customer_id, o.is_deleted,c.customer_name, c.customer_city, c.customer_zone, c.customer_segment,
        o.store_id, s.store_name, s.store_region, s.is_metro_store,
        o.order_status, l.status_sort, l.is_open as is_open_order,
        o.order_amount, o.order_ts,
        coalesce(p.total_paid, 0)       as total_paid,
        coalesce(p.payment_count, 0)    as payment_count,
        o.is_customer_missing,
        (o.customer_id is not null and c.customer_id is null) as is_customer_orphan,
        o.is_amount_invalid,
        o.inserted_at, o.updated_at,
        -- newest change of the order OR its payments: the watermark for the incremental fact
        greatest(o.updated_at, coalesce(p.last_payment_updated_at, o.updated_at)) as last_changed_at
    from orders o
    left join customers c on o.customer_id = c.customer_id
    left join stores    s on o.store_id    = s.store_id
    left join payments  p on o.order_id    = p.order_id
    left join statuses  l on o.order_status = l.order_status
),

final as (
    select
        *,
        {{ payment_status('order_amount', 'total_paid') }}               as payment_status,
        greatest(order_amount - total_paid, 0)                           as outstanding_amount,
        datediff(day, order_ts, current_timestamp())                     as order_age_days,
        case when datediff(day, order_ts, current_timestamp()) <= 7  then '0-7 days'
             when datediff(day, order_ts, current_timestamp()) <= 30 then '8-30 days' else '30+ days' end as order_age_bucket,
        {{ dbt_audit() }}
    from joined
)

select * from final --where is_deleted = True