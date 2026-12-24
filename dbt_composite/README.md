# Composite data models in dbt

223 source-agnostic models in 20 domains and four sector extensions that stay connected as data changes, and the 145
dynamic tables and views that report on them. Any source integrates by loading the staging tables; the models do the
rest.

## One dbt project per domain

Each domain is its own dbt project under `../composite_projects/` (29 of them: the domains, the sector extensions,
`feeds`, `reference_data`, `shared`, `metadata` and `reporting`). This folder, `dbt_composite`, holds no models: it has
the project-wide tests, the shared settings, the tooling, the check scripts and the documents.

- On Snowflake each domain has its own schemas (`ORDERS_STG`, `ORDERS`, `ORDERS_RPT`; run tables in `OPS`). See
  [docs/operations.md](docs/operations.md#schemas).
- A project reads another's **published** tables as `source('pub_<project>', ...)`, never its models. `public.yml` in
  each project lists what it publishes.
- `order.yml` gives the build order and what each project reads. A failed project holds up only what reads it.
- Shared macros and generic tests are in `../composite_core`, the history materialisation in `../dbt_scd2`.
- After adding or moving a model, or a read of another project: `python generate_projects.py`. It writes each
  project's `dbt_project.yml`, sources, `public.yml`, `order.yml`. Change shared settings in this folder's
  `dbt_project.yml`, not in a project's.
- To run dbt by hand on everything at once, make a one-project copy: `python flatten.py /tmp/flat`, then
  `dbt build --project-dir /tmp/flat --profiles-dir .`. To run one project:
  `dbt build --project-dir ../composite_projects/orders --profiles-dir .` (what it reads must be built already).

The split, why and what it broke: [docs/split-plan.md](docs/split-plan.md).

**Status: built and tested with made-up data on DuckDB, and as a dbt project inside Snowflake on a trial account
(12 December 2026).** Not yet run on real feeds. The existing SQL scripts are unchanged. To publish and run it, see
[Running the dbt projects inside Snowflake](../../docs/DEPLOYMENT.md#running-the-dbt-projects-inside-snowflake).

**Documentation:** [docs/](docs/README.md) has the architecture, how the models combine (with queries), a page per
domain generated from the code, data quality, metadata, operations and a glossary.

```
feed (staging table)  ->  history or latest row  ->  dimensions  ->  facts
```

## The interface: staging feeds carry business IDs

`../composite_projects/feeds/models/sources.yml` lists every feed, column and type. It differs from the current `INTEGRATED_DB` staging tables:

- A link to a dimension is sent as an ID (`CUSTOMER_ID`), never as a surrogate key (`CUSTOMER_KEY`).
- Where a dimension is identified by several columns, send all of them. An ad is `AD_ID` and its platform
  (`AD_PLATFORM`); weather is `WEATHER_DATE` and `LOCATION_ID`; a budget is `BUDGET_NAME` and `BUDGET_START_DATE`.
- Date and time keys are not sent where the model can derive them from a timestamp.
- Five new feeds: email message sends (`email_marketing`), list snapshots, subscription events, event types and
  order promotions. An order line is `ORDER_ID` and `ORDER_LINE_NUMBER` everywhere: the promotion bridge, returns and
  payments all send those two, so returns and payments use `ORDER_LINE_NUMBER` where the old staging had
  `ORDER_LINE_ID`.
- A column holds the value its target is keyed on, whatever it is called. Check these: page links need the page path,
  marketing channel links the channel name, and general ledger account links the account number.
- Customer interactions need `INTERACTION_ID` and `INTERACTION_TIMESTAMP`, which the current feed lacks.
- The customer feed also carries the status, lifecycle, scoring and consent columns that reports read.
- A dimension's ID must be unique across the systems that load it, unless `SOURCE_SYSTEM` is part of its identity.

Feeds are append-only: send a new row when something changes, and the latest wins.

## Deleted rows

A row deleted at source is never removed. The feed sends it again with `is_deleted` as `TRUE` and a new load time;
live rows carry nothing in that column (`FALSE` would give every record with history one new version).

- A dimension with history gets a new current version marked `is_deleted`. Earlier versions stay, so old facts and
  earlier periods still show the record.
- Any other dimension, fact or bridge keeps its row, with the flag.
- Totals and lists of current records read `{{ live('fact_order') }}` rather than `{{ ref('fact_order') }}`, which
  leaves deleted rows out, including from past periods. Use it in every new model that counts or lists.
- A legal erasure request is different: the data has to be removed, as a separate and deliberate process.

The `sql_scripts` merge procedures do not pass deletions on yet (testing plan, T3.4).

## How facts and dimensions stay connected

| Situation                             | Behaviour                                                                   |
| ------------------------------------- | --------------------------------------------------------------------------- |
| Key                                   | A hash of the business ID, built the same way by the dimension and the fact |
| History dimension changes             | A new version. Each fact points at the version current when its event happened |
| Other dimension changes               | Overwritten                                                                 |
| Fact arrives before what it points to | Points to the unknown member `-1`, then reconnects on a later run           |
| Same row sent twice, or a rerun       | One row, no change                                                          |

`relationships` tests require every link to find a row. `warn_unresolved_links` lists facts still waiting.

## Calendar and time of day

`DIM_DATE` (2015 to 2040, key `YYYYMMDD`) and `DIM_TIME` (every second, key `HHMMSS`) are models in `reference_data`,
because nothing else filled them and 42 reports join to them. Facts derive their date and time keys the same way. What
counts as a fiscal year, a holiday, a daypart, a shift or a peak hour is a business choice, set in `dbt_project.yml`:
`calendar_start`, `calendar_end`, `fiscal_year_start_month`, `holidays`, `dayparts`, `shifts`, `peak_hours`. **The
defaults are placeholders** (January fiscal year, no holidays, breakfast 05 to 10, lunch 11 to 16, dinner 17 to 21,
late night 22 to 04, peak 12 to 13 and 18 to 20): set your own.

## Semantic models

`semantic_models/` holds corrected copies of the ten `V064__semantic_models` files, which still describe the old tables.
Key columns are `VARCHAR` now. Columns the tables never had are fixed or removed (`CATEGORY` reads `MENU_CATEGORY`,
`UNIT_COST` reads `COST_OF_GOODS`, `TYPE` reads `OPPORTUNITY_TYPE`, `DISPUTE_REASON` reads `DISPUTE_REASON_CODE`,
`DISPUTE_DATE` is worked out from `DISPUTE_DATE_KEY`; `BRAND` and `CAMPAIGN_STATUS` are removed because no column
matches). The originals are untouched and also have those faults. `run_semantic_check.py` confirms every named column
exists with a compatible type. Use the copies when these models replace the tables; they point at `MODELS_DB`.

Nine more cover what had none: accounting (period balances by scenario with budget variance, chart of accounts,
entities, cost centres, receipts and payments), operations (OTIF, three-way match, cycle times, stock balances),
subscriptions (MRR, GRR, NRR), email marketing, engineering (deployments, change failure rate, PR cycle time),
paid media, product analytics (sessions, experiments), recruiting and customers (NPS, CAC, churn). The orders model
gained all-channel order lines with gross margin and returns; customer service gained first-contact resolution,
reopen, escalation and CSAT rates; sales gained quota attainment and workforce headcount and attrition. The sales
model's `win_rate` read `is_closed`, which it never declared; it is declared now.

`run_semantic_check.py` also computes every metric over its built table (Snowflake SQL translated to DuckDB), so a
metric naming an undeclared field or failing to parse is reported. Balance metrics (closing balance, stock value,
MRR, headcount) are point-in-time: their descriptions say not to add them across periods.

## Choose domains

In the one-project copy (`python flatten.py /tmp/flat`):

```bash
dbt build --project-dir /tmp/flat --profiles-dir . --vars '{domains: [orders, reference_data, customer]}'
```

Links into a domain that is not chosen are `-1`. The shared customer dimension is the domain `customer` (project
`shared`). Unset builds everything. The pipeline chooses by what changed instead (`tools/dbt_plan.py`).

## Reporting layer

`../composite_projects/reporting/models/` holds the former dynamic tables and views, as `dynamic_table` or `view` on Snowflake. Their SQL is
the original, with object names replaced by `ref()` and `source()`. A report is built only when every domain it reads is
chosen.

- **All 133 are on.** The 11 added for accounting are described below. The 22 that read tables nothing loaded now read new models built from those tables' own load
  procedures: `fact_email_campaign_daily` (totals of the email message feed), `fact_list_snapshot_daily`,
  `fact_subscription_mrr_movement`, `bridge_order_promotion`, `dim_ad_platform` (a fixed list in the model),
  `dim_feature`, and the existing `fact_customer_touchpoint`. The report that read `MARKETING.FACT_CUSTOMER_TOUCHPOINT`
  now reads the `customers` one, which has the same columns; that table has no load of its own.
- Events find their feature by **event name**, as the old load did, so `dim_feature` needs a unique name per source
  system (a test checks it).
- `DIM_DATE`, `DIM_TIME` and the metadata facts are models in this project, so every report reads built models.
- History dimensions are rebuilt as tables on each run, so dynamic tables reading them will refresh in full. Check cost
  before scheduling.
- Table comments, clustering and the immutability settings of the originals are not carried over.
- `--vars '{reporting: false}'` leaves the layer out. It is Snowflake SQL, so do that for any build on DuckDB.

## Accounting

The finance domain covers a multi-entity, multi-currency general ledger as most ERPs hold it. Every column is optional
in the sense that a business without cost centres, budgets or fixed assets leaves those feeds empty and the reports
still build.

- **Feeds:** exchange rates (`reference_data`), legal entities, cost centres and accounting periods (history or latest
  row), ledger period balances by scenario (`Actual`, `Budget`, `Forecast`, with a version), customer receipts and
  supplier payments as applications to invoices and bills, the fixed asset register and its depreciation. The ledger,
  AR invoice and AP bill feeds gained the legal entity, cost centre and intercompany partner.
- **Signs:** amounts are signed, debits positive and credits negative. `dt_balance_sheet_monthly` shows liabilities and
  equity as positive in `PRESENTED_BALANCE`.
- **Currency:** each entity has a functional currency. `fact_fx_rate_daily` gives one rate per day, pair and rate type
  (loaded pairs plus their inverses, each rate held until the next, the last one for two years ahead so that budgets
  convert). `macros/currency.sql` joins it. The balance sheet and intercompany reconciliation convert at the `Closing`
  rate to `reporting_currency` (default `USD`); the other reports stay in each entity's functional currency.
- **Reports:** balance sheet, budget and forecast variance (on signed amounts, favourable is actual at or below
  budget: less cost or more revenue), working capital (DSO, DPO, DIO, cash conversion cycle, current and quick
  ratios), cash flow by the direct method, journal entry testing (a risk score from audit flags), period close status,
  intercompany reconciliation, fixed asset roll-forward, collections and supplier payments.
- **Settings (vars):** `budget_scenario_version` and `forecast_scenario_version` (null sums every loaded version, so
  set them when more than one is loaded), `close_target_days` (5), `backdated_days` (30), `round_amount` (1000) and
  `intercompany_tolerance` (1).
- **What a client maps:** the chart of accounts' type, sub-type, cash flow category and group account, and the scenario
  names. The reports read those values; with others they return rows that do not classify.
- `dim_gl_account`'s `PARENT_ACCOUNT_KEY` now points to its own parent account. It pointed to the CRM `dim_account`.

## Operations (ERP flows)

- **Feeds:** a stock ledger (`stg_fact_inventory_transaction`: every movement in or out of a site, quantity and value
  signed in positive and out negative) and shipment lines (`stg_fact_shipment`). AP bill lines gained the purchase
  order line they are for.
- **Shipment flags:** `fact_shipment` carries `transit_days`, `days_late`, `is_on_time`, `is_in_full` and `is_otif`,
  so on-time-in-full is a measure on the fact rather than a report.
- **Derived facts** (tables built by their own SQL, in the domain folder, built and tested in every run):
  `fact_purchase_order_match` (three-way match status per PO line, price tolerance `match_price_tolerance_pct`, 2),
  `fact_procure_to_pay_cycle`, `fact_order_to_cash_cycle` and `fact_inventory_balance_monthly` (a row per product,
  site and month, carrying the balance through months with no movement). The ones that read AP or AR need the finance
  domain.
- **Portable SQL:** models are written with dbt's cross-database macros (`dbt.dateadd`, `dbt.datediff`,
  `dbt.date_trunc`) so that they build on DuckDB for the checks and on any warehouse, not only Snowflake. The
  reporting layer is the exception: it is Snowflake SQL.
- `fact_receiving`'s grain now includes `purchase_order_line_number`. A receipt covering several PO lines kept only
  one of them.
- Movement types and match statuses are fixed English values; a client maps its own codes to them.

## Business measures

Measures that need a period, a running total or a comparison are derived facts, built the same way:

- `fact_quota_attainment` (sales quotas from the new `stg_fact_sales_quota` feed against won opportunities closed in
  the period; count quotas when the quota type names logos or deals).
- `fact_headcount_monthly` (opening and closing headcount, starters, leavers, attrition and tenure by department).
- `fact_revenue_retention_monthly` (MRR roll-forward with gross and net revenue retention).
- `fact_customer_lifecycle_monthly` (new, retained, reactivated and churned customers from orders).
- `fact_customer_acquisition_monthly` (blended CAC: all marketing spend over customers whose first order fell in the
  month, with first-order and 90-day revenue).
- `fact_experiment_result` (conversion, uplift against control and a two-proportion z-test, from the new experiment
  feeds `stg_dim_experiment` and `stg_fact_experiment_assignment`; no correction for repeated looks).

Measures that are a ratio over one fact are semantic metrics, not tables: NPS on `fact_customer_feedback`, first-contact
resolution, reopen, escalation and CSAT on `fact_support_ticket`, on-time-in-full on `fact_shipment`. The
`reporting/` layer keeps its 133 reports; none were added for these.

## Sector-neutral core

The models started from a restaurant group's scripts. These additions let the same models serve a retailer, a
manufacturer, a services firm or a SaaS business without changing the reports:

- **Client codes become standard values.** Reports, derived facts and semantic models compare columns to fixed values
  (`'Actual'`, `'Receipt'`, `'POS'`, `'Asset'`, `'active'`). `seeds/reference/standard_code.csv` lists those values
  by code set; `seeds/reference/code_map.csv` maps each client's own codes to them (SAP movement type `101` to
  `Receipt`, scenario `ACT` to `Actual`). A model names the columns to map with `codes=[(column, code set)]`; 25
  models do. Matching ignores case and outer spaces, and an unmapped value passes through unchanged. The test
  `code_map_is_valid` fails when a code maps twice or to a value not in the standard list. These seeds load on every
  run, so run `dbt seed` (or `dbt build`) before `dbt run`.
