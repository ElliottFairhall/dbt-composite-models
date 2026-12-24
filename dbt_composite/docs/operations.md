# Operations

Last updated: 2026-12-09 · commit fa58582ac

How to build, run, schedule and check the project. For what the models are, see [architecture.md](architecture.md).

## Run order

On every scheduled run the projects build one at a time in the order of `composite_projects/order.yml`
(`python tools/dbt_pipeline.py deploy`, or the task graph below), and then, in each project that has them:

```bash
dbt build --vars '{demo_feeds: false, trigger_type: scheduled}'   # models, then tests
dbt run-operation record_dq_metrics                               # data quality scores of that project's models
dbt source freshness                                              # in the feeds project: are the feeds loading
```

| Step | Writes | Why this order |
| --- | --- | --- |
| `dbt build` | dimensions, facts, reports, `dbt_run_log` (by hook) | dbt orders models and tests itself |
| `record_dq_metrics` | `dq_metrics` | Measures the tables the build just wrote |
| `source freshness` | nothing | Reports on the feeds; fails on stale loads |

The run facts (`fact_pipeline_run`, `fact_alert`) read the log as it stood **before** the current run, so they show the
previous run's results. One extra `dbt run --select metadata` after the others brings them up to date.

First time only, create the run log so the hook has somewhere to write: `dbt run --select dbt_run_log`.

## Variables

Set in `dbt_project.yml`, overridden with `--vars`. All values below the first block are placeholders for you to set.

| Variable | Default | Effect |
| --- | --- | --- |
| `demo_feeds` | `true` | `true` reads the sample seeds for six customer-service feeds; `false` reads `INTEGRATED_DB` for every feed |
| `domains` | unset | Build only these domains (see [architecture.md](architecture.md#domains)) |
| `reporting` | `true` | Build the 122 reports; set `false` for any DuckDB build or a domain subset |
| `trigger_type` | `manual` | Label written to the run log |
| `calendar_start`, `calendar_end` | 2015-01-01, 2040-12-31 | Range of `dim_date` |
| `fiscal_year_start_month` | 1 | Fiscal calendar |
| `holidays`, `dayparts`, `shifts`, `peak_hours` | placeholders | Feed `dim_date` and `dim_time` |
| `dq_pass_pct`, `dq_warn_pct` | 99, 95 | Score thresholds for PASS and WARN |
| `dq_min_key_completeness` | 99 | A feed key column must be filled at least this often |
| `dq_max_age_hours` | 48 | A model's newest load may be this old |
| `dq_max_drop_pct` | 50 | A table losing more than this share of rows warns |
| `alert_owner_team` | Data Engineering | Owner written to alerts |
| `report_usage_days` | 30 | History read for report usage |

## Connecting

`profiles.yml` has two targets.

- `dev` is DuckDB, used by the check scripts. `COMPOSITE_DB_DIR` sets where the files go.
- `snowflake` reads `SNOWFLAKE_ACCOUNT`, `SNOWFLAKE_USER`, `SNOWFLAKE_PASSWORD`, and optionally `SNOWFLAKE_ROLE`
  (default `DBT_ROLE`), `SNOWFLAKE_WAREHOUSE`, `SNOWFLAKE_DATABASE` (default `DEMO_DB`) and `SNOWFLAKE_SCHEMA` (default
  `DBT_COMPOSITE`). Set them in the environment; never put a value in a file.

The default schema is a development one, because `MODELS_DB` already holds native tables with the same names.

### Grants the role needs

Tried on the trial account on 17 December 2026, running the project as `DBT_ROLE` from Snowflake tasks:

- read on the feed tables, create on the target schema (the build ran with these);
- `IMPORTED PRIVILEGES` on the `SNOWFLAKE` database, for `fact_report_usage`. Without it the `metadata` job fails with
  "Object 'SNOWFLAKE.ACCOUNT_USAGE.ACCESS_HISTORY' does not exist or not authorized"; with it the job passes. The view
  also needs an Enterprise edition account;
- the existing `DBT_ROLE` script in `sql_scripts` was written for `solutions/dbt_scd2`, not for this project.

### Reader role

`deploy/reader_role.sql` makes `DBT_COMPOSITE_READER` (run once, as an administrator, before the first build). Every
report's post-hook (`grant_reader`) gives it SELECT on that report, again on every run because a replaced dynamic table
loses its grants. The role has no access to the feed databases, dimensions or facts. Set the `reader_role` variable to
`''` to turn the grants off. Checked by `scratch/dbt_composite_trial_checks/reader_check.py` (reads a report, refused a
feed, a fact and a dimension), with secondary roles switched off: a user's other roles would otherwise hide a gap.

## Schemas

On Snowflake each domain has its own schemas in `DBT_COMPOSITE_DB` (`composite_core/macros/schemas.sql`; DuckDB keeps
one schema):

| Schema | Holds |
| --- | --- |
| `<DOMAIN>_STG` | staging views and history tables |
| `<DOMAIN>` | dimensions, facts, bridges and reference seeds; what other domains read |
| `<DOMAIN>_RPT` | the reports on that domain |
| `OPS` | run log, quality scores, alerts, normalisation and deployment records |
| `DBT_COMPOSITE` | the dbt project objects and tasks only |

A domain's facts use dimensions that other domains own, such as customer and date. Its schema holds a view of each
(`ORDERS.DIM_CUSTOMER` reads `SHARED.DIM_CUSTOMER`), so no domain has facts without dimensions, with one definition
and one copy of the data. The list comes from the facts' key columns (`generate_projects.py` writes
`composite_core/macros/conformed_list.sql`); each project makes its own at the end of its run.

An account built before this has its tables in `DBT_COMPOSITE`. Move them once, before the first build, so history and
logs are kept: `python tools/move_to_domain_schemas.py -c <connection>` shows what would move, `--apply` renames them.
Old views and dynamic tables stay behind and can be dropped by hand. `--vars '{domain_schemas: false}'` keeps one
schema.



Publish each project's object first (`python tools/dbt_snowflake.py <project> -c <connection>`, for every name in
`composite_projects/order.yml` except `demo`, then `composite`). `python generate_tasks.py` then writes
`deploy/tasks.sql`: one task per project (`BUILD_<PROJECT>`), each `EXECUTE DBT PROJECT` of its own object, starting
when the projects it reads have succeeded. `BUILD_FEEDS` (the feed tests) is the root, daily at 05:00 UTC;
`BUILD_COMPOSITE` runs the project-wide tests last; a finalizer logs failures.

