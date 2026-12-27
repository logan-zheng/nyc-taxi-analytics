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

## Week 2 (Dec 7–13)
- Shipped:
  - PR #6 `payment_types` + `rate_codes` seeds (TLC dictionary, Mar 2025), typed via `+column_types`
  - PR #7 `int_trips_unioned` (table): yellow + green via `dbt_utils.union_relations`,
    `service_type` column, first singular test (row count = sum of sources)
  - README: materialization choices for every layer
  - Finished dbt Learn: Materializations Fundamentals; Analyses and Seeds
- Learned:
  - Materializations: view vs table vs incremental vs ephemeral; config precedence
    (model `config()` > YAML > `dbt_project.yml`)
  - `is_incremental()` is false on first run and with `--full-refresh`, which is why
    `{{ this }}` filters go inside the `if` block
  - `union_relations` matches columns by name (`union all` matches by position), fills missing
    columns with typed nulls, casts to the first relation's types; needs relations built first
  - Singular tests: return failing rows; check they can fail
  - Test where data can change, not every layer (no repeat `relationships` tests on the union)
  - YAML gotchas: missing `columns:` turns config into description text silently;
    `: ` inside unquoted text; spaces after commas in seed CSVs
  - Counts: 9,554,778 yellow + 167,585 green = 9,722,363 (green 1.7%)
- Applied at work: ideas behind seed that some of the small tables can stay as a csv. 
- Stuck on:
  - `dbt seed` ran 5+ min: the sql warehouse was not on.
  - Merged PRs before pushing review fixes (3 times). Fix: push fixes → re-check → merge
  - Old dbt Learn course names changed on learn.getdbt.com
- Next week's one deliverable: generic + singular + one custom generic test, severity configs,
  source freshness (Week 3: testing)

## Week 3 (Dec 14–20)
- Shipped:
  - PR #9 custom generic test `pickup_in_source_file_month` on yellow + green staging;
    blanket `severity: warn` replaced with `where` filters + `warn_if`/`error_if` thresholds;
    `store_failures` on; README overview + typo fixed
  - PR #10 `_loaded_at` load timestamp on all raw tables + source freshness
    (warn 35 days / error 45, zones excluded)
  - Finished dbt Learn: Advanced Testing
- Learned:
  - 4 test types: built-in generic, package generic, singular, custom generic
    (`{% test %}` in `tests/generic/`). Make it generic once it applies to 2+ models
  - `severity: warn` disables `error_if` entirely. For "warn a little, fail a lot", keep
    severity default and set both thresholds
  - Precise exception → `where` (reversals: `total_amount >= 0`);
    explained-but-imprecise exception → thresholds (bad pickup dates, vendor 2 resubmissions)
  - Week 1 grain finding was *almost* right: after filtering reversals, 17 yellow duplicate
    groups remain, all vendor 2 (16 near-identical pairs + 1 exact copy), likely resubmissions
  - Bad pickup months: 56 yellow (0.0006%), 18 green (0.011%)
  - Source freshness: `dbt source freshness` is a separate command (not in `dbt build`);
    needs a load-time column, not an event-time column; v1.10 puts `freshness` and
    `loaded_at_field` under `config:`; `freshness: null` to exclude a table
  - Generic test bugs: referencing the pre-alias column name; comparing a timestamp to a month
- Applied at work: freshness check on a Guest Health model
- Stuck on:
  - YAML indentation: `store_failures` outside `config:` was silently ignored
  - README fixes left out of merged PRs again; now reading the Files tab before every merge
- Next week's one deliverable: dbt docs generated, README tidied, M1 LinkedIn post
  (Week 4, light holiday week, closes M1)

## Week 4 (Dec 21–27): M1 complete
- Shipped:
  - PR #12 `models/docs.md`: doc blocks for every shared trip column; all columns on
    yellow, green, zones and `int_trips_unioned` documented via `{{ doc() }}`
  - `docs/lineage.png`: lineage graph (sources → staging → intermediate, seeds)
  - README: lineage, data quality findings table, how-to-run
  - Finished DataCamp: Intermediate dbt
- Learned:
  - Snapshots (SCD2): `timestamp` strategy (trusts `updated_at`) vs `check` (compares listed
    columns; for sources without a reliable `updated_at`). `dbt_valid_to = null` = current
    version. Snapshots keep history across runs, so they can't be rebuilt from scratch like
    a model: they run separately in `snapshots/`
  - Doc blocks: write once, reuse with `{{ doc('name') }}`; block names can't start with `_`
  - `dbt docs generate` (builds `manifest.json` + `catalog.json` + `index.html`) vs
    `dbt docs serve` (local site); `catalog.json` comes from querying the warehouse
  - Descriptions should record what the data actually does (reversals, Flex Fare nulls,
    vendor 2 resubmissions), not restate column names
- Applied at work: snapshots setting apply to data tables
- Stuck on:
  - Lineage screenshot missed from the first docs commit
  - README update pushed straight to main (no PR)
- Next week: buffer week (Dec 28 – Jan 3): rest. M2 starts Jan 4:
  Kimball ch. 1–2 + bus matrix

## M1 retrospective (Nov 30 – Dec 27)
- 12 PRs merged. Staging (yellow, green, zones) + `int_trips_unioned`, 2 seeds,
  1 macro, 1 custom generic test, 24 tests total, source freshness, full docs
- Biggest finding: grain is fare record, not trip (reversal pairs + vendor 2 resubmissions)
- Biggest habit fixed: read the PR's Files tab before merging. Fixes were left out of
  merges 4 times in Weeks 1–3; none in Week 3–4 PRs after the rule
- Carry into M2: decide `fct_trips` grain (net vs. flag reversals; handle resubmissions)
