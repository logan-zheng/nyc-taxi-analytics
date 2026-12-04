with source as (
    select * from {{ source('nyc_taxi_raw', 'yellow_tripdata') }}
),

renamed as (

    select
        -- ids
        cast(VendorID as int)                 as vendor_id,
        cast(RatecodeID as int)               as rate_code_id,
        cast(PULocationID as int)             as pickup_location_id,
        cast(DOLocationID as int)             as dropoff_location_id,

        -- timestamps
        tpep_pickup_datetime                  as pickup_at,
        tpep_dropoff_datetime                 as dropoff_at,

        -- trip info
        cast(passenger_count as int)          as passenger_count,
        cast(trip_distance as double)          as trip_distance,
        store_and_fwd_flag = 'Y'              as is_store_and_forward,
        cast(payment_type as int)             as payment_type_id,

        -- amounts
        cast(fare_amount as decimal(10,2))    as fare_amount,
        cast(extra as decimal(10,2))          as extra,
        cast(mta_tax as decimal(10,2))         as mta_tax,
        cast(tip_amount as decimal(10,2))       as tip_amount,
        cast(tolls_amount as decimal(10,2))     as tolls_amount,
        cast(improvement_surcharge as decimal(10,2)) as improvement_surcharge,
        cast(congestion_surcharge as decimal(10,2))   as congestion_surcharge,
        cast(Airport_fee as decimal(10,2))      as airport_fee,
        cast(total_amount as decimal(10,2))     as total_amount,

        -- metadata
        _source_file

    from source

)

select * from renamed