{% macro to_money(column_name, scale=2) %}
    cast({{ column_name }} as decimal(10, {{ scale }}))
{% endmacro %}
