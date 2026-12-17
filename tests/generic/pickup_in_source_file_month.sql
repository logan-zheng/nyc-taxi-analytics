{% test pickup_in_source_file_month(model, column_name, source_file_column='_source_file') %}

with checked as (

    select
        {{ column_name }}                                   as event_at,
        {{ source_file_column }}                            as source_file,
        to_date(
            regexp_extract({{ source_file_column }}, '([0-9]{4}-[0-9]{2})', 1),
            'yyyy-MM'
        )                                           as file_month
    from {{ model }}

)

select *
from checked
where trunc(cast(event_at as date), 'MM') != file_month   

{% endtest %}
