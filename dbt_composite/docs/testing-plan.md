# Testing plan

**For review.** Written 12 December 2026. It covers the dbt models in `dbt_composite`, not the older
`sql_scripts` layer or the apps.

## How to use it

- Start with [the decisions](#decisions-for-you): some tests wait on them.
- Work down the tests in order. Tick `[x]` when the "pass" condition is met and add the date and result to the line.
- A test that fails stays unticked, with `FAIL:` and the fault written under it.
- Model by model progress is in [testing-coverage.md](testing-coverage.md). Its boxes tick themselves when a check
  script compares a model with expected values, so do not tick those by hand.

## Where things stand

The models are shown to build. Far fewer are shown to give correct figures, and none has had real data.

| Element | Figures compared | Not compared |
| --- | --- | --- |
| Reports (133) | 11 | 122 |
| Facts and bridge (83) | 31 | 52 |
| Dimensions (66) | 10 | 56 |
| Metadata and quality (8) | 7 | 1 |
| Semantic models (19) | 0 | 19 |

The 70 staging views and history tables have no line of their own: they are tested with the dimension they feed.

## Decisions for you

- [x] **D1** A row is deleted at source. Answer, 13 December: never remove it, flag it `is_deleted`. A record with
  history gets a new current version; a record without history keeps its row; a transaction stays for audit and is left
  out of totals, past periods included. A legal erasure request is a separate, deliberate process
- [x] **D7** Customer matching across systems. Answered 13 December: build it, matching automatically, and test it with
  records whose right answer is known. Systems not yet known, so the rules take any source. Work item T11.
- [x] **D8** Attributing sales to paid campaigns and web traffic. Answered 13 December: add it. Defaults: a 7-day window,
  credit to the last campaign click, the first also recorded. Work item T12, after T11.
- [x] **D9** Splitting the domains into separate projects. Answered 13 December: no. One project, run as chained jobs
  (core, then domains, then reports); split only if teams or customers need it. Work item T13, after T12 and T4.2.
- [x] **D10** Forecasting windows and finance forecasting (raised 13 December). Answered: needed. Work item T14.
  Proposed default: a forecast loaded from a source wins; otherwise actuals to date plus what is already committed
  plus a run rate. No statistical model in the first version
- [x] **D2** Is the order of report domains in T4 the order you use them? Decided 20 December (left to judgement): the
  order stands. It went money first (orders, payments, paid media), then customers and marketing, then operations,
  because a wrong money figure does the most harm. It no longer matters: every report has a hand-worked figure, 144 of
  144 in [testing-coverage.md](testing-coverage.md)
- [x] **D3** Are real feeds part of this plan? Answered 17 December (Elliott: go with the recommendation, keep it logical and
  documented): no. This plan proves the models against a written feed contract; wiring real source systems is a separate
  piece of work that starts when a source system is named, because the integration tables and merge procedures differ
  per source. What the plan does deliver is the contract itself, [feed-contract.md](feed-contract.md), which says what
  any feed must supply and which test shows each breach. T5.1 is done on that basis; T3.4, T5.2 and T5.3 are deferred
  to the first real source (see the lines below)
- [x] **D6** Remove the retired objects from the trial? Answered 17 December: yes, confirmed by Elliott. Drop every
  `*_RETIRED_20261212` history table in `DBT_COMPOSITE` and the whole `DBT_COMPOSITE_CHECK` schema (scratch copies from
  12 December check runs). Nothing in the project or the check scripts refers to them and everything has been rebuilt
  since. Done with `scratch/dbt_composite_trial_checks/retire_trial_objects.py`, which writes the names and row counts
  to `retired_objects.txt` first. Run by Elliott on 17 December: 35 retired history tables and the 52 objects in
  `DBT_COMPOSITE_CHECK` dropped; the schema is gone. One table of the same kind is left, `ODS_OPPORTUNITY_RETIRED_20261212B`
  (400 rows, made later on 12 December with a `B` suffix), because it falls outside the confirmed name pattern
- [x] **D12** Should cancelled orders count as sales? Answer (14 December): no. An order with status `Cancelled` or
  `is_cancelled` is left out of sales reports (`not_cancelled` in `macros/composite.sql`), as attribution already did.
  `dt_fulfillment_performance` still counts them, since it reports cancellations. Returns are unchanged
- [x] **D13** How should order money in several currencies be totalled? Answer (14 December): converted to the
  reporting currency (USD) at the Average rate of the order's day (`sales_lines` in `macros/currency.sql`)
- [x] **D14** Should sales be before tax? Answer (14 December): yes, for sales and profit. What a customer or member
  paid still includes tax

## Already tested

- [x] All 360 models build with no test errors, on DuckDB and on the trial (14 warnings there, see T16)
- [x] The 108 report dynamic tables refresh on the trial
- [x] 59 models compared with figures worked out by hand, on DuckDB
- [x] 20 models reconciled by query on the trial (first recorded as 21: one query named a model that does not exist)
- [x] Changes, late records and reruns in customer service, on DuckDB
- [x] An order whose customer arrives later links to it, on the trial
- [x] A full refresh of a history table is refused, on the trial
- [x] Nine faults put into the feeds are caught, and ten kinds of damage make the standard tests fire
  ([data-quality.md](data-quality.md))

The trial results above came before the changes to headcount, order totals and history.

## Start and end of a session

From the root of the repository, with the Python of `snowflake-codebase/.venv`:

```bash
python scratch/dbt_composite_trial_checks/report_tables.py resume    # start: those suspended last time
python scratch/dbt_composite_trial_checks/report_tables.py suspend   # end: all that are active
python scratch/dbt_composite_trial_checks/report_tables.py status    # read only
```

Resume only when a test reads the reports: T1 and T2 can run with them suspended until the figures are checked.

**Next, in order:** see Restart here.

## Restart here (stopped 13 December 2026)

Work from WSL (`~/projects/knowledge-base`; the environment is `projects/private/snowflake-codebase/.venv`, the
Snowflake connection is `trial`). All 42 trial checks passed there on 13 December.

1. Fetch and pull. Work up to 13 December is pushed (D5).
2. T4, report domains still without figures: the coverage list names them. T4.6 is in three of them.
3. Remaining testing: report domains with no hand-written figures (T4), T5, T11.5, T6 to T8, data quality and
   operations tests.
4. Then T13, the split into chained domain jobs.


## How to run

From `projects/private/snowflake-codebase`, with `.venv` active:

```bash
python tools/dbt_pipeline.py check --full      # everything on DuckDB
python tools/trial.py data build               # sample data
python tools/trial.py data load -c trial       # into DBT_FEEDS_DB
python tools/trial.py data load -c trial --missing   # only the feed tables that hold no rows
python tools/dbt_snowflake.py composite -c trial
```

After loading data, resume the reports and refresh them before checking: resuming only restarts the schedule.
Use `--missing` after adding models: it fills the feeds of the new models and leaves the tables that already hold
rows alone, so the history built from them is not restamped. The dev environment has no schedule and its dynamic tables
stay suspended, so refresh the reports by hand after a build (`ALTER DYNAMIC TABLE <database>.<schema>.<report>
REFRESH`); until then a report reads as empty and its `has_rows` test warns. `vw_forecast_snapshot_accuracy` is empty
until the first month with a saved forecast has ended, which is expected and not a fault.
The `dbt_scd2` history on the trial is at landing batch 3, so build it with
`ARGS = 'build --vars "{batch: 3}"'`; a plain build stops at the history guard.

Then, in Snowflake:

```sql
EXECUTE DBT PROJECT DBT_COMPOSITE_DB.DBT_COMPOSITE.COMPOSITE ARGS = 'build';
```

After changing the sample data or adding a report, `python run_sample_check.py` fails if any report is empty,
loses figures when records change, or splits a record. `python run_reports_check.py` checks the dated reports,
and `python run_attribution_check.py` the attribution rules.

Each check script also runs on its own, for example `python run_operations_check.py` in `solutions/dbt_composite`.

## Priority 1: can stop a run or give a wrong figure

### B1. Baseline after the history change

History tables now add a version when a record changes (`history_mode: latest`). Before this, a second run over
overwritten feeds stopped with an error in the history tables.

- [x] **B1** The full check run passes with the change: `python tools/dbt_pipeline.py check --full`, then the unit
  tests. 13 December: rehearsal exit 0, 128 unit tests passed, 1 skipped

### T9. Make the trial checks repeatable

Run `python run_trial_check.py` in `solutions/dbt_composite` after a build. It only reads, and a check that finds
no rows to examine fails.

- [x] **T9.1** Put them in a script in this project, each with its expected result. Pass: one command repeats them.
  13 December: 22 checks over 20 models, all pass

### T1. History across runs, on the trial

- [x] **T1.1** Publish and build over the existing history tables. Pass: no error and no full refresh. 13 December:
  no errors, 14 warnings
- [x] **T1.2** Build again with the feeds untouched. Pass: no new rows in any `ods_*` table. 13 December: none in 35
- [x] **T1.3** Re-stamp `record_updated_timestamp` on a whole feed, as a merge does. Pass: no new versions.
  13 December: 120 employees and 800 customers, none
- [x] **T1.4** Move one employee to another department. Pass: one new version, one transfer out and one in on
  `fact_headcount_monthly`, and every row still adds up. 13 December: passed
- [x] **T1.5** Change a customer's city, then add an order. Pass: old orders show the old city, the new one the new.
  13 December: passed

### T2. Corrections, on the trial

- [x] **T2.1** Change the quantity and totals of one order line. Pass: same row count, new values, no order warning.
  13 December: 4,001 rows before and after, new values, no warning
- [x] **T2.2** Make one line total wrong. Pass: `order_line_totals_add_up` warns, and stops once put right.
  13 December: warned on one line, passed after the correction
- [x] **T2.3** Change one ticket's status. Pass: still one row, with the new status. 13 December: 3,000 rows before and
  after, `Closed` to `Resolved`
- [x] **T2.4** Correct a row and leave its old load time. Expected: the fact does not pick it up. Pass: confirmed and
  written in [operations.md](operations.md). The current merge procedures all re-stamp the column the facts read.
  13 December: the feed had quantity 3 and the fact kept 2

### T3. Rows deleted at source

The feed sends `is_deleted` as `TRUE` for a deleted row and nothing otherwise: `FALSE` would give every record with
history one new version.

- [x] **T3.1** Record what happens today when an order line is removed from its feed. 13 December: the row stayed in the fact and in every total
- [x] **T3.2** Carry `is_deleted` into every dimension, fact and bridge; a change to it is a new history version. 13 December: done; 24 deleted customers keep their earlier versions on the trial
- [x] **T3.3** Leave deleted rows out of totals and current lists, with checks. Pass: DuckDB and the trial agree with D1. 13 December: 65 operations checks on DuckDB and 26 trial checks pass
- [x] **T3.4** Merge procedures pass the deletion into the feed and move the load time. Today they drop it. Decided 17
  December (D3): this is integration-layer work for the first real source, not this plan. The requirement is written
  down in [feed-contract.md](feed-contract.md) (send `is_deleted` as `TRUE` and nothing otherwise; move `load_timestamp`
  when a record changes), and the models already honour it (T3.1 to T3.3, T7, T8). Open until a real source exists:
  checking its merge procedure against that contract

### T4. Figures for the 122 reports

For each report: work out at least one figure by hand and add it to a check script. Then run
`python generate_test_coverage.py`. Pass: every report in the domain is ticked in
[testing-coverage.md](testing-coverage.md).

- [x] **T4.1** Orders (4). 13 December: passed after one fix
- [x] **T4.2** Payments (4). 13 December: passed after three fixes. `run_payments_check.py` 6/6; trial checks 35/35,
  with revenue and every dispute reconciled
- [x] **T4.3** Reports that read dates or versions. 13 December: subscription figures come from the event log, days in a
  status count from the last change of status, headcount from hire and leaving dates, 7-day windows count days, and a
  record's rows total as one record whichever version they are filed under. Cost, capacity and budget stay those of
  the day. `run_reports_check.py` (20 cases) and `run_sample_check.py` hold these

- [x] **T4.4** Paid media money is never added across currencies, in the six reports that total spend. 14 December,
  DuckDB: `run_reports_check.py` 27/27 with a GBP and a USD account. Trial: 44/44 with EUR, GBP and USD accounts.
  Reports use the account's currency today, not that of the version of the day: Google Ads does not allow it to
  change, and Meta opens a new account to change it (third-party sources only)

- [x] **T4.5** Customer service (4), email marketing (3), engineering (3) and locations (2). 14 December, DuckDB:
  `run_figures_check.py` 15/15 after two fixes (see Results and faults); the fixes are published and the trial
  checks pass
- [x] **T4.6** (checked 16 December: five of the seven now filter `<> '-1'`; the two feature reports join to the feature by event name, which the unknown member never matches, so their `IS NOT NULL` does work; the T4.9 scan finds no '-1' in any of them) Reports that filter `_KEY IS NOT NULL` to leave out rows with no customer or feature. Unknown is now
  `-1`, so the filter does nothing: `dt_member_engagement`, `vw_stg_customer_interactions`,
  `vw_stg_customer_orders`, `vw_stg_customer_campaigns`, `dt_customer_marketing_360`, `dt_feature_adoption`,
  `dt_feature_adoption_monthly`. Fix each with its domain's figures

- [x] **T4.7** Customers (9). 14 December, DuckDB: `run_customer_figures_check.py` 12/12 after two fixes. This also
  settles `dt_member_engagement` in T4.6
- [x] **T4.8** Marketing reports. 14 December, DuckDB: `run_marketing_figures_check.py` 14/14 after the faults under
  Results. This settles the marketing views in T4.6 and `dim_campaign__marketing` in T4.9
- [x] **T4.12** Products (5). 14 December, DuckDB: `run_product_figures_check.py` 8/8 after two fixes
- [x] **T4.11** `vw_marketing_channel_scorecard` added each day's unique customers into the week, so a customer touched
  on two days counted twice. 16 December: the weekly count is now worked out from the touchpoints, and the unknown
  customer is not counted in either report. `run_marketing_figures_check.py` 19/19 with a new Social campaign over two days
- [x] **T4.9** Other reports that read a dimension directly may list the `unknown` row, as two customer ones did.
  16 December: `run_sample_check.py` now scans every report column (join keys aside) for the unknown member's '-1' and
  finds none, 9/9. Reports that read a history dimension rely on a null column to leave the unknown member out; the
  scan would show it if one stopped doing so

- [x] **T4.10** Order money is converted and before tax. 14 and 15 December, DuckDB: `run_currency_figures_check.py` 15/15; trial 45/45 with a new check that every
  foreign-currency order has a rate

### T5. Real feeds (needs D3)

`sources.yml` differs from today's integration tables: links are sent as IDs, not keys
([project README](../README.md)). Comparing column lists, 41 of 134 feeds match, 34 have no table and 59 lack columns.

- [x] **T5.1** Agree how the integration layer supplies the IDs. 17 December: written as the feed contract,
  [feed-contract.md](feed-contract.md): IDs not keys, one ID one meaning (prefix where systems clash), the code lists,
  deletes, repeats, and the money and dates rules
- [ ] **T5.2** Change the orders tables and merge procedures. Deferred (D3) to the first real source system
- [ ] **T5.3** (deferred, D3) Load raw to integration to dbt on the trial. Pass: orders facts build with every known link found

### T11. Customer matching across systems (D7)

Every source record is kept, identified by system and ID. Records of the same person or business get one shared ID.

- [x] **T11.1** Hand-written cases: who shares an ID, who waits for review, who stays apart, manual link and split,
  one best record, and an ID that survives new records. Pass: every case as written. 13 December: passed
- [x] **T11.2** Sample customers in three systems with the right answer recorded. Pass: every pair as recorded and no two
  customers share an ID. 13 December: 128 pairs as recorded, none merged wrongly
- [x] **T11.3** In the project: tests, documentation and mappings generated, codebase check clean. 13 December: done
- [x] **T11.4** On the trial: build and score the same sample. Pass: the same results as T11.2. 13 December: the three matching checks pass on the trial
- [x] **T11.5** `dim_customer` is keyed on `customer_id` alone, so systems that reuse numbers would collide. Decided
  16 December: keep the key. Orders, payments, tickets and the rest all link to a customer by that id whichever system
  sent them, so adding the system would break those links. Where two systems reuse numbers, the feed prefixes the id
  (for example `crm:123`) before it lands. New warning `customer_id_in_one_system` shows when one id arrives from more
  than one system, and `run_all_domains.py` damages it once

### T12. Attributing sales to campaigns and web traffic (D8)

Each attributed order says how it was linked. Nothing is assigned to a customer only because they bought while a
campaign ran.

- [x] **T12.1** Signed-in sessions link to the shared customer ID. Pass: known sessions reach the right customer
- [x] **T12.2** Earlier anonymous sessions on the same browser or device join once it signs in, only with consent
- [x] **T12.3** Last campaign click within 7 days before an order takes the credit; the first is recorded. Pass: orders
  inside, outside and on the edge of the window come out as written
- [x] **T12.4** Spend and views with no person are compared with sales by period, labelled as estimates
- [x] **T12.5** Attributed plus unattributed revenue equals total revenue, on DuckDB and on the trial

13 December: `vw_session_customer`, `vw_order_attribution` and `vw_attribution_by_month`;
`run_attribution_check.py` 13/13, and trial checks 32/32 with revenue reconciled. A click is a visit that arrived from a
campaign or a click touchpoint. An ID that means different people in two systems is linked to neither. Spend comes from
the marketing ad feed, which records a currency.

### T13. Run the domains as chained jobs (D9)

One project and one codebase. Core is the reference, customer and product models the others read.

- [x] **T13.1** Remove the two-way dependencies: finance and reference data, marketing and orders, marketing and
  customer service. Pass: no domain depends on one that depends on it. 17 December: done by moving four things to where
  they belong. `dim_legal_entity` (it was read by `dim_location`) and `dim_promotion` (read by orders and customer
  service) now sit in reference data, which every domain reads; `fact_customer_touchpoint` moved from customers to
  marketing (it reads marketing's creatives and offers, and customers is read by orders, which marketing reads). The
  feeds keep their names and sources. A test counts as a read of every domain it touches, and the check finds no loop
- [x] **T13.2** Select core, each domain and the reports as separate runs. Pass: together they build every model once,
  with the same figures as one full build. 17 December: `chain.py` gives the jobs in dependency order (seeds, 24 domains,
  then the tests that look across the project) and `run_chain_check.py` 10/10: the sample built in jobs and in one build
  gives the same rows and values in every table. The reports use Snowflake functions, so they are built and checked by
  `run_reporting_check.py`, not here. Only the run's own log tables differ, by design
- [x] **T13.3** Chain them with Snowflake tasks on the trial. Pass: a failed domain holds up only what depends on it.
  17 December: `generate_tasks.py` writes `deploy/tasks.sql` (27 tasks and a finalizer, one task per job of `chain.py`).
  Clean run on the trial: every task succeeded in 9 minutes 43 seconds. Then the `locations` task was made to fail
  (`run-operation no_such_macro`): it failed with the dbt error, the 22 domains that do not read it all succeeded, the
  reports and the project-wide tests, which read it through other domains, did not run, and the finalizer logged the
  failure. The task was put back. A first run found a real fault: `DBT_ROLE` had no `IMPORTED PRIVILEGES` on `SNOWFLAKE`,
  so `fact_report_usage` failed inside a task although it passed for an administrator; granted and written in
  operations.md. A second fault: the finalizer used a task-info argument that does not exist (it failed); now
  `CURRENT_TASK_GRAPH_RUN_GROUP_ID`
- [x] **T13.4** A schedule per domain where one needs it. 17 December: no domain needs one today (every feed lands before
  the 05:00 UTC root). A domain with its own landing time would need its own graph and root; operations.md says so

### T14. Forecasting windows (D10)

Windows follow common finance practice: ISO 8601 weeks; a 13-week rolling cash forecast; rolling 12 and 18 month
forecasts; next 30, 60 and 90 days; this and next month, fiscal quarter and fiscal year
(`fiscal_year_start_month`); trailing 3 and 12 months for run rates. Actuals run to yesterday and the forecast starts
today. A year reads as actual plus forecast months (3+9).
`run_forecast_windows_check.py` checks them at month, quarter and year ends.

- [x] **T14.1** One calendar of the windows, from today. Pass: the edges are right at month, quarter and fiscal year ends.
  13 December: `vw_forecast_window` and `vw_forecast_period`; `run_forecast_windows_check.py` 13/13 (also a leap day
  and a week crossing a year), and both views read on the trial
- [x] **T14.2** Finance: actuals to date, forecast for the rest of the period and budget side by side, by account and
  cost centre. Pass: hand-written figures. 13 December: `vw_finance_forecast_period` and `vw_finance_outturn`;
  `run_finance_forecast_check.py` 4/4 and trial checks 37/37. A loaded forecast wins; otherwise a period still open
  takes the average of the last three finished periods
- [x] **T14.3** Cash: open receivables and payables by due date in each window. Pass: equals the open balances.
  13 December: `vw_cash_forecast` (overdue, 13 weeks, later); `run_cash_forecast_check.py` 5/5; trial checks 38/38
- [x] **T14.4** Revenue: recurring revenue already contracted, and sales pipeline weighted by probability.
  13 December: `vw_revenue_forecast`; `run_revenue_forecast_check.py` 4/4; trial checks 39/39. Recurring revenue
  continues until a cancellation is known; pipeline is kept in its own columns
- [x] **T14.5** Past forecasts against what happened, per window. Pass: hand-written accuracy figures. 13 December:
  `vw_finance_forecast_accuracy` (bias and weighted absolute percentage error of loaded finance forecasts);
  `run_finance_forecast_check.py` 5/5; trial checks 40/40. Run-rate and revenue forecasts are not scored: no
  snapshot of what was forecast is kept
- [x] **T14.6** Forecasts saved as they were made, then scored by months ahead. 13 December:
  `run_forecast_snapshot_check.py` 7/7; reporting 145/145, all domains 9/9, sample 8/8; trial checks 42/42

## Priority 2: rows, tests and meaning

### T6. Follow a known row through the other models

109 dimensions, facts and others have no figure of their own. For each: put a known row in the feed and assert that
its values and links arrive. Work a domain at a time down [testing-coverage.md](testing-coverage.md).

- [x] **T6.1** Every dimension, fact, bridge and metadata model there is ticked. 16 December: 305 of 305 on the coverage page. 16 December, first part: `run_all_domains.py` now
  compares every column a feed shares with its model (2984 columns across every model that reads one feed); the only
  differences are time keys (worked out from the timestamp) and the subscription event type (mapped to a code), both
  by design. 10/10. The 18 models that read other models or no feed are checked by their own scripts (operations, identity) or
  by hand-worked cases added today (`dim_ad_platform`, `dim_time`, `fact_report_usage`)

### T7. Make each of these data tests fail once

Damage the data so that it should. Pass: the test fails or warns.

- [x] `scd2_one_current_row`
- [x] `scd2_valid_range`
- [x] `scd2_contiguous_history`
- [x] `calendar_has_no_gaps`
- [x] `time_has_every_second`
- [x] `code_map_is_valid`
- [x] `journal_entries_balance`
- [x] `stock_movement_sign_matches_type`
- [x] `metadata_keys_are_unique`
- [x] `unique_feature_event_name`
- [x] `warn_unresolved_links`
- [x] `dq_no_failing_tables`
- [x] `dq_no_volume_drop`

16 December: all 13 are damaged once each in `run_all_domains.py` and each test fails or warns as its severity says (10/10 checks).

### T8. Awkward feed rows

- [x] **T8.1** Two rows for one key in a dimension feed. Pass: the documented row is kept. `run_edge_rows_check.py`: the later load wins in either arrival order, and the later update wins on the same load
- [x] **T8.2** Two rows with the same key and time. Pass: the same row is kept on every run, or the run warns. Fixed: `latest_rows` ended on a tie with no rule, so either row could win; it now ends on a hash of the whole row, so the same row wins in any arrival order

### T10. Semantic models on Snowflake

For each: a question with an answer worked out by hand returns that answer.

16 December: Cortex Analyst and agents are not available on trial accounts (confirmed by Elliott), so the plain-words
question cannot be asked here. What a trial can prove is done: every one of the 107 metrics in the 19 semantic models
runs in Snowflake itself, over the logical columns as Cortex Analyst would see them, with no errors and none empty
(`scratch/dbt_composite_trial_checks/semantic_trial.py`, read-only), and `run_semantic_check.py` finds no column or
type mismatch on DuckDB. The question-and-answer test waits for a paid account; until then the boxes below stay open.

- [ ] Accounting
- [ ] Customer service
- [ ] Customers
- [ ] Email marketing
- [ ] Engineering
- [ ] Finance
- [ ] Locations
- [ ] Marketing
- [ ] Operations
- [ ] Orders
- [ ] Paid media
- [ ] Payments
- [ ] Product analytics
- [ ] Products
- [ ] Recruiting
- [ ] Sales
- [ ] Subscriptions
- [ ] Supply chain
- [ ] Workforce

### T17. Faults and limits found while working the reports

Fixed on 16 December, each with a hand-worked case:

- [x] **T17.1** Refunds in `dt_product_performance_daily` included tax while sales did not, so the return rate by value
  was overstated. A refund is now the line's refund less its share of tax (a $12 line with $2 tax refunds $10).
  `run_currency_figures_check.py` 16/16
- [x] **T17.2** `dt_saas_metrics_daily` added every recurring payment in the 30 days, so a customer who upgraded or
  whose payment was retried counted twice. A customer's monthly amount is now their latest payment in the window.
  `run_finance_analytics_figures_check.py` 8/8
- [x] **T17.3** `dt_hiring_funnel_daily` dropped a candidate who skipped a stage (screen straight to onsite): that stage
  showed fewer people than the one after it, and its rate came out 0%. A stage is now reached if it or any later stage
  was; a stage nobody reached leaves the next rate empty, not 0%. `run_hiring_support_figures_check.py` 12/12

Known limits, decided to leave and say so (none is a wrong figure):

- The profit and loss reads the ledger's base-currency amounts as they come. The feed converts each line at posting;
  the report assumes the base currency is the group's reporting currency, and the feed has no column to check it
- Receivables and payables aging are as at today. They keep no history, so last month's aging cannot be reproduced
- `dt_budget_vs_actual` holds the targets only until actuals are matched to the same grain
- `vw_recruiter_scorecard` is a snapshot of the open pipeline; it is not kept by day
- `view_supply_chain_risk` names the vendor of the product's last order that was not cancelled

## Priority 3: running it for real

- [x] **T11** A task runs the project. Pass: seen to run, and a forced failure is noticed. 17 December: see T13.3. The
  graph ran as tasks (`EXECUTE TASK` on the root; the 05:00 UTC schedule is set and left suspended on the trial). A forced
  failure in the `locations` task was noticed in two places: the task's own history (FAILED, with the error) and
  `COMPOSITE_TASK_LOG`, written by the finalizer. A task held up by a failure leaves no history row; the log names the
  failed domain and everything that reads it waited
- [x] **T12** The Gitea pipeline publishes and runs the project (needs D5). Pass: a green run that changed the trial.
  17 December, passed on a run started by an ordinary push (run 620, commit `a60e612`), with nothing started by hand:
  `checks` green in 1 minute, `deploy` green in 1 minute, `dbt` green in 12 minutes (`PASS=2608 WARN=12 ERROR=0
  TOTAL=2620`), and the trial changed (the project was built as `DBT_ROLE` and the deployment recorded). Found on the way,
  both fixed: (1) the repository secrets still described a previous trial, so `TRIAL_EXPIRY_DATE` was in the past and
  `deploy` and `dbt` skipped in two seconds and still showed green, which is a green run that changed nothing (updated by
  Elliott: account `SRDTVAW-SO31337` and the date); (2) the first real deploy to this account was red because the changed
  email send pipe was blocked as data-replacing; the pipe's staging table is merged by key, so it is now marked
  `-- deploy: rebuildable` (in `generators/pipes.toml`, with the reason) and a normal push deploys it. Still red and not
  part of this item: `secret-scan` (since 13 December: one `generic-api-key` match in `data_dictionary.csv`, two
  history-only matches in `V00090__GIT_SECRET.sql`)
- [x] **T13** Realistic volume. Pass: run time and credits measured and accepted. 17 December, on the trial: the sample
  can now be made longer (`SAMPLE_SCALE=10` makes every fact table ten times as long; the dimensions stay as they are).
  At ten times, 1.1 million feed rows (40,000 order lines), the whole task graph ran in 8 minutes 46 seconds, against 9
  minutes 43 seconds at normal size, so at this size the time is the fixed cost of 27 jobs starting, not the data. The
  warehouse ran 9,072 queries in that half hour (about 44 minutes of query time, spread over parallel jobs on one
  X-Small warehouse; the longest took 102 seconds) and read 2.3 GB. `COMPUTE_WH` used 0.1 to 0.2 credits in an idle hour
  and 1.1 to 1.35 in an hour that held one or two full graph runs, plus about 0.55 in cloud services. Accepted as the
  figure for a daily run at this size: about one credit per run, so about 30 credits a month at 05:00 daily. Not
  accepted for a bigger customer: ten times is a small client's volume and the generator is too slow to make a hundred
  times (ten times took 6.5 minutes of Python), so a real client's volume has to be measured on that client's data
  before a warehouse size is chosen. The trial was put back on the normal sample afterwards
- [x] **T14** A reader role. Pass: it can read the reports and cannot read the feeds. 17 December: `DBT_COMPOSITE_READER`
  (`deploy/reader_role.sql`); every report's post-hook `grant_reader` gives it SELECT, so all 145 reports have the grant
  again after each build. As that role, with secondary roles off, `DT_CASH_FLOW_MONTHLY` returned 1019 rows and the
  feed `STG_FACT_ORDER`, the fact `FACT_ORDER` and the dimension `DIM_CUSTOMER` were refused. A first attempt showed
  everything readable: the user's other roles were active as secondary roles, so the test now switches them off.
  A `+grants` setting in `dbt_project.yml` gave no grants (a template there gives text, not a list), hence the post-hook.
  Re-run with `scratch/dbt_composite_trial_checks/reader_check.py`
- [x] **T15** dbt v2 on Snowflake. Pass: T1 passes on v2. 17 December, passed: dbt-oss 2.0.15 builds the whole project
  on the trial as `DBT_ROLE` against the real feeds (`--vars '{demo_feeds: false}'`, as the project object runs it):
  2,500 models and tests succeeded, 0 errors, and the warnings are the ones in T16 (the same recency pairs, the
  forecast-accuracy `has_rows`, and the new billable-hours test, which warns only because the trial feed still holds the
  old sample). **An earlier run said the opposite and was wrong:** it ran with the demo seed feeds on (the default when
  `--vars` is left out), whose columns are all text, so the type-drift guard of the `dbt_scd2` materialisation rightly
  refused `ods_agent` (`variant` against `varchar`) and `ods_customer` (`number(10,0)` against `number(38,6)`), and 982
  dependents were skipped. The guard was right and v2 reads the types fine; nothing in the shared macros needed
  changing, and none was. `scratch/dbt_composite_trial_checks/v2_trial.py` must be given `--vars '{demo_feeds: false}'`
- [x] **T16** List the warnings of a full trial build. Pass: each is marked expected or raised as a fault. 16 December,
  the trial build gave 17 warnings:
  - 8 `dbt_utils_recency_*` on `dim_ad__marketing`, `dim_ad__paid_media`, `dim_ad_account__marketing`,
    `dim_ad_account__paid_media`, `dim_course`, `dim_engineer`, `dim_gl_account`, `dim_vendor`, and 8 matching
    `dq_rules_*` ('stale:load_timestamp'): **expected**. These are history dimensions; they only add a version when a
    batch lands, and the trial history is held at landing batch 3 (12 to 13 December). They clear when batch 4 lands.
  - `warn_unresolved_links`, 1778 rows in `fact_ad_performance_daily__paid_media`: **fault, fixed**. The sample data said
    platform `meta` where `dim_ad_platform` lists `facebook`. The sample now says `facebook`, and the warning did its job.
  17 December, after the domain moves and the task graph, the build gave 11 warnings: the same 8 `dbt_utils_recency` and
  `dq_rules` pairs on `dim_engineer`, `dim_course`, `dim_gl_account` and `dim_vendor` (expected, as above), and three new
  ones. **Fault, fixed:** `fact_utilization_monthly.non_billable_hours` was negative for 251 of 518 rows (and its
  `dq_rules`): the sample timesheet had `billable_hours` above `hours` on 724 of 1,500 entries, which no feed can
  have. The sample did not know the rule; it is now a test on `fact_timesheet_entry` (`billable_hours <= hours`, a
  warning), the sample generator follows it, and the feed contract says so. **Expected:** `has_rows` on
  `vw_forecast_snapshot_accuracy`: it scores saved forecasts for months that have finished, and the trial's first
  snapshot was on 12 December, so no month has finished since; it clears in January.
  Two more faults found on the way, both fixed: `warn_unresolved_links` watched 53 of the 70 facts that can wait for a
  record (17 were never listed, so their waiting rows were never reported; `run_all_domains.py` now fails if a fact is
  left off the list), and the sample skipped the sector models, so their links (an approver, a server) pointed at
  nothing (`run_sample_check.py` now checks that every link in the sample finds its record)

## Results and faults

| Date | Test | What happened | Fixed in |
| --- | --- | --- | --- |
| 12 December 2026 | Second run, feeds overwritten | Stopped at a history table; all 35 were set up the same way | `history_mode: latest`; B1 and T1 pass |
| 13 December 2026 | Trial reconciliation | Sample ledger lines did not balance; shipments and receipts predated their order or invoice; one invoice spanned several orders | `tools/sample_stories.py` |
| 13 December 2026 | Trial reconciliation | The journal check of 12 December named a model that does not exist, so it never ran | `run_trial_check.py` |
| 13 December 2026 | T4.1 | The 24-hour fulfilment rate and cancelled count counted order lines, so the rate reached 200% | `dt_fulfillment_performance.sql`; the source script in `sql_scripts` still has it |
| 13 December 2026 | T4.1 | A normal build leaves a dynamic table's old query in place and reports success | Written in operations.md; deploy report changes with `--full-refresh` |
| 13 December 2026 | T4.1 | Every sample order is `Cancelled`, the only order status in the standard codes | `tools/sample_stories.py` |
| 13 December 2026 | T3.1 | A row removed from its feed stays in the fact and in every total; the merge procedures drop deletions | D1; `is_deleted` and `live()` |
| 13 December 2026 | T3 on the trial | `live()` used `IS NOT TRUE`, which DuckDB accepts and Snowflake does not | `macros/composite.sql` |
| 13 December 2026 | Test data | Every order `Cancelled` and fulfilled in an hour, placeholder statuses, nothing deleted, six reports empty, stock signs wrong | `tools/sample_*.py`; `run_sample_check.py` |
| 13 December 2026 | Test data | A reload was ignored by history as older than what it held | The loader stamps the load time |
| 13 December 2026 | Reports | A fact keeps the key of the version of the day, and about 30 reports matched it to the current version only: once a record changed, rows were lost or totals went to zero (22 reports lost rows) | `as_now` and `keyed_today` in `macros/composite.sql`; `run_sample_check.py` renames every record and compares figures |
| 13 December 2026 | Reports | Sales activity counted every version of an opportunity; MRR movement and paid media changed between two reads | Current version only; tie-breakers in the windows |
| 13 December 2026 | T11.4 | A subquery inside `CASE` ran on DuckDB and not on Snowflake | Joins |
| 13 December 2026 | T4.3 | Record versions start when first loaded: nothing before that counted in subscription retention, churn or daily figures, or in monthly headcount | Event log and hire dates |
| 13 December 2026 | T4.3 | 40 reports split one record's totals across its versions | `current_keys` in `macros/composite.sql` |
| 13 December 2026 | T14.1 | A normal build does not apply changed SQL to an existing dynamic table (it is skipped): the deploy needs a full refresh for changed reports | Fixed: `macros/deploy.sql` replaces a dynamic table whose query changed; seen on the trial |
| 13 December 2026 | T12 | The paid media ad feed records no currency, so its spend cannot be set beside sales in other currencies | Fixed 14 December on DuckDB: the six reports group money by the ad account's currency |
| 14 December 2026 | C4 quality check | The made-up feeds gave one accounting period an end before its start | `run_all_domains.py` |
| 14 December 2026 | CI rehearsal | The three customer matching models had no `meta.dq` or convention description, so CI failed | `models/shared/_shared.yml` |
| 14 December 2026 | Sample check | A float total of exactly x.5 rounded either way with row order, so a report seemed to change | `run_sample_check.py` sums exact decimals |
| 14 December 2026 | Trial run | A plain `dbt_scd2` build shows batch 1 only and stopped at the history guard; it had already added two closed `ods_product` versions on the demo schema | Run with `batch: 3`; the guard worked |
| 14 December 2026 | Trial run | Report tables held the previous day's data after resume, so two payment checks failed | Refresh after resume; 44/44 |
| 13 December 2026 | T4.2 | The four payments reports added currencies together | Grouped by currency (revenue also by refund) |
| 13 December 2026 | T4.2 | Chargebacks were won by win probability, took zero days to resolve, and gateway metrics dropped disputes raised on a day with no transactions | Fixed in `models/reporting/payments` |
| 13 December 2026 | T4.2 | Gateway volume and fee rate include declined attempts, and an authorisation and its capture both count. Decide what volume means | Fixed: volume is successful sales and captures, attempts are authorisations and sales, refunds apart; `run_payments_check.py` 6/6 |
| 13 December 2026 | T14.2 | A fiscal period given two end dates in a feed: the accounting calendar's wins, else the latest | Handled in the view; worth a data quality test with real feeds |
| 13 December 2026 | T14.3 | The receivables and payables aging reports counted an invoice's amount due once per line, overstating what is owed | `document_heads` in `macros/composite.sql` |
| 13 December 2026 | T14.5 | To score run-rate and revenue forecasts, each forecast has to be saved as it was made (a snapshot) | Fixed: `snap_forecast` and `vw_forecast_snapshot_accuracy` (T14.6) |
| 14 December 2026 | T4.4 on the trial | Sample `currency` columns held placeholder text, so the trial could not tell currencies apart | `tools/sample_values.py` |
| 14 December 2026 | T4.5 | `fact_email_campaign_daily` counted sends deleted at source, against D1 | The fact leaves them out |
| 14 December 2026 | T4.5 | Unassigned tickets appeared as a nameless agent in both agent performance reports | `-1` left out |
| 14 December 2026 | T4.7 | `dt_member_engagement` counted an order once for each of its lines, and again for each loyalty event that day (240 for 60); the scorecard took the same | Orders and events reduced to one row a day first |
| 14 December 2026 | T4.7 | The `unknown` row appeared as a customer and a membership in three reports | Left out |
| 14 December 2026 | D12 | Sales reports counted cancelled orders | Left out; the trial checks and made-up data follow the same rule |
| 14 December 2026 | T4.8 | `dt_channel_spend_revenue` repeated campaign, touch and order figures across each other (spend 45 for 25, order revenue 705 for 83); the scorecard took the same | Each totalled before they meet; order revenue on a row of its own per channel |
| 14 December 2026 | T4.8 | Promotion reports took the discount off a line total that was already net of it, counted tax as sales, and counted a line twice when it had two promotions | Gross is quantity x price; lines counted once |
| 14 December 2026 | T4.8 | `dt_customer_marketing_360` had a row a membership, not a customer, and an `unknown` row holding all anonymous orders | One membership a customer; `unknown` left out |
| 14 December 2026 | T4.8 | Three marketing views listed anonymous rows, `vw_stg_customer_membership` repeated activity under every membership, and `dim_campaign__marketing` listed `unknown` | Fixed |
| 14 December 2026 | T4.12 | `dt_inventory_status` dropped a shop that had not counted stock on the latest day of all | Each shop's latest count |
| 14 December 2026 | T4.12 | `dt_inventory_health` counted stock sent to another shop as shrinkage | Waste only |
| 14 December 2026 | T4.10 | Order reports added pounds, euros and dollars together, and counted tax as sales and profit | Converted to USD, before tax |
| 14 December 2026 | T4.10 | The sample's exchange rates were random (0.002 to 500, types `Type A`) | A rate a day near the real ones, `tools/sample_stories.py` |
| 15 December 2026 | T4.10 on the trial | Five order reports failed to build on Snowflake: the rate report refreshed hourly, they every 30 minutes, and a dynamic table cannot lag more than its inputs. DuckDB cannot show this | Rate report refreshes every 30 minutes |
| 15 December 2026 | T4.10 on the trial | 154 order lines from before 30 December had no rate, as the sample's rates began late; the new trial check caught it | Sample rates cover two years |
| 15 December 2026 | T4 analytics: email, engineering, marketing return | Rates of a list were of zero on its first day; the change in email revenue per email counted a first day as full change; weekly and monthly engineering reports dropped teams with only incidents or pull requests; Jira days with only resolutions vanished; the month-before incident figure took the last month with incidents; ad spend ignored currency; unknown customers counted as new | Fixed, 13 cases in run_analytics_figures_check.py |
| 15 December 2026 | T4 support, hiring, sales pipeline | First response time only averaged solved tickets; hires were counted in the month of application, not of hire; the month before took the last month with data; pipeline value added pounds and dollars. Logged, not changed: a candidate who skips a stage shows 0% conversion into the next stage | Fixed, 8 cases in run_hiring_support_figures_check.py |
| 15 December 2026 | T4 profit and loss, billing, subscription revenue, vendors | Profit and loss showed income as negative and left out cost-of-sales accounts, other income and the closing-entry problem; billing counted void and written-off invoices as owed; a payment did not count on the day it was made and a payment with no customer counted as a subscriber; vendor change in the first month was the whole value | Fixed, 8 cases in run_finance_analytics_figures_check.py |
| 15 December 2026 | T4 loyalty, product usage, retention, feature adoption, stock health | Tier moves were found by alphabet, not rank (Silver to Gold read as a downgrade); retention counted a returning user as new and showed 0% for days not yet passed; average session time was 0 on days with no sessions; month-before figures skipped gaps. Logged, not changed: dt_location_targets_monthly drops monthly targets that have an end date in the past, so earlier months vanish; needs a decision on what an end date means | Fixed, 9 cases in run_product_analytics_figures_check.py; sample users now join over two years |
| 15 December 2026 | T4 trends (user asked that reports serve daily, weekly, monthly and quarterly trends) | Day reports kept 90 days and month reports 13 months, starting part way through a period; monthly targets with a past end date vanished. Now every history window comes from history_start(): 400 days, 25 months, starting on the first day of a quarter, set by variables history_days and history_months; past monthly targets are kept | Fixed; test_report_history.py stops new literal windows; cases for a day 300 days back, an incident 18 months back and an ended target |
| 15 December 2026 | T4 ledger and aging | Aging used the days-overdue figure the feed carried when loaded, not today; mixed pounds and dollars; dropped any customer or vendor not known, so money owed vanished; ledger reports added amounts in each journal's own currency and joined accounts by the wrong key; the monthly profit and loss let closing entries zero the year. Logged: a fact whose date is empty resolves every history dimension to unknown (found in test setup), worth a data quality test | Fixed, 8 cases in run_ledger_figures_check.py; the full run now also runs the 9 check scripts it had left out |
| 16 December 2026 | T4 sales pipeline | The forecast report added every day's snapshot of open deals across the month, so each deal counted about 30 times, and counted a won deal's amount for every day after it closed; weekly wins landed in the week a deal was expected to close and dropped reps with wins but no activity; pipeline and wins were not in dollars; unknown owners and stages and a first stage move were dropped | Fixed, 8 cases in run_sales_figures_check.py; full run and CI rehearsal pass (3359 passed, 0 errors) |
| 16 December 2026 | T4 supply chain (10 reports) | Received quantity in order tracking was the damaged quantity; every order cost was added in its own currency and cancelled orders still counted as spend; vendor performance matched receipts to orders only when both fell on the same day, so most deliveries vanished, and averaged daily averages; the inventory report counted every order ever placed as still to arrive and read only the latest day of any count; weekly turnover showed false zeros and scaled part weeks to seven days; the scorecard averaged months without weighting by orders; unknown vendors, places and products were dropped | Fixed, 13 cases in run_supply_chain_figures_check.py; unit tests, operations 65/65, all domains 9/9 pass; trial: build 2599 passed, 0 errors, 108 of 108 refreshed, checks 45 of 45, tables suspended |
| 16 December 2026 | T4 workforce (5) and recruiting (4) | Labour, pay and training reports dropped anything for a place, person or course not in the dimensions; pay was added in each slip's own currency and counted slips as people; the review report kept only each person's latest review so no trend could be seen; training had no date and no pass rate; the pipeline report counted closed applications as active and compared where applications sit now with where others sit; channel growth compared with the last month that had data, not the calendar month before; time to hire was by application week, not hire week; the recruiter scorecard counted hires only among recent applications and showed false zeros | Fixed, 8 cases in run_workforce_figures_check.py and 10 in run_recruiting_figures_check.py; unit tests, reporting, all domains pass; trial run pending |
| 16 December 2026 | T4 subscriptions, product activity, session links, reference data and metadata (all remaining reports) | MRR movement and health now carry dollar columns at the day's rate and keep churn under the subscription's plan; cohort retention counts the whole cohort in month 0 and keeps emptied months; daily active users count identified users only; weekly retention covers whole weeks with zero rows; customer segments leave out test accounts and the unknown member and mark unknown value; the business unit tree gains level and path and ignores the unknown member and deleted parents; pipeline health and report usage gain success rates and skipped counts, with NULL for an empty day; generated view SQL keeps models with no columns. | Subscriptions 6, product activity 9, attribution 15, reference 5, metadata 7 pass; full run 0 failures, CI rehearsal ERROR=0 WARN=19 (was 16; sample-feed freshness and quality warnings, to look at in T16); all 145 reports now compared; trial 45/45 with build PASS=2599 WARN=17 ERROR=0, tables suspended |
| 16 December 2026 | T6 first part, T7, T8, T4.9, T4.11, T11.5 | Feed columns compared with their model; 13 data tests damaged once; the same row wins when two feed rows tie; weekly unique customers counted once; warning when one customer id comes from two systems | Full local run 0 failures, CI rehearsal ERROR=0 WARN=20; trial 45/45, build PASS=2600 WARN=17 ERROR=0, tables suspended |