- **Start it:** run `deploy/tasks.sql` once, then `SELECT SYSTEM$TASK_DEPENDENTS_ENABLE('<root>')`. Tasks start
  suspended. Change a task only with the root suspended.
- **Run it now:** `EXECUTE TASK DBT_COMPOSITE_DB.DBT_COMPOSITE.BUILD_FEEDS`.
- **A failure:** only the projects that read the failed one (directly or through others) do not run. The finalizer
  writes each task that did not succeed to `COMPOSITE_TASK_LOG` with the error; a task that was held up leaves no row.
- **One schedule:** every feed has to land before 05:00 UTC. A project whose feed lands at another time needs its own
  graph with its own root and schedule.
- **Cost:** 29 tasks ran in under seven minutes on the trial's X-Small warehouse.
- **Old tasks:** an account that ran the earlier one-task-per-domain graph still holds `COMPOSITE_<DOMAIN>` tasks,
  suspended. Drop them by hand.

## Personal data and masking

`classification.yml` lists, by column name, what each personal or sensitive column holds (name, email, pay and so on).
On Snowflake every build tags those columns, and the masking policies hang off the tag, so a tagged column is masked
without any per-table work. Policies and tags are deployed by `sql_scripts/90_DEMO_DB/DBT_COMPOSITE` (V02007, V02008);
deploy them before the first build, or turn tagging off with `--vars '{classification: false}'`.

