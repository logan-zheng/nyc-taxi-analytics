with yellow as (
    select count(*) as n from {{ ref('stg_nyc_taxi__yellow_trips') }}
),

green as (
    select count(*) as n from {{ ref('stg_nyc_taxi__green_trips') }}
),

unioned as (
    select count(*) as n from {{ ref('int_trips_unioned') }}
)

select
    yellow.n  as yellow_rows,
    green.n   as green_rows,
    unioned.n as unioned_rows
from yellow
cross join green
cross join unioned
where yellow.n + green.n != unioned.n   -- return a row only when the counts don't add up
