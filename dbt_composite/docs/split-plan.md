# Splitting dbt_composite into one dbt project per domain

Decided 17 December 2026 (Elliott): full separation; projects read each other's published tables as sources; one
repository, one folder per project. Nothing here is built yet. This is the plan and the rules the build has to meet.

## Why, and what "separate" means

A domain is a folder under `models/` today. Separate means each domain:

- has its own `dbt_project.yml`, tests, docs and version;
- builds into its own schema and is published to Snowflake as its own project object;
- can be built, fail and be released without building or breaking any other domain;
- reads other domains only through tables they have chosen to publish, never by reaching into their models.

## The shape

The domains form layers (measured from the parsed project on 17 December: 66 domain-to-domain links):

| Layer | Domains | Reads |
| --- | --- | --- |
| 0 | `shared`, `reference_data`, `data_quality` | nothing but feeds |
| 1 | `products`, `customers`, `locations`, `engineering`, `recruiting`, `workforce`, `paid_media`, `email_marketing`, `subscriptions`, `product_analytics`, `work_management` | layer 0 |
| 2 | `finance`, `customer_service`, `sales_crm`, `supply_chain` | layers 0 and 1 |
| 3 | `orders`, `payments`, `marketing`, `sectors` (four sub-projects), `metadata` | layers 0 to 2 |
| 4 | `reporting` | everything |

Layer 3 and 4 numbers will be re-measured when the split is drawn: the first cut moved three models to remove loops
(T13.1) and the split has to hold the same rule, **no project reads one that reads it**.

## How one project reads another

1. The upstream project lists the models it publishes in its `_public.yml`: name, columns, types, and an enforced
   model contract. Anything not listed is private and may change without notice.
2. The downstream project declares each one as a `source()` in its own `sources.yml`, pointing at the upstream
   project's schema. The source's columns are checked against the upstream contract by a test, so a change upstream that
   breaks a reader fails in CI before it ships.
3. Build order comes from the task graph (`chain.py` generalised to projects), not from dbt.

`feed()` stays as it is: it is how a project reads the integration layer, and is not changed by the split.

## What is shared

One package, `composite_core` (macros: `feed`, `grain_key`, `date_key`, `safe_divide`, the history materialisation
`dbt_scd2`, the dq and history tests, `grant_reader`). Every project lists it in `packages.yml`, pinned by version. It
holds no models and no data.

## Phases (each ends with its check passing, then a commit)

- [x] **S1** Write the rules down and make them checkable. `check_split.py` reads the parsed project and fails on: a
  loop between projects; a model reading another project's model other than through a published source; a published
  model with no contract; a project with a model in it that is not in its folder. Run on today's single project
  as a plan: it should list what has to move.
  17 December: `split.py` holds the rules and `check_split.py` prints the plan (`--check` fails on a broken rule);
  `tests/test_split_rules.py` tests the rules on a made-up project (5 tests). On today's project: 27 projects and 376
  models (the sectors count as four projects), **no loops**, six layers (0 to 5; `reporting` and the cross-project
  tests sit on top), **99 models to publish** and 569 reads across projects to name as sources, plus 379 test reads
  that must move to the owning project or to `integration_tests`. Nothing is published yet, so every cross-project
  read is listed as "unpublished" and `--check` fails by design until S3 to S5 publish them. The plan's layer table
  was approximate; the real one is in the output of `python check_split.py`.
- [x] **S2** Create `composite_core` and make the single project use it, with nothing else changed. Pass: the full
  check run gives the same results as before. 18 December: the 16 shared macros moved to `solutions/composite_core/macros`
  (`git mv`, history kept); every project lists `../composite_core/macros` and the two `dbt_scd2` folders in
  `macro-paths`, and `tools/dbt_snowflake.py` copies `composite_core` into the project it publishes. **Changed from the
  plan:** a path in `macro-paths` replaces the `packages.yml` entry. It is how `dbt_scd2` is already shared, a Snowflake
  project object must be self-contained anyway (the publish tool assembles it), and a local package would pull
  `dbt_scd2`'s own models in. Result: 140 unit tests, `check_codebase` 0 problems, every figure check passed (the same
  counts as before), CI rehearsal `SUCCESS=3355 WARN=20 ERROR=0` and dbt `PASS=2196 WARN=134 ERROR=0 TOTAL=2330`
