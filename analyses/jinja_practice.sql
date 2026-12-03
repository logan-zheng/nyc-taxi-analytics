{# Version A: Hard-coded list of payment types
{% set payment_types = [1, 2, 3, 4] %}
#}

{% set payment_types = dbt_utils.get_column_values(
    table=source('nyc_taxi_raw', 'yellow_tripdata'),
    column='payment_type',
    order_by='payment_type'
) %}

select
{% for payment_type in payment_types -%}
    sum(case when payment_type = {{ payment_type }} then 1 else 0 end) as payment_{{ payment_type }}_trips
    {%- if not loop.last %},{% endif %}
{% endfor -%}
from {{ source('nyc_taxi_raw', 'yellow_tripdata') }}