{{ config(materialized='table') }}

with unioned as (

    {{ dbt_utils.union_relations(
        relations=[ ref('stg_nyc_taxi__yellow_trips'), ref('stg_nyc_taxi__green_trips') ],
        source_column_name='source_relation'
    ) }}

),

final as (

    select
        case
            when source_relation like '%yellow%' then 'yellow'
            when source_relation like '%green%'  then 'green'
        end as service_type,
        * except (source_relation)
    from unioned

)

select * from final