- **Rules read codes and data, not names.** MRR movements read the billing event through the
  `subscription_event_type` code set (Started, Changed, Cancelled, Reactivated; Stripe and Chargebee events are
  mapped as examples), and a sales quota counts won deals when it is sent with `quota_count` and no `quota_amount`,
  where both used to depend on words in the event or quota name.
- **One order fact for every channel.** Till, web, app, marketplace and phone orders all load `stg_fact_order` and
  build `fact_order`, told apart by `order_channel` (mapped to POS, Online and any others the client uses).
  `fact_online_order` and its feed are gone; their fulfilment, cancellation, campaign and web-visit columns are on
  the order feed. The e-commerce report reads Online lines, the store report POS lines, and the product, marketing
  and fulfilment reports every channel. Revenue now sums line totals, where two reports summed the order total on
  every line of the order. Order lines link to `dim_currency`, `dim_legal_entity`, `dim_campaign` and the
  fulfilling site, so sales can be converted and split by company like the ledger.
- **Neutral product and site columns.** Products carry a three-level category hierarchy, brand, item type (Stock,
  Non-stock or Service, mapped), unit of measure and standard cost. Sites carry a capacity and its unit (seats, beds,
  pallets, square metres) and the operating legal entity, which `dim_location` links to. The site's cost centre is a
  plain column: `dim_cost_center` already links to the site, so a link back would be a cycle.
