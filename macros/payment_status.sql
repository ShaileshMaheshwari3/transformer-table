{% macro payment_status(order_amount, total_paid) %}
    case when {{ order_amount }} is null then 'UNKNOWN'
         when coalesce({{ total_paid }}, 0) >= {{ order_amount }} then 'PAID'
         when coalesce({{ total_paid }}, 0) > 0 then 'PARTIAL'
         else 'UNPAID' end
{% endmacro %}