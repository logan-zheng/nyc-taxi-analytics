{% macro to_money(column_name, scale=2) %}
    {{ column_name }} ::decimal(10, {{ scale }})
{% endmacro %}