Values are in the clear for `DBT_ROLE` (it refreshes the dynamic tables), `DATA_PLATFORM_ADMIN`, and holders of
`<DOMAIN>_READ_UNMASKED` for the domain that owns the table. Everyone else sees `*****`, or no value for numbers and
dates. A new column that looks personal fails `tools/lint_models.py` until it is added to `columns` or `not_personal`.
Failed-test rows (`DBT_TEST__AUDIT`) are not tagged: grant that schema to nobody.

## Roles

`generate_roles.py` writes the roles (`sql_scripts/90_DEMO_DB/DBT_COMPOSITE/V004__roles/V02009`), deployed by the
pipeline. Per domain: access roles hold the grants, job roles are built from them.

| Job role | Holds | Can |
| --- | --- | --- |
| `<D>_USER` | `<D>_REPORT_READ` | read the domain's reports, masked |
| `<D>_LEAD` | `<D>_READ_MASKED` | also its dimensions and facts, masked |
| `<D>_MANAGER` | `<D>_READ_UNMASKED` | the same in the clear, its own domain only |
| `<D>_ADMIN` | `<D>_WRITE_MASKED` | insert, update, delete, seeing masked values |
| `DATA_PLATFORM_ADMIN` | every `<D>_WRITE_UNMASKED` | everything, in the clear |

Grant job roles to people; they are not granted to anyone by the script. No business role reads staging, history or
`OPS`. Grants cover future objects, so a rebuild keeps them. `SHARED` belongs to the customer domain. Job roles sit
under `SYSADMIN`, so an account administrator sees everything. A change made by hand to a built table is overwritten by
the next build, and an admin must not write back a value they only see masked.

## Clustering

The large event facts and bridges have clustering keys (`composite_core/macros/clustering.sql`): the date they are filtered by,
with legal entity first where reports are per entity. Dimensions, small facts and reports have none. Snowflake
reclusters in the background and bills for it, which starts to matter only when a table spans many micro-partitions.
`--vars '{clustering: false}'` leaves tables without keys (a key already set stays until
`alter table ... drop clustering key`). On real data, re-check with `dbt run-operation auto_cluster_review`.

## Environments

One environment, dev and prod, or dev, test and prod, in one account or several: see [environments.md](environments.md).
Every database, role prefix, warehouse and schedule comes from `environments.yml`.

## Tidying up an account

`python tools/tidy_trial.py -c trial` lists what the schema split left behind (old views, report tables and tasks in
`DBT_COMPOSITE`, the retired table, test roles) and changes nothing. Add `--apply` to remove it.

## Refresh of report tables

Snowflake refreshes a report table either incrementally (only what changed) or in full. 74 of the 107 are set to
incremental (`refresh_mode` in each model, switched together with `--vars '{report_refresh_mode: AUTO}'`); the other 33
stay full, for these reasons:

- **uses today's date in the figures** (12): `dt_ap_aging_summary`, `dt_ap_ar_aging`, `dt_ar_aging_summary`, `dt_chargeback_summary`, `dt_customer_lifetime_value`, `dt_customer_marketing_360`, `dt_gl_trial_balance`, `dt_po_tracking`, `dt_subscription_health`, `dt_ticket_backlog`, `dt_user_retention_daily`, `dt_workforce_metrics_monthly`
- **outer join on a range or inequality** (10): `dt_dora_metrics_weekly`, `dt_feature_adoption`, `dt_feature_adoption_monthly`, `dt_incident_metrics_monthly`, `dt_jira_delivery_daily`, `dt_mrr_movement_daily`, `dt_product_usage_daily`, `dt_recruiting_source_monthly`, `dt_user_activity_daily`, `dt_vendor_performance`
- **Snowflake fails to load it incrementally (internal error)** (4): `dt_cash_flow_monthly`, `dt_channel_spend_revenue`, `dt_forecast_accuracy`, `dt_vendor_scorecard_monthly`
- **uses a percentile or median** (4): `dt_dora_metrics_monthly`, `dt_support_metrics_daily`, `dt_time_to_hire_monthly`, `dt_time_to_hire_weekly`
- **subquery in the query** (3): `dt_revenue_cohort_monthly`, `dt_subscription_churn_daily`, `dt_subscription_metrics_daily`

