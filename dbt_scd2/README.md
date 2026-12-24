# Metadata-driven SCD Type 2 for dbt (tested on DuckDB, written for Snowflake)

RAW (duplicates, dirty strings) -> STG view (clean, key, dedupe) -> ODS table (Type 2 history)

Each table needs only a few config lines. Columns, hashes, the STG view and the ODS table are all derived.

## Add a table

```sql
-- models/stg/stg_orders.sql
{{ config(meta={'key_columns': ['order_id'], 'load_ts_column': 'loaded_at', 'exclude_cols': ['batch_id']}) }}
{{ scd2_stg(source('raw', 'orders')) }}

-- models/ods/ods_orders.sql   (folder config already sets materialized='scd2')
select * from {{ ref('stg_orders') }}
```

## STG config (`scd2_stg`)

Settings go in `meta` (`config(meta={...})`, or `+meta:` in `dbt_project.yml`), because dbt v2 rejects config keys it
does not know. The macros read `meta` first and a plain config key second, so older models still work.

| Config | Meaning |
| --- | --- |
| `key_columns` | Business key columns. Several columns = composite hash. None = `full_row_hash`. |
| `key_strategy` | `natural`, `composite_hash` or `full_row_hash`. Derived from `key_columns` if omitted. |
| `load_ts_column` | Version timestamp: becomes `valid_from`, and orders duplicates (latest wins). Without it, `valid_from` is the run time. |
| `order_by` | Custom dedupe order. A `hash_diff` tie-breaker is always appended so the winner is deterministic. |
| `exclude_cols` | Kept in the ODS but ignored by change detection (audit columns). |
| `clean_rules` | Default for string columns (default `strip_invisible`, `trim`, `empty_to_null`). Also `collapse_ws`, `upper`, `lower`. `strip_invisible` removes zero-width space/joiners, word joiner, BOM and soft hyphen; `trim` covers tab, CR/LF, NBSP and the Unicode spaces U+2000-200A, 202F, 205F, 3000. |
| `clean_overrides` | `{column: [rules]}`; `[]` leaves a column untouched. |
| `type1_cols` | Columns overwritten in place on every version of the key (Type 1). They are excluded from `hash_diff`, so they never create a version. Declared once on the STG model; the ODS inherits it. |
| `history_mode` | `latest` (default): one row per key per run. `rebuild`: STG emits every distinct version (needs `load_ts_column` and a key). Inherited by the ODS. |

Order of operations: clean strings, then compute `row_key` and `hash_diff` on the cleaned values, then deduplicate.
Cleaning first means `'Smith '` and `'Smith'` never create a false version or a missed duplicate.

## ODS config (`materialized='scd2'`)

| Config | Default | Meaning |
| --- | --- | --- |
| `delete_handling` | `ignore` | `close` closes rows missing from the stage. Only for full-snapshot feeds. |
| `max_delete_pct` | 50 | Refuse to close more than this % of current rows in one run. |
| `allow_empty_stage` | false | Refuse `close` against an empty stage. |
| `fail_on_ambiguous_duplicates` | false | Fail instead of warn when duplicates disagree at the winning timestamp. |
| `protect_history` | true | Refuse `--full-refresh` on an existing history table. |
| `allow_type_drift` | false | Fail when a column's data type changes. |
| `type1_change_log` | false | Write old/new values of every Type 1 overwrite to `<model>_type1_log`. |
| `initial_valid_from` | - | Timestamp for the first load's `valid_from` (e.g. `1900-01-01`), so as-of joins before the first load resolve to the initial version. `latest` mode only. |
| `lock` | false | Claim-and-verify lock row in `ADMIN_DB.OBSERVABILITY.SCD2_LOCK`: an overlapping run of the same model fails fast. Also settable project-wide with var `scd2_lock`. `lock_timeout_minutes` (default 120) expires abandoned claims. |
| `allow_history_loss` | false | `rebuild` only: allow dropping versions older than the earliest version the stage still holds. |

