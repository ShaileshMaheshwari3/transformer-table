-- int_web_events.sql  (grain: one event)
with events as (
    select * from {{ ref('stg_salesforce_events') }}--where not is_deleted
),

customers as (
    select customer_id, customer_city, customer_zone from {{ ref('int_customers') }}
),

products as (
    select product_id, product_category, price_band from {{ ref('int_products') }}
),

joined as (
    select
        e.event_id, e.customer_id,e.is_deleted, c.customer_city, c.customer_zone,
        e.product_id, p.product_category, p.price_band,
        e.event_type, e.event_ts, e.is_anonymous, e.is_event_ts_missing, e.inserted_at, e.updated_at
    from events e
    left join customers c on e.customer_id = c.customer_id
    left join products  p on e.product_id  = p.product_id
),

final as (
    select
        *,
        event_type = 'CHECKOUT' as is_conversion,
        event_ts::date          as event_date,
        {{ dbt_audit() }}
    from joined
)

select * from final