Checked on the trial: after removing 2% of the rows of the 43 facts behind them, and after restoring them, every
incremental table matched its own query run from scratch. Their `record_updated_timestamp` is when the data behind
the row last changed, not when it was calculated. Whether incremental saves credits depends on how much of the data
changes between refreshes; Snowflake advises it where that is under about 5%, so re-check on real volumes.

A report dbt leaves unchanged keeps its old contents until its next scheduled refresh, which can be a day away. If the
facts under it were loaded since, it is empty and its `has_rows` test warns. Before it builds the `reporting` project, the
pipeline (`tools/refresh_reports.py`) refreshes every active report that holds no rows, so the test measures the data. A
report that cannot be refreshed is logged and the build carries on.

## First run on Snowflake

Done on a trial account with made-up feeds; [testing-plan.md](testing-plan.md) says what is still to test.
On another account, a sensible order, each step checked before the next:

1. In `metadata`, `dbt run --select dbt_run_log`; then build `feeds`, `reference_data`, `shared` and `orders` with
   `reporting: false`, in that order, with what `orders` reads (see `order.yml`).
2. Check `dq_scores` and `dbt test` before anything else is built.
3. Add the metadata models and `record_dq_metrics`.
4. Switch reports on a domain at a time. They are dynamic tables, and history dimensions are rebuilt as tables each run,
   so dynamic tables that read them refresh in full. Check credit use before scheduling.

Things to look at on that run, because DuckDB cannot show them: the incremental `merge` of the facts, the rebuild cost
of Type 2 dimensions, `rows_affected` in `dbt_run_log`, the `TO_DATE(TO_VARCHAR())` expression in the payments semantic
model, and `fact_report_usage`.

## Semantic views

A semantic view tells Snowflake, and Cortex Analyst, which tables to join, which columns to group by and which figures
to add up, so a question in plain words can be answered from the facts and dimensions. They are generated, not written:

```bash
python generate_semantic_views.py            # writes semantic_views/<domain>.sql
```

`generate_semantic_views.py` takes a domain's facts and dimensions, and the dimensions its facts link to in other
domains, from the models. Each column's type, role and description come from the data dictionary, and each link becomes
a join. Per fact it adds a row count, and a total for each money column (a number with two decimals that is not a price,
a rate or a ratio). Ratios stay as columns because they cannot be added. Every domain with facts has a view; add one
to `DOMAINS` in the script.

Dimensions that many domains share are defined once. `shared` (customer) and `reference_data` (employee, currency,
location, legal entity and others) have views of their own that hold dimensions only, and `products` is both a domain and a
source. A domain that uses one of their dimensions does not repeat it; it imports it with Snowflake's composable
semantic views:

```sql
IMPORTS (
    SHARED.SHARED_SEMANTIC_VIEW DIMENSIONS (customer.*)
)
```

so `customer.customer_segment` works in every view that imports it, and a relationship can point at it. The deployment
creates the views in import order, and a circle of imports is refused (`BASES` in the script says which views others may
import from). Composable semantic views are an open preview feature in Snowflake, so check the syntax again when the
feature goes to general availability.

The deployment creates each view with `tools/semantic_views.py`, after the models are built and with the same role and
database as dbt, so the view sits in the domain's schema (`FINANCE.FINANCE_SEMANTIC_VIEW`). A semantic view holds no
data, so the file replaces it whole and a second run changes nothing. A view that cannot be created fails the
deployment. `tests/test_semantic_views.py` fails when the committed SQL is not what the generator writes.

Ask it a question with the `SEMANTIC_VIEW` function. Metrics come from different facts, and the dimensions they share
join them:

```sql
SELECT * FROM SEMANTIC_VIEW(
    FINANCE.FINANCE_SEMANTIC_VIEW
    METRICS ar_invoice.total_line_total, ap_bill.total_bill_total
    DIMENSIONS legal_entity.legal_entity_name
);
```