- **Work management domain**, for the tasks and projects any department tracks in a tool such as Asana, Monday,
  Jira, ClickUp or a professional services platform. `dim_project` (client, manager, billing type, budget) moved here
  from professional services, beside `dim_work_item` (task, subtask, epic, story or bug, with status, priority,
  assignee, sprint, estimate against hours logged, and open, complete and late flags), `dim_sprint` (points committed
  and completed), `fact_work_item_status_change` (each move between statuses, for cycle time and where work
  sticks) and `fact_work_item_monthly` (opened, completed, backlog, late, points, cycle time by project). Each
  tool's statuses, priorities and types map through the `work_item_status`, `work_priority`, `work_item_type` and
  `sprint_status` code sets, and its own IDs go in `dim_source_id`. Timesheets can link to a task with `work_item_id`.
- **Sector extensions**, switched on like domains with `sectors: [food_service, manufacturing, professional_services, contracts]`
  (unset builds every sector, `[]` none). **Food service**: `dim_product_food` (menu, nutrition, allergens), `dim_location_restaurant` (service style, seats,
  drive-through, delivery) and `fact_order_table_service` (server, table, covers, kitchen and wait times) read their
  own feeds. The dimensions' keys equal the core dimension's durable key, so they join to every version; the order
  detail joins on `order_id`. The core product, site and order feeds no longer carry these columns: reports group
  products by `category_level_1` and `category_level_2` (a restaurant sends its menu sections there), sites have a
  `location_tier` and a `site_manager`, and the capacity report divides orders by `capacity` in its `capacity_unit`.
  Seasonality and opening hours stay on the core feeds, because any sector has them.
