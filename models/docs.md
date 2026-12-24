{% docs vendor_id %}
TLC-licensed technology provider that supplied the record (see the TLC data dictionary for
the code list). All 17 yellow duplicate groups left after filtering reversals come from
vendor 2 (likely resubmitted records).
{% enddocs %}

{% docs rate_code_id %}
Final rate code in effect at the end of the trip. Labels in the `rate_codes` seed.
Null on Flex Fare records (`payment_type_id = 0`).
{% enddocs %}

{% docs pickup_location_id %}
TLC taxi zone where the meter was engaged. Joins to `stg_nyc_taxi__zones.location_id`.
{% enddocs %}

{% docs dropoff_location_id %}
TLC taxi zone where the meter was disengaged. Joins to `stg_nyc_taxi__zones.location_id`.
{% enddocs %}

{% docs pickup_at %}
When the meter was engaged (trip start), local NYC time. Event time, not load time; use
`_loaded_at` on the raw source for freshness. A few rows fall outside their source file's
month (56 yellow, 18 green, Jan–Mar 2024); see the `pickup_in_source_file_month` test.
{% enddocs %}

{% docs dropoff_at %}
When the meter was disengaged (trip end), local NYC time.
{% enddocs %}

{% docs passenger_count %}
Number of passengers, entered by the driver. Null on Flex Fare records.
{% enddocs %}

{% docs trip_distance %}
Trip distance in miles, as reported by the taximeter.
{% enddocs %}

{% docs is_store_and_forward %}
True if the record was held in vehicle memory before being sent to the vendor because
the vehicle had no server connection. Null on Flex Fare records.
{% enddocs %}

{% docs payment_type_id %}
How the passenger paid. Labels in the `payment_types` seed: 0 = Flex Fare trip,
1 = Credit card, 2 = Cash, 3 = No charge, 4 = Dispute, 5 = Unknown, 6 = Voided trip
(TLC data dictionary, Mar 2025). Flex Fare records have several meter fields null.
{% enddocs %}

{% docs fare_amount %}
Time-and-distance fare calculated by the meter, in USD. Negative on reversal records.
{% enddocs %}

{% docs extra %}
Miscellaneous extras and surcharges (e.g. rush hour, overnight), in USD.
{% enddocs %}

{% docs mta_tax %}
MTA tax triggered automatically based on the metered rate in use, in USD.
{% enddocs %}

{% docs tip_amount %}
Tip in USD. Filled automatically for credit card tips; cash tips are not included.
{% enddocs %}

{% docs tolls_amount %}
Total tolls paid during the trip, in USD.
{% enddocs %}

{% docs improvement_surcharge %}
Improvement surcharge charged at the flag drop, in USD.
{% enddocs %}

{% docs congestion_surcharge %}
New York State congestion surcharge collected on the trip, in USD. Null on Flex Fare records.
{% enddocs %}

{% docs airport_fee %}
Fee for pickups at LaGuardia and JFK airports, in USD. Yellow only; null for green rows
in `int_trips_unioned`.
{% enddocs %}

{% docs ehail_fee %}
E-hail fee, in USD. Green only; null for yellow rows in `int_trips_unioned`.
{% enddocs %}

{% docs trip_type_id %}
Green only. 1 = Street-hail, 2 = Dispatch. Null for yellow rows in `int_trips_unioned`.
{% enddocs %}

{% docs total_amount %}
Total charged to the passenger, in USD, excluding cash tips. Negative on reversal records
(refunds, disputes, voids): a reversal shares the original record's trip key, so the grain
is one row per fare record, not per trip.
{% enddocs %}

{% docs source_file %}
Raw file the row was loaded from (e.g. `yellow_tripdata_2024-01.parquet`). Used for
lineage and the pickup-month check.
{% enddocs %}

{% docs service_type %}
Taxi service the record came from: `yellow` or `green`. Derived from the source relation
in `int_trips_unioned`.
{% enddocs %}

{% docs location_id %}
TLC taxi zone ID (1–265). 264 and 265 are unknown / outside NYC.
{% enddocs %}
