# Learning log

## Week 0 (Nov 23–29)
- Shipped: raw ingestion notebook, dbt project on Databricks, first source + staging model with tests
- Learned: dbt naming conventions (stg_<source>__<entity>, _ for config files); venv per project
- Applied at work:
- Stuck on: host got truncated in dbt init; dbt not found when venv not activated
- Next week's one deliverable: staging models for yellow + green trips, dbt_utils installed, one custom macros

## Week 1 (Nov 30 – Dec 6)
- Shipped:
  - PR #1 `packages.yml` + `package-lock.yml` (dbt_utils 1.4.2, metaplane/dbt_expectations 0.10.10)
  - PR #2 `analyses/jinja_practice.sql`: dynamic pivot via `dbt_utils.get_column_values`
  - PR #3 `stg_nyc_taxi__yellow_trips` with 7 tests
  - PR #4 `to_money` macro (+ macro YAML docs), yellow refactored to use it
  - PR #5 `stg_nyc_taxi__green_trips`, column names aligned with yellow
  - Finished dbt Learn: Jinja, Macros, and Packages
- Learned:
  - **Grain is fare record, not trip.** No trip ID in TLC data; ~101k duplicate key groups in yellow,
    all charge + full reversal pairs. Same pattern in green. Grain decision deferred to M2 `fct_trips`.
  - Payment type 0 = Flex Fare (TLC dictionary, Mar 2025). Always check the current dictionary.
  - Tests encode rules, not snapshots: `accepted_values` lists valid codes; `severity: warn` while investigating.
  - Databricks `float` = 4-byte; use `double` or `decimal`. `decimal(10,2)` for money.
  - Macros: `cast()` over `::` so expressions are cast whole. Check the compiled SQL, not the Jinja.
  - `package-lock.yml` pins exact versions; `dbt deps` required on fresh clones/CI.
  - dbt 1.10 test syntax: arguments under `arguments:`.
- Applied at work: convert some cast work into macro
- Stuck on:
  - `dbt build` hung: SQL warehouse cold start on Free Edition
  - Tests didn't run the first time (YAML not saved yet / `dbt run` vs `dbt build`)
  - Merged PR #3 before pushing review fixes → pushed a fix straight to main. Push fixes first, then merge.
- Next week's one deliverable: payment type + rate code seeds, and `int_trips_unioned`
  combining yellow and green (handle column differences)