- **`attributes`**, a VARIANT column on the customer, product, location, vendor, employee and general ledger account
  feeds, holds fields with no standard column. Read one with `attributes:field_name` and promote it to a column once
  reports use it.
- **One table for other systems' IDs.** `dim_source_id` maps (entity, source system, ID type, ID) to the standard
  record; join `entity_durable_key` to the dimension's durable key. The feeds no longer carry a column per vendor
  (`shopify_*`, `zendesk_*`, `stripe_*`, `quickbooks_*` and so on); load those IDs here instead. Ledger lines,
  invoices and bills carry one `source_record_id` for tracing a row back to its system. The Google Analytics models
  are now web analytics models (`dim_web_event`, `dim_web_page`, `fact_web_event`, `fact_web_session`, with
  `web_property_id`), and payment transactions carry `amount_reporting_currency` where they had `amount_usd`.
- **Manufacturing**: `dim_bill_of_material` (components, quantity per unit, scrap allowance, sourcing),
  `fact_work_order` (planned and made quantity, scrap, hours, downtime, cost against standard, yield and schedule
  variance) and `fact_quality_inspection` (sample, defects, result, disposition; links to the work order, product,
  vendor and site).
- **Professional services**: `fact_timesheet_entry` (hours, billable hours, rates, approval; optionally per task), `fact_project_milestone` (due, completed, days late, billing amount) and
  `fact_utilization_monthly` (billable over logged hours, by month and employee, from approved and invoiced time).
