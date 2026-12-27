# nyc-taxi-analytics
dbt + Databricks analytics engineering project on NYC TLC trip data (yellow & green, Jan–Mar 2024).

- `ingestion/` — loads raw Parquet/CSV from TLC into Unity Catalog (`workspace.nyc_taxi_raw`)
- `models/staging/` — one view per source table: yellow trips, green trips, taxi zones
- `models/intermediate/` — `int_trips_unioned`: yellow + green fare records in one table
- `seeds/` — payment type and rate code lookups (TLC data dictionary, Mar 2025)
- `macros/` — `to_money`: casts amounts to `decimal(10,2)`
- `tests/` — singular and custom generic data tests
- `analyses/` — Jinja practice (compiled, not run)
- `notes/` — study plan and weekly learning log 
  
## Materialization choices

| Layer | Materialization | Why |
|---|---|---|
| Staging | view | 1:1 with sources, only light renames and casts. Only dbt models read it, never BI, so a view costs no storage, is always fresh, and its compute runs when `int_trips_unioned` builds. |
| Intermediate (`int_trips_unioned`) | table | Unions yellow + green (~9.7M rows). As a view, every downstream query re-scans and re-unions both sources. As a table it costs build time once, then every read is fast. Several marts will read it, so building it once pays off. A few hundred MB of Delta on Free Edition is negligible.|
| Marts (M2) | table | Power BI and ad-hoc analysts read these many times a day. A table means compute runs once per `dbt build` instead of on every dashboard refresh. Delta tables also get file stats and clustering. Switch to incremental when full rebuilds get slow. |
| Seeds | table (via `dbt seed`) | `dbt seed` always loads a CSV as a table. For a 7-row static lookup that's free: almost no storage, a reload takes seconds, and the CSV is version-controlled, so the table only changes when the CSV does. |

## Lineage

![dbt lineage](docs/lineage.png)

## Data quality findings

| Finding | How it's handled |
|---|---|
| No trip ID; refunds/disputes/voids appear as a negative record sharing the trip's key (~101k groups in yellow) | Grain = fare record, not trip. Uniqueness tested on `total_amount >= 0` |
| 17 duplicate groups from vendor 2 after filtering reversals (likely resubmissions) | Accepted baseline: `warn_if >0`, `error_if >100` |
| Pickup month outside the source file's month (56 yellow, 18 green) | Custom generic test `pickup_in_source_file_month` with thresholds |
| Payment type 0 = Flex Fare (added to TLC dictionary 2025); several meter fields null | Documented; `payment_types` seed |

## How to run

    python3 -m venv .venv && source .venv/bin/activate
    pip install -r requirements.txt
    dbt deps
    dbt build
    dbt source freshness

Requires a Databricks SQL warehouse and a `~/.dbt/profiles.yml` with profile `nyc_taxi`.