- [x] **S3** Split the bottom layer (`shared`, `reference_data`, `data_quality`) into projects and publish their
  contracts. Pass: the rest of the project, still one project, reads them as sources and gives the same rows and
  values on DuckDB and on the trial. 18 December: `demo`, `reference_data`, `data_quality`, `shared` and a new `feeds`
  project (every feed table with its tests, `sources.yml` moved there whole) are now projects under
  `solutions/composite_projects`; 325 reads of `reference_data` and 41 of `shared` became `source('pub_<project>', ...)`.
  **What was built:** `split_project.py` (the one-off move and rewrite), `generate_projects.py` (each project's
  `dbt_project.yml`, `public.yml`, `_published.yml`, `_feeds.yml`, `order.yml` and `published_by`), `tools/composite_layout.py`
  (where everything is), `pub()` in the shared macros (a ref in the project that owns a model, a source elsewhere), and
  a `Run` helper that builds every project in order into the same database.
  **Changed from the plan:** (1) all projects write to the one schema, so the 40 check scripts and the reader role are
  unchanged; (2) the contract is the published names in `public.yml` and the documented columns, not dbt's enforced
  contracts, which need an exact type for every column and differ between DuckDB and Snowflake; (3) the feed
  tests live in the `feeds` project, the other projects declare only the feed tables they read.
  **Found on the way, all fixed:** the run-log hook never committed a run of tests only (so a failing test raised no
  alert); every project deleted the whole day's data-quality rows; macros that told a domain by its folder name; the
  normalisation tables, which describe the whole graph, are now written by each project for its own models; a model
  that links to a dimension's versions read the declaring model's code, which another project's is not in the graph,
  so the link is copied into the published source; tests that point into a project switched off by `domains` are
  left out, as they used to drop out by themselves; generic tests moved to `composite_core/tests/generic`.
  **Result:** every figure check passes on the split layout (`run_sample_check` 10/10, `run_scenarios` 18/18,
  `run_all_domains` 11/11, `run_quality_check` 34/34, `run_metadata_figures_check` 8/8, `run_accounting_check` 22/22,
  `run_chain_check` 10/10 (now: projects built in another valid order give the same tables), and the others as
  before); 141 unit tests; CI rehearsal builds the projects in order, `PASS=2205 WARN=134 ERROR=0` (before:
  `PASS=2196 WARN=134`, the nine more are new tests); on the trial every project built (`feeds` 256, `data_quality`
  11, `reference_data` 183, `shared` 33, the rest 2,137, 9 warnings, 0 errors) and the 45 trial checks passed. The
  published trial objects are now one per project (`COMPOSITE_REFERENCE_DATA` and so on, `COMPOSITE` for what is left)
- [x] **S4** Split the remaining layers one at a time, bottom to top, same pass condition each time. 18 December: done
  in one pass rather than layer by layer, because the move and the checks are the same each time and the domain graph
  has no loops: the 22 remaining domains (customer_service, customers, email_marketing, engineering, finance,
  locations, marketing, orders, paid_media, payments, product_analytics, products, recruiting, sales_crm,
  subscriptions, supply_chain, work_management, workforce and the four sector extensions) are projects under
  `solutions/composite_projects`, 27 in all with the S3 ones; `metadata` and `reporting` stay in `dbt_composite` until S5
  (`fact_report_usage` reads the reporting graph). 126 models are published; the build order is in `order.yml`.
  **Result:** every figure check passed (`run_all_checks.sh` exit 0) and the checks about the split itself ran the
  projects as they are: `run_sample_check` 10/10, `run_scenarios` 18/18, `run_chain_check` 10/10, `run_all_domains`
  11/11; the 2,095 tests of the 27 projects are exactly the tests of the one-project copy. CI rehearsal (all projects
  in order) `PASS=2249 WARN=134 ERROR=0` (44 more than before only because each new project counts its two
  end-of-run hooks). On the trial every project was published and built (`ERROR=0` in all 27, 9 warnings, as expected)
  and the 45 trial checks passed. **Cost of the split:** one dbt run per project makes a command take minutes, so the
  figure checks run on `flatten.py`'s one-project copy of the same files (rows and tests identical) and only the
  checks about the split itself run the projects one by one. The full run is about two hours