- **Contracts**: `dim_contract` (parties, owner, term, renewal rules, notice, value), `fact_contract_obligation`
  (deliverables, payments and key dates with days late and penalties) and `fact_contract_event` (signature,
  amendment, renewal, termination, expiry). A contract's parties link to customers, vendors and legal entities.
  The extension feeds sit under the domain feeds they relate to (products, supply chain, workforce, finance), so
  a sector model builds only when its sector and that domain are both on. Statuses and types go through code sets
  (`work_order_status`, `inspection_result`, `project_status`, `project_billing_type`, `timesheet_status`,
  `milestone_status`, `contract_status`, `obligation_status`, `contract_event_type`), so each client's own codes
  map to one standard list.
- **Retail calendar.** Set `retail_calendar` (pattern such as 4-4-5, the month the year ends, the week's last day,
  and whether the year ends on that day nearest or last before the month end) and `dim_date` fills `retail_year`,
  `retail_quarter`, `retail_period`, `retail_week` and `retail_year_start_date`. A 53rd week joins period 12, and a
  year is named after the calendar year holding most of its days. Unset, the columns are empty.

These change the feeds, so the models no longer match the original SQL scripts column for column.

## Change a model

Each model is a short call to `type1_dimension`, `history_dimension` or `fact_model` in `macros/composite.sql`, stating
its business key, links, event time and calculated columns. They were generated once from the SQL scripts' load
procedures and column comments, and are now edited by hand. Add or change the matching entry in `../composite_projects/feeds/models/sources.yml`.