New STG columns are appended to the ODS automatically; dropped columns are tolerated. Every run logs
`new / changed / unchanged / deleted / stale_ignored / duplicates_collapsed / ambiguous_keys`.

## Choosing `latest` or `rebuild`

- `latest` is cheap and incremental, but within one load only the newest version of a key survives, and a row older than
  the current version is ignored (logged as `stale_ignored`).
- `rebuild` keeps every distinct version, drops consecutive repeats, and sets `valid_to` from the next version's start.
  It needs the RAW table to hold the full history. Only keys whose stored history differs from the stage are rewritten.
  It refuses to run if it would delete versions older than anything the source still holds (for example after a RAW purge).
- A common set-up: `rebuild` for tables with late or multi-version loads, `latest` for everything else.
- If different column groups change at different rates and need separate history, split the table into two STG/ODS pairs
  that share the key (one per column group) and join them in a view.

## Run audit (ADMIN_DB.OBSERVABILITY)

Every `scd2` model run writes one row to `ADMIN_DB.OBSERVABILITY.SCD2_RUN_LOG`: run time, `invocation_id`, model,
status, `history_mode`, and the counters (`stage_rows`, `new_rows`, `changed_rows`, `unchanged_rows`, `deleted_rows`,
`stale_rows`, `type1_updates`, `duplicates_collapsed`, `ambiguous_keys`) plus a message. Failed models are recorded by the
`on-run-end` hook with the error text. Change the location with the vars `scd2_audit_database`, `scd2_audit_schema`,
`scd2_audit_table`, or switch it off with `scd2_audit_enabled: false`.

The schema and tables are created only when missing. In this repository they are pre-created by
`V01989` and `V01990`, and `V01996__DBT_ROLE.sql` grants the dbt role access, so it needs no
`CREATE` privilege on `ADMIN_DB`.

A Snowflake event table is not used: event tables capture logs and traces
emitted from inside Snowflake code (procedures, UDFs). dbt runs from outside, so a plain table is the right fit.

## Scratch tables and concurrency

- The stage is a TEMPORARY table on Snowflake (an ordinary table on DuckDB). Scratch names end in the run id, so a run
  only cleans up its own leftovers (`on-run-end` hook `scd2_cleanup_stages`) and never touches a concurrent run's tables.
  Sweep old orphans with `dbt run-operation scd2_cleanup_stages --args '{all: true}'`.
- All DDL and reads happen first. The history changes (close, insert or rebuild rewrite, Type 1 overwrite) and a check
  that no key has two current rows are then sent as ONE batch (`scd2_apply_atomic`); if the check fails, every change
  rolls back. The batch brings its own transaction on dbt v2, which commits after every statement, and runs inside
  dbt's transaction on dbt 1.x. On Snowflake it is a single Snowflake Scripting block.
  Concurrent runs of the same model queue on Snowflake's table lock instead of interleaving.
- Set `lock: true` (or var `scd2_lock: true`) if you would rather have an overlapping run fail immediately with a message.
  This is a claim-and-verify protocol, so two runs starting at the same instant cannot both win.
- Because the changes are atomic, a failed run no longer relies on "self-healing"; it simply rolls back and is rerun.

## Backfilling older history

`rebuild` can restore history only if RAW still holds it. To add history older than an existing table's first load:

1. Load the older rows (an archive, earlier snapshots, or a Time Travel extract) into RAW with their original timestamps.
2. Build an STG model over it with `meta={'history_mode': 'rebuild'}`.
3. Run `dbt run-operation scd2_backfill --args '{model: ods_x, history: stg_x_hist}'`.

For every key already in the table it adds the versions that start before the table's earliest `valid_from` and closes the
last one exactly where the first version begins. If that version has the same content as the existing first version, the
first version is extended backwards instead of repeating it. Nothing else is changed; a second run does nothing. It is
logged to the audit table with `history_mode = 'backfill'`. Intermediate versions that were lost earlier are not restored
this way; use a `rebuild` model for that.