- [x] **S5** `reporting` last. It reads 20 projects; its sources are generated, not written by hand. 19 December:
  `metadata` and `reporting` are projects too (29 in all, 133 models published); `dbt_composite` holds no models, only
  the project-wide tests, the tooling and the documents. `fact_report_usage` takes the report names from a generated
  variable, because the reports are in another project. **Faults found and fixed:** a variable named like its project
  (`vars.reporting`) is read by dbt as that package's settings, so no report parsed (now left out of that project's
  file, with a test); the reports' grant hook had replaced the change-tracking hook; the sample check looked for reports
  only in the residual project's manifest and passed with none (it now reads every project's and fails on an empty
  list). **Result:** every check passed (`run_chain_check` 10/10, `run_sample_check` 10/10, all figure checks), CI
  rehearsal `PASS=2251 WARN=134 ERROR=0`. On the trial all 29 projects were published
  and built with no errors (13 warnings) and the 45 trial checks passed
- [x] **S6** Pipeline: `tools/dbt_pipeline.py` builds the projects that changed, and the projects that read them, in
  layer order; each is published as its own project object. A failed project holds up only what reads it. Pass: a
  green run started by a push that changed the trial, and a run where one project is broken on purpose and the
  others still ran.
  19 December, built, proven on DuckDB, and green on a pushed run (below). `tools/dbt_plan.py` (7 tests) picks the
  projects: those that changed, what reads them, then the project-wide tests; a change to the shared macros, settings
  or the pipeline builds everything. `dbt_pipeline.py` builds them in order; a failed project holds up only what reads
  it and the stage fails at the end, so nothing is recorded as deployed. Proof: with one `payments` model broken on
  purpose, the rehearsal reported `Failed: payments. Held up: reporting, composite.` and built the other 26. The
  Gitea job builds with dbt on the runner, not as project objects; publishing one object per project is the trial's
  route (`tools/dbt_snowflake.py <project>`)
- [x] **S7** The task graph (`deploy/tasks.sql`) is generated from the project graph instead of the domain graph.
  19 December: `generate_tasks.py` reads `order.yml`; one task per project object (`BUILD_<PROJECT>`), 3 tests. On the
  trial all 29 tasks and the finalizer succeeded in under 7 minutes (the domain graph took about 10). With the
  `orders` task broken on purpose, `marketing`, `payments`, `reporting` and the project-wide tests did not run,
  everything else (including `supply_chain`, still running when it failed) succeeded, and the finalizer logged the
  failure. Task restored and the schedule suspended
- [x] **S8** Re-run everything: `run_all_checks.sh`, a trial cycle (45 checks), the report figure checks. Update the
  operations guide, the dictionary and the generated docs. 19 December: docs updated; every check passed on the final
  layout; trial cycle 45/45. Pushed. **The first pushed run failed:** three publish tests copy the installed dbt
  packages, which exist on a developer's machine and not on a fresh checkout; fixed, and proven on a clean copy before
  pushing again. **Second push green on every workflow**, started by the push alone (run 637, `eebc8841`): `checks`,
  `deploy`, `dbt` (21 minutes, `PASS=2660 WARN=17 ERROR=0` across 29 projects, the warnings being stale history
  dimensions on the trial and the forecast report with no finished month). The report dynamic tables were suspended
  afterwards

## Things the split will change, to decide as they come up

- Cross-domain tests (relationships, order to cash) move to the project that owns the child side, or to a small
  `integration_tests` project that reads published tables only.
- Schemas: today everything lands in `DBT_COMPOSITE_DB.DBT_COMPOSITE`. Each project gets its own schema. Reports,
  grants and the reader role have to follow.
- The docs and dictionary generators read one project; they have to read all of them.
- The DuckDB rehearsal builds projects in order into one database file, so the sources resolve.

## Risks

- A published contract is a promise. Changing a column upstream now needs a version, not just an edit.
- Twenty-odd project objects is twenty-odd things to publish and grant. The pipeline has to do it, not a person.
- The rehearsal gets slower, because each project parses on its own.