## Run the checks

All the hand-worked `run_*check.py` scripts below run together, several at a time, with
`python tools/run_figure_checks.py` from the codebase folder (`-j 2` for two at once, or words from a script's name to
pick some). It takes about an hour, so the Gitea workflow `figure-checks.yml` runs it once a day (midday) and on request rather
than on every push; a script added here is found by its name.
`run_trial_check.py` reads the models built on the trial account, so the workflow leaves it out; add `--trial` to run
it from a machine that has the `trial` connection.

```bash
pip install dbt-core dbt-duckdb
dbt deps                    # installs dbt_utils (the check scripts do this if it is missing)
python run_scenarios.py     # customer service: changes, late arrivals, reruns, switched-off domain
python run_all_domains.py   # every domain: builds, tests, every link resolves, rerun changes nothing
pip install sqlglot
python run_reporting_check.py   # all 176 reports, translated to DuckDB; each must return rows
python run_semantic_check.py    # the semantic models' columns and metrics against the built tables
python run_quality_check.py     # data quality: clean data scores clean, injected faults are caught
python run_accounting_check.py  # hand-worked books for two entities in two currencies; every figure must match
python run_operations_check.py  # purchasing, selling, stock, quotas, people, NPS, MRR, CAC, A/B test, code map, retail calendar
python generate_docs.py         # rewrite docs/models and docs/reports.md from the code
python generate_mappings.py     # rewrite docs/mapping, docs/dictionary and the business glossary
python generate_tests.py        # add dbt's standard tests from meta.dq and the columns
python generate_comments.py     # fill missing yml descriptions (they become Snowflake table and column comments)
python generate_report_docs.py  # report descriptions and columns in the yml, and docs/reports/, from the SQL and docs/report_notes.yml
python generate_project_docs.py # a README.md in each dbt project, from docs/projects.yml and the models
python generate_semantic_views.py # Snowflake semantic views (semantic_views/*.sql), created by the deployment
```

`tests/test_generated_docs_are_current.py` and `tests/test_semantic_views.py` fail when the report pages, report descriptions,
project READMEs or semantic view SQL are not what these generators write now, so a change to a model or a note cannot leave
them behind. Run the generator the message names and commit the result.

On Snowflake (not yet run), use `--target snowflake --vars '{demo_feeds: false}'` after changing the staging tables to
match `sources.yml`. The default target schema is a development one, because `MODELS_DB` already holds native tables
with the same names.

The history logic is shared with `../dbt_scd2` and the macros with `../composite_core` through `macro-paths`. The
figure checks run on the one-project copy; the sample check, the scenarios, the chain check and the CI rehearsal run
the projects as they are. The whole set takes about two hours.

## Convention checks and diagrams

Two developer tools read the dbt manifest, so they need no warehouse:

```bash
pip install dbt-bouncer dbterd
dbt parse
dbt-bouncer run                                        # conventions (dbt-bouncer.yml)
python generate_erd.py                                 # one diagram per domain in docs/erd/
```

`dbt-bouncer.yml` checks that models are documented and tested, carry their `meta.dq` rules and name no vendor in
their code. `generate_erd.py` draws every link that has a `relationships` test.

## Data quality

Every dimension and fact declares its rules in `meta.dq` in its folder's yml (generated from the column names, so they are
proposals to review): required columns, counts that cannot be negative, timestamps that cannot be in the future, pairs
that must be in order (created before merged; sends, deliveries and opens in order), accepted values and how old the
newest load may be.

- **Errors**: every feed's key columns must be filled (`dq_completeness`), keys unique, links must resolve.
- **Warnings**: the business rules (`dq_rules`), source freshness (48 hours warn, 7 days error), a table losing over half
  its rows (`dq_no_volume_drop`) and any table scoring FAIL (`dq_no_failing_tables`).
- **Scores**: `dbt run-operation record_dq_metrics` after a build writes one row per model and per column to `dq_metrics`
  (the shape of the old DATA_QUALITY_METRICS table; today's rows are replaced, the history is kept, a full refresh does not
  empty it). The `dq_scores` view gives each table's latest score and status. The unknown member `-1` is left out of every
  measure.
