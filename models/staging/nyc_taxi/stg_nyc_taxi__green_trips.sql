with source as (
    select * from {{ source('nyc_taxi_raw', 'green_tripdata') }}
),

renamed as (

    select
        -- ids
        cast(VendorID as int)                 as vendor_id,
        cast(RatecodeID as int)               as rate_code_id,
        cast(PULocationID as int)             as pickup_location_id,
        cast(DOLocationID as int)             as dropoff_location_id,
        cast(trip_type as int)                as trip_type_id,

        -- timestamps
        lpep_pickup_datetime                  as pickup_at,
        lpep_dropoff_datetime                 as dropoff_at,

        -- trip info
        cast(passenger_count as int)          as passenger_count,
        cast(trip_distance as double)          as trip_distance,
        store_and_fwd_flag = 'Y'              as is_store_and_forward,
        cast(payment_type as int)             as payment_type_id,

        -- amounts
        {{ to_money('fare_amount') }}    as fare_amount,
        {{ to_money('extra') }}          as extra,
        {{ to_money('mta_tax') }}         as mta_tax,
        {{ to_money('tip_amount') }}       as tip_amount,
        {{ to_money('tolls_amount') }}     as tolls_amount,
        {{ to_money('improvement_surcharge') }} as improvement_surcharge,
        {{ to_money('congestion_surcharge') }}   as congestion_surcharge,
        {{ to_money('ehail_fee') }}      as ehail_fee,
        {{ to_money('total_amount') }}     as total_amount,

        -- metadata
        _source_file

    from source

)

select * from renamed
