## Materialization choices

| Layer | Materialization | Why |
|---|---|---|
| Staging | view | 1:1 with sources, only light renames and casts. Only dbt models read it, never BI, so a view costs no storage, is always fresh, and its compute runs when `int_trips_unioned` builds. |
| Intermediate (`int_trips_unioned`) | table | Unions yellow + green (~_9.8M rows). As a view, every downstream query re-scans and re-unions both sources. As a table it costs extra time to once at build, then queries take less. Several marts will read it, so building it once pays off. A few hundred MB of Delta on Free Edition is negligible.|
| Marts (M2) | table | Power BI and ad-hoc analysts read these many times a day. A table means compute runs once per `dbt build` instead of on every dashboard refresh. Delta tables also get file stats and clustering. Switch to incremental when full rebuilds get slow. |
| Seeds | table (via `dbt seed`) | `dbt seed` always loads a CSV as a table. For a 7-row static lookup that's free: almost no storage, a reload takes seconds, and the CSV is version-controlled, so the table only changes when the CSV does. |