- **Placeholders**: thresholds in `dbt_project.yml` (`dq_pass_pct` 99, `dq_warn_pct` 95, `dq_min_key_completeness` 99,
  `dq_max_age_hours` 48, `dq_max_drop_pct` 50) and the generated rules need your decision. Not wired to the ADMIN_DB
  framework, and no packages or Snowflake data metric functions yet.
- `python run_quality_check.py` builds clean feeds (all PASS), damages seven feeds one fault each and checks each fault is
  caught.

## Metadata facts

`../composite_projects/metadata/models/` builds the tables behind the five operations reports, from things dbt and Snowflake already know:

- `dbt_run_log`: every model, seed and test result of every invocation, appended by the `on-run-end` hook
  `log_run_results`. Build it once (`dbt run --select dbt_run_log`); until then the hook does nothing. Label runs with
  `--vars '{trigger_type: scheduled}'`. A full refresh never empties it.
- `fact_pipeline_run`: one row per model, seed or snapshot run. dbt gives one row count per statement, so inserted,
  updated and deleted are not split out. Reads the log as it stood before this run, so it lags one invocation.
- `fact_alert`: failed models, failing and warning tests, and tables the data quality scores put at WARN or FAIL. A
  run alert is Resolved once the node passes on a later run. Severities and the owner team (`alert_owner_team`) are
  placeholders.
- `fact_report_usage`: reads `SNOWFLAKE.ACCOUNT_USAGE.ACCESS_HISTORY` and `QUERY_HISTORY` for the reporting objects.
  Needs an Enterprise account, `IMPORTED PRIVILEGES` on the SNOWFLAKE database for the role that runs dbt (not granted
  anywhere yet) and allows for a lag of up to three hours. Empty on DuckDB, so `vw_reporting_health` is the one report
  the local check lets be empty. It returned rows on the trial account.
- `normalization_model` and `normalization_model_column`: each dimension and fact that reads a feed, with the feed's
  columns, types, business keys and required columns, generated from the dbt graph. `vw_normalization_view_sql` turns
  them into view text. Unfinished types in `sources.yml` (`number(5,`) are closed with `, 0)`.

## Not covered

- **Reports are checked on made-up data.** All 133 return rows, but only because the data carries the values they
  filter on (`'Monthly'`, `'POS'`, `'Churn'`, `'Asset'`, `'active'`, `'Actual'`, recent dates). Real data needs the same values, or a
  report will be empty: map the client's codes in `seeds/reference/code_map.csv`.
- **Parent, manager and master links** (`PARENT_PRODUCT_KEY`, `MANAGER_EMPLOYEE_KEY`, `PARENT_ACCOUNT_KEY`,
  `REPORTS_TO_CONTACT_KEY`, `MASTER_CUSTOMER_KEY`, `SOURCE_AUDIENCE_KEY`) hold the parent's durable key
  (`<entity>_durable_key`), not a version key, so they do not change when the parent is edited. Join them to that
  column.
- **`DIM_ACCOUNT_TYPE1_LOG`** has no feed or load and is not built.
- **Columns no feed supplies**: much of the existing `DIM_CUSTOMER` (identity matching, consent, sync dates), and
  `CREATED_BY` / `UPDATED_BY` on some dimensions.
- A fact is **not** repointed if an older dimension version arrives after it already matched one.
- A link from one dimension to a history dimension holds the current version.
- Feeds with no original table (the accounting feeds) carry column descriptions in `sources.yml`; the dictionary
  shows them as *feed*.
- `fact_application` and `fact_interview` have no event time, so they use the current version.
- Where two schemas have a table of the same name, the model is `name__schema`.
- Every run reads each feed in full. Large facts need a load-time filter and clustering.
- Keys are text hashes, where the existing tables use numbers.

## Clustering

No model sets a clustering key. Once tables hold real data, `dbt run-operation auto_cluster_review` reports which are
worth handing to Snowflake's automatic clustering; add `--args '{apply: true}'` to apply it to the candidates. See
[macros/auto_clustering.sql](macros/auto_clustering.sql) for the tests, the limits and the grant it needs.