If there is no older data, `initial_valid_from` gives the first version an explicit start date instead.

## Data-quality tests (`tests/generic`)

`scd2_one_current_row`, `scd2_valid_range`, `scd2_contiguous_history`, `scd2_current_matches_stage`,
`scd2_no_untrimmed_strings`, `scd2_no_invisible_chars`, `scd2_history_matches_stage` (rebuild mode),
`scd2_no_ambiguous_duplicates` (warn), plus `unique` / `not_null` on keys and hashes.

## Reusable tests and operations (`tests/generic`, `macros/reconcile|audit|utils`)

From the dbt macro library reference. Generic tests: `null_rate_below`, `row_count_matches`, `sum_matches`,
`fingerprint_matches` (Snowflake `hash_agg`), `no_all_null_columns` (used on the ODS models, severity warn),
`row_count_matches_legacy` (reads `config.meta.legacy_table`). Run-operations: `reconcile_schemas` (row counts across two
schemas), `audit_stale_tables` (empty or stale tables from `information_schema`), `list_untested_models`. Helpers:
`get_model_meta`, `null_count` (`adapter.dispatch`). Its `log_run_results` was not added: `scd2_audit` already logs
runs.

`run_reusable_checks.py` gives each one good data it must accept and bad data it must reject: 25 cases on Snowflake,
and the portable ones on DuckDB. `run_scenarios.py` runs it at the end. The three operations stop with an error when
there is nothing to look at (a mistyped schema or path), so that cannot pass as a clean result.

## Design decisions

- **Hash design.** Columns are sorted by name and each value is labelled with its column name; NULLs are skipped.
  Reordering source columns, or adding a new column that is NULL for existing rows, does not change any hash,
  so schema drift never mass-versions history.
- **Keyless tables.** `full_row_hash` numbers identical rows (`hash-1`, `hash-2`) so legitimate duplicates stay distinct.
  History then means "which rows existed when", not "how an entity changed".
- **Late-arriving data.** In `latest` mode a changed row older than the current version is ignored and counted as
  `stale_ignored`; in `rebuild` mode it becomes a real historical version.
- **Self-healing.** Closing and inserting are separate steps; a failed run is repaired by the next run.
- **Deletes.** Only close rows when the stage is a complete snapshot; the guards stop a bad feed wiping history.

## Run the tests

DuckDB (no account needed):

```
pip install dbt-core dbt-duckdb
export DBT_PROFILES_DIR=$PWD
python run_scenarios.py
```

Snowflake (use a DEV database; the run creates seeds, views, tables and `ADMIN_DB.OBSERVABILITY.SCD2_RUN_LOG`):

```
pip install dbt-snowflake snowflake-connector-python
export SNOWFLAKE_ACCOUNT=... SNOWFLAKE_USER=... SNOWFLAKE_PASSWORD=... SNOWFLAKE_ROLE=... \
       SNOWFLAKE_WAREHOUSE=... SNOWFLAKE_DATABASE=DEV_DB SNOWFLAKE_SCHEMA=SCD2_DEMO
export DBT_PROFILES_DIR=$PWD
python run_scenarios.py --target snowflake
```

The harness drives three landing batches (customers, keyless products, accounts) and asserts history, cleaning,
deduplication, Type 1 overwrites, rebuild mode, idempotent reruns, schema drift, the guards, the audit log, scratch-table
cleanup, and that the DQ tests fail on deliberately corrupted data.

## Snowflake-codebase integration (Option A & Option B)