The reader role (`DBT_COMPOSITE_READER`) can ask questions of every view: after each view is created the pipeline gives
it `USAGE` on the schema and `SELECT` on the view, and nothing on the tables under it, so it still cannot read a table
directly. Masking applies as for any role: through a view the reader sees `*****` for a tagged personal column (names,
emails) and no value for a tagged number (salary), checked on the dev database. If you test this yourself, run
`USE SECONDARY ROLES NONE` first: a login that also holds `ACCOUNTADMIN` otherwise brings that role's access with it
and shows everything in the clear. A grant that fails is logged and the reader stays out.

## Check scripts

All use DuckDB and made-up feeds. They prove the logic, not Snowflake behaviour.

| Script | Checks |
| --- | --- |
| `run_scenarios.py` | Customer service: changes, late arrivals, reruns, a switched-off domain (18 checks) |
| `run_all_domains.py` | Every domain builds, every test passes, every link resolves, a rerun changes nothing, the standard tests catch damage (9 checks) |
| `run_reporting_check.py` | All 122 reports translate to DuckDB, are created and return rows (`vw_reporting_health` may be empty: it needs Snowflake) |
| `run_semantic_check.py` | The semantic models against the built tables |
| `run_quality_check.py` | Clean data scores clean; nine injected faults are each caught; the metadata facts fill (34 checks) |
| `generate_docs.py` | Rewrites `docs/models/` and `docs/reports.md` from the code |
| `generate_tests.py` | Adds standard dbt tests (`not_null`, `relationships`, `accepted_values`, `dbt_utils` ranges, expressions and recency, `has_unknown_member`, `has_rows`) to the model yml; adds only what is missing |
| `generate_comments.py` | Fills missing `description:` entries in the model yml, which become Snowflake comments |
| `generate_mappings.py` | Rewrites `docs/mapping/`, `docs/dictionary/` and `docs/glossary-business.md` from the code and the original table scripts |

```bash
pip install dbt-core dbt-duckdb sqlglot pyyaml duckdb
python run_quality_check.py
```

## Table and column comments

Every model has a `description:` in its folder's yml, and so does every column that has a description in the
[data dictionary](dictionary/README.md). `persist_docs` (set for the whole project in `dbt_project.yml`) writes them to
Snowflake as table and column comments each time dbt builds the model. Nothing is run by hand.

| Object | Comment |
| --- | --- |
| Dimension, fact, bridge | The original table comment, then how dbt builds it: kind, key and feed |
| Column | The original column comment, or a standard sentence for columns dbt adds |
| History table (`ods_*`) | What it holds and what it reads |
| Report | The original comment, then what it reads. Table comment only, no column comments |
| Metadata and data quality models | Written in `special_columns.py` |

To see them in Snowflake:

```sql
SELECT table_name, comment FROM <database>.information_schema.tables WHERE table_schema = '<schema>';
SELECT table_name, column_name, comment FROM <database>.information_schema.columns WHERE table_schema = '<schema>';
```

To change one, edit the `description:` in the yml and rebuild the model; then run `generate_docs.py` and
`generate_mappings.py` so the documents show the same words. A description in the yml always wins over the generated one.
`generate_comments.py` only fills descriptions that are missing, so it is safe to run again after adding a model.

Checked on DuckDB: `run_all_domains.py` compares 3,818 table and column comments against the yml after a build. Not
checked on Snowflake. TODO: verify there that comments appear on the incremental facts after a `merge`, on the dynamic
tables, and on the `ods_*` tables, whose SCD2 materialisation is shared with `solutions/dbt_scd2` and may not call
`persist_docs`. Every column now has a description. 47 of them were drafted from the column name (marked *curated* in the dictionary) and need an owner to confirm them.

## dbt v2

The project parses with the dbt v2 parser (formerly Fusion). Check it after any yml or config change:

```bash
dbt parse --use-v2-parser
```

dbt v2 rejects keys it does not know, so the project keeps custom settings where v2 expects them:

| Setting | Where it goes |
| --- | --- |
| The `meta.dq` rules in the model yml | `config: meta: dq:` |
| `freshness` on a source, `loaded_at_field` on a feed table | Under that source's or table's `config:` |
| The history settings of `stg_*` and `ods_*` models (`key_columns`, `history_mode`, `protect_history` and the rest) | `config(meta={...})` in the model SQL |