- **Flyway prerequisites (`sql_scripts/`):**
  - `00_ADMIN_DB/OBSERVABILITY/`: `V01989__OBSERVABILITY_SCHEMA.sql` and `V01990__SCD2_OBSERVABILITY_TABLES.sql` (`SCD2_RUN_LOG`, `SCD2_LOCK`)
  - `00_ADMIN_DB/V004__roles/V02005__PII_ACCESS_ROLE.sql`: the role the `MASK_PII_*` policies recognise (through `IS_ROLE_IN_SESSION`)
  - `90_DEMO_DB/SCD2_DEMO/V004__roles/V01996__DBT_ROLE.sql`: grants to `DBT_ROLE` on named objects only (the account bootstrap creates the role)
  - `30_MODELS_DB/SALES_CRM/V030__tables/V02004__DIM_ACCOUNT_TYPE1_LOG.sql`: masked Type 1 change log
  - `90_DEMO_DB/SCD2_DEMO/V026__schemas/V01992__SCD2_DEMO_SCHEMA.sql`: standalone demo schema for Option A (`--target snowflake`)
  - `10_RAW_DB/`: bootstrap plus `RAW_DB.REFERENCE_DATA.CUSTOMER` (`V01993`), `RAW_DB.PRODUCTS.PRODUCT` (`V01994`), and `RAW_DB.SALES_CRM.ACCOUNT` (`V01995`)
- **Option B (`models/enterprise/`):** Targets `INTEGRATED_DB` views (`VW_DBT_STG_DIM_*`) and `MODELS_DB` SCD2 tables (`DIM_CUSTOMER`, `DIM_PRODUCT`, `DIM_ACCOUNT`) when enabled:
  ```bash
  dbt build --select path:models/enterprise --target snowflake_enterprise --vars '{enable_enterprise: true}'
  ```
  Pass `enterprise_source_layer: integrated` to read from `INTEGRATED_DB.STG_DIM_*` instead of `RAW_DB`. A `post-hook` (`scd2_sync_enterprise_cols`) keeps `MD5_HASH`, `EFFECTIVE_FROM_DATE`, `EFFECTIVE_TO_DATE`, and `RECORD_*_TIMESTAMP` aligned with the native Snowflake stored procedures (`SP_LOAD_DIM_*`), which likewise maintain `ROW_KEY`, `HASH_DIFF`, `VALID_FROM`, and `VALID_TO`.

### Sharing the dimensions with the native loads

- Run **one loader at a time** per dimension: suspend `TASK_LOAD_DIM_*` before scheduling the dbt models. The two
  hash formats differ, so each switch creates one new version of every current row.
- The dimension scripts backfill `ROW_KEY`, `HASH_DIFF`, `VALID_FROM` and `VALID_TO` on existing rows.
- `tracked_cols` in each staging model lists the same attributes the native procedure versions on.
- Customer data passes through `int_enterprise_customer`, which maps source columns to dimension columns. Columns it
  does not supply stay `NULL` on versions dbt creates.
- The dimension DDL owns the column types (`allow_type_drift`). To add a column, change the DDL first.
- `DBT_ROLE` does not own the dimensions and has only read, insert and update rights on them. A new model needs its
  own grants in `V01996__DBT_ROLE.sql`.
- `DBT_ROLE` holds `PII_ACCESS_ROLE`. The dbt staging views read unmasked data, so keep reporting roles off them.

## Limitations

- The history scenarios pass on DuckDB and on Snowflake (trial account, 21 December 2026, signed in as `SVC_DBT`
  with only `DBT_ROLE`). The `snowflake_enterprise` target (Option B) is not part of them.
- All tracked columns version together. For independent history per column group, split the table (see above).
- History older than what any source holds cannot be recovered; `scd2_backfill` and `rebuild` can only restore what exists.
- The lock is advisory: it protects runs that use `lock: true`. Atomicity and the one-current-row check protect all runs.
- Overlapping runs have only been exercised through simulated lock rows and a forced integrity failure; two real runs
  started at once have not been tried.

## Changing what is tracked

Adding a column to `type1_cols` or `exclude_cols`, or changing `tracked_cols`, changes how every stored row is
fingerprinted. In `latest` mode the next run refreshes the fingerprint of each current row whose tracked values are
unchanged, and adds no version. It logs how many it refreshed.