The shared history macros read each setting from `meta` first and from the plain config key second, so projects still
written the old way keep working.

All five check scripts also pass on dbt v2 (`dbt-oss` 2.0.15) with DuckDB. To run them, install `dbt-oss`, `duckdb`,
`sqlglot`, `pyyaml` and `pytz` in their own environment. Pin the Python `duckdb` package to the version of the driver
dbt v2 downloads (1.5.4 at the time of writing, in `%LOCALAPPDATA%\com.getdbt\adbc`): a newer one writes database
files the driver cannot open. The scripts read test results from `run_results.json`, because the console output of the
two versions differs.

dbt v2 commits after every statement and never opens a transaction itself, so the shared `dbt_scd2` history
materialisation and `scd2_backfill` send their writes and the final integrity check (no key with two current rows)
as one batch (macro `scd2_apply_atomic`). On dbt v2 the batch has its own `begin transaction` and `commit`; on dbt
1.x it runs inside the transaction dbt has opened. A failed check therefore undoes every write of the run on both
versions: the `dbt_scd2` scenarios pass 84 of 84 on each. On DuckDB the batch is a multi-statement query that stops
at `error()`; on Snowflake it is one Snowflake Scripting block (`execute immediate $$ ... $$`) that rolls back and
raises. TODO: verify the Snowflake block on a trial run before running the history models on Snowflake; only the
DuckDB form has been run.

## When something goes wrong

| Symptom | Likely cause | Look at |
| --- | --- | --- |
| A fact has `-1` in a link | The dimension record has not arrived, or its domain is switched off | `dq_scores.waiting_for_a_record`; the next run repairs it when the record lands |
| `dq_completeness` fails on a feed | The integration loaded null IDs | The feed's key columns in `sources.yml` |
| `source freshness` errors | A feed has not loaded for seven days | `loaded_at_field` is `load_timestamp` |
| `--full-refresh` refuses on an `ods_*` model | History is protected on purpose | Set `meta={'protect_history': false}` in the model's config only if you mean to lose it |
| A report is empty | The data lacks the values it filters on | The report SQL, not the model |
| `fact_alert` shows nothing after a failure | It lags one run | `dbt run --select metadata` |

## Known limits

- Every run reads each feed in full. Large facts need a load-time filter and clustering.
- Keys are text hashes, where the existing tables use numbers.
- Table comments, clustering and immutability settings of the original tables are not carried over.
- A normal build does not apply a changed query to an existing dynamic table: it reports success and keeps the old
  one. After changing a report, build it with `--full-refresh --select <report>`.
- A fact takes only rows loaded since its last run. A row corrected without moving its load time (`load_timestamp`, or
  the column the model names) is not picked up. The current merge procedures move it; any other loader must too.
- History is what each run finds. The feeds are overwritten in place, so two changes to a record between two runs are
  kept as one, and history starts with the first run. A feed that holds every version of a record would need
  `history_mode: rebuild` on its `stg_*` model instead.
- Headcount reads each month's department from the employee record versions. A move takes effect when the source
  updates the record, and history starts with the first load, so earlier months show the first department seen.
- `DIM_CUSTOMER` is narrower than the existing table: about 39 columns (identity matching, consent, sync dates) have no
  feed.
- Three link groups depend on what a column holds: page path, marketing channel name and GL account number. TODO: verify
  against real data.

## History tables

| Setting | Standard | What it does |
| --- | --- | --- |
| `history_mode` | `latest` | `rebuild` keeps every version in the feed (see the feed contract) |
| `scd2_lock` | on | A run that finds another writing the same table stops. Claims are in `ADMIN_DB.OBSERVABILITY.SCD2_LOCK`, per database, and expire after 120 minutes |
| `type1_cols`, `type1_change_log` | 8 tables | Descriptions overwrite in place; old and new values are logged beside the table |

A failed history run also writes a row to `ADMIN_DB.OBSERVABILITY.SCD2_RUN_LOG`. If a run is killed and leaves a claim,
delete its row from `SCD2_LOCK` or wait for it to expire.
