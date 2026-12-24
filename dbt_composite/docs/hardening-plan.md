# Hardening plan for the composite projects

Planned 19 December 2026 from Elliott's list. Nothing here is built yet.

## Fixed points

- The models stay generic. Integration maps each source to the model (the feed contract); nothing here is
  source-specific.
- The definitions decided during testing stand, and are written down.
- Controlling what a project publishes is not needed for now.
- Confirmed by Elliott, 19 December: the role matrix below, and a manager sees only their own domains.
- This is personal work, tested locally and on the trial. The pipeline stays simple: no extra environments and no
  alerting; both are decided at a client deployment.

## Order

Linting and unit tests first, because they protect every later change. Schemas next, because access depends on them.

| Phase | Work | Passes when |
| --- | --- | --- |
| H1 | Definitions document | every money, count and status rule has a definition, its decision and the test that holds it |
| H2 | SQL linting | agreed rules; every project lints clean; the pipeline fails on a new breach |
| H3 | dbt unit tests | money, currency, history and key logic covered; run on DuckDB and Snowflake in the pipeline |
| H4 | A schema per domain | every object lands in its domain's schema on the trial; checks unchanged |
| H5 | Classification and tag-based masking | tags and policies deploy from the repository; each role sees what the matrix says |
| H6 | Roles | per domain user, team lead, manager; positive and negative access tests pass |
| H7 | Clustering | a recorded decision for every large table, applied; cost and pruning measured |
| H8 | Full run, trial cycle, pushed pipeline | all green |

## H1 Definitions

`docs/definitions.md`: revenue, sales before tax (D14), currency conversion (D13), cancelled orders (D12), refunds,
MRR and its movements, pipeline and forecast, headcount, utilisation, customer identity, deleted rows. Each with the
rule, why, the decision ID and the test.

Done 19 December: [definitions.md](definitions.md).

## H2 Linting

`sqlfluff`, Snowflake dialect, dbt templater over the one-project copy. Agree the rules, auto-fix in one commit,
prove the tables are unchanged, then enforce in the pipeline and the pre-commit hook (which skips private projects
today).

Done 19 December: `tools/lint_models.py` and `composite_core/sqlfluff.cfg`; 9,285 findings to none in all 29 projects
(159 files), identical rows in all 376 tables and reports before and after (decimals rounded, timestamps left out; 15
results differ by that much between two runs of the same code). One unused calculation removed from the churn report.
The pipeline lints the projects that changed. Two generators that matched text had to learn the new layout.

## H3 Unit tests

dbt `unit_tests` in each project's yml, ported from the hand-worked figure checks, starting with money. Unit tests
need the upstream relations to exist (some macros read their columns), so they run after an empty build. The Python
checks stay for what unit tests cannot do (reruns, late records, cross-project totals).

Done 19 December, for what can be unit tested: three tests (utilisation, customer acquisition, experiment results),
run by every `dbt build`. **Two faults found by writing them, both fixed:** utilisation counted timesheet entries
deleted at source (D1); customer acquisition counted tax and cancelled orders (D12, D14). **Limit found:** a model that
loads a feed cannot be unit tested, because its macros read the input's column list and a unit test's stand-in has
none; those stay with the scenario and figure checks. Report money rules use Snowflake functions, so their unit tests
can only run on the trial and are not written yet. Decided 19 December (Elliott): the daily rate table moved to `reference_data` as `fact_fx_rate_daily`, so any domain can
convert money, and customer acquisition is now in the reporting currency. Its amounts are summed as exact decimals,
because a floating sum changed with the build order (found by `run_chain_check.py`). The `has_rows` test now counts
rows: DuckDB answered `exists` false for a report that counts three rows.

**Verified 20 December** (H1 to H3 and the rate move): trial cycle 45/45, the three unit tests passing on Snowflake, CI
rehearsal `PASS=2263 WARN=135 ERROR=0`, every check passing. `run_chain_check.py` failed once because its two builds
fell either side of midnight; 10/10 on a rerun. Pushed: every workflow green
from the push alone (run 647): `checks` with the new lint, `deploy`, and `dbt` (29 projects, `PASS=2671 WARN=17
ERROR=0`). The old `DT_FX_RATE_DAILY` dynamic table is still on the trial, suspended; drop it by hand.

## H4 Schemas

In `DBT_COMPOSITE_DB`: `<DOMAIN>_STG` (staging and history), `<DOMAIN>` (dimensions and facts), `<DOMAIN>_RPT`
(reports, split by the reporting folders), and `OPS` (run log, quality scores, alerts). `generate_schema_name`
applies on Snowflake only, so DuckDB checks are unaffected; published sources take the owner's schema from the
generator.

**Done 20 December.** `composite_core/macros/schemas.sql` places every model; `composite_layout.schema_of` says the same
in Python, held together by `tests/test_domain_schemas.py`. The trial was moved with `tools/move_to_domain_schemas.py`
(206 tables renamed, history and logs kept). Verified: 29 projects built (`PASS=2670 ERROR=0`), 45/45 trial checks, 107
semantic metrics, reader role as before. Old views and suspended dynamic tables remain in `DBT_COMPOSITE`. Pushed and green from the push
alone (run 656: 29 projects, `PASS=2671 WARN=17 ERROR=0`).

**Dimensions in every domain (20 December).** 95 views give each domain the dimensions its facts use from elsewhere;
all match their owner's row count on the trial. `DBT_DEPLOYMENTS` and `COMPOSITE_TASK_LOG`, missed by the first move,
are now in `OPS`. `demo` is sample data, not built on Snowflake.

## H5 Classification and masking

- **Classify in the model yml:** each personal or sensitive column carries `meta.classification`
  (`name`, `email`, `phone`, `address`, `date_of_birth`, `pay`, `health_or_performance`, `free_text`).
- **Deploy:** a script creates the tags and one masking policy per data type, sets the policies on the tag, and
  post-hooks set the tag on each column after every build (a replaced table loses its tags). A test fails when a
  column that looks personal has no classification.
- **The dbt role must see unmasked data.** A dynamic table is refreshed as its owner, so a masked owner would store
  masked values in every report.
- **Matching keys:** customer matching hashes email addresses. A hash of an email is still personal data, so those
  columns are classified too.

**Done 20 December.** Classification is one dictionary by column name (`classification.yml`), not per model yml: the same
columns recur across staging, history, dimension and report tables. Verified on the trial: 249 columns in 69 relations
tagged, none missed; an ordinary role sees masked values, `<DOMAIN>_READ_UNMASKED` sees only its own domain's data;
45/45 trial checks; deployed and built by the pipeline (run 670, 29 projects, `PASS=2729 ERROR=0`). Report tables keep
the refresh modes they had before masking (104 of 108 refresh in full, chosen by Snowflake: a cost point for H7).
Found on the way: grants on a replaced table are lost, so H6 must use future grants or re-grant after each build.

## H6 Roles

**Access roles (agreed 20 December).** Per domain: `<DOMAIN>_READ_MASKED`, `<DOMAIN>_READ_UNMASKED`,
`<DOMAIN>_WRITE_MASKED`, `<DOMAIN>_WRITE_UNMASKED`, granted to the job roles below. Two levels only, no part masking.
`WRITE_MASKED` goes to a `<DOMAIN>_ADMIN` role (with `READ_MASKED`); the domain admin roles can later roll up into an
engineer role, which then writes every domain and still sees masked values unless unmasked access is granted as well.
Writing from a masked read would store the mask over the data, so an admin changes only unmasked columns.

Access roles hold grants on schemas (with future grants); functional roles hold access roles.

Per business domain:

| Role | Reads | Personal data | Pay and performance |
| --- | --- | --- | --- |
| `<DOMAIN>_USER` | the domain's reports | masked | hidden |
| `<DOMAIN>_LEAD` | reports, dimensions and facts | partly masked (domain part of an email, last digits) | hidden |
| `<DOMAIN>_MANAGER` | reports, dimensions, facts | clear | clear, for their domain |

- `reference_data` and `shared` dimensions are readable by every domain's lead and manager, masked by the role.
- Domain managers roll up to one `DATA_PLATFORM_ADMIN`; no business role can read staging or history.
- Grants are generated from the domain list into `deploy/rbac.sql`.
- A manager sees their own domains and no other; someone who manages two domains holds both roles. No separation by
  team inside a domain (no row access policies).

**Done 20 December.** `generate_roles.py` writes roles for 24 domains. Tested on the trial: a user reads only own reports,
a lead own facts masked, a manager own domain in the clear and no other, an admin writes while masked, nobody reads
staging; access survives a full rebuild. A `DATA_ENGINEER` role over the domain admins is left for later.

## H7 Clustering

Rule: cluster large event facts, and the reports over them, on the date they are filtered by (with legal entity
where reports are per entity). No clustering on dimensions or small tables: automatic clustering costs credits and
gains nothing there. The trial's tables are too small to show a gain, so the decision is made by grain and expected
volume, applied behind a variable, and re-measured on real data with `auto_cluster_review`.

**Done 20 December.** Keys on 29 event facts and bridges (nine order-scale ones added the same day), set by a post-hook behind the variable `clustering`; 9 confirmed on the
trial across orders, finance and marketing. Report tables are not clustered: they are daily or monthly summaries, and
most refresh in full. The choice rests on grain and expected volume; nothing was measured, as the trial is too small.

## H8 Final verification

**Done 20 December.** Full local run and full lint passed (rehearsal `PASS=2319 WARN=135 ERROR=0`, 0 lint findings, 0
unclassified columns). Pushed; the pipeline built 29 projects (run 684, `PASS=2729 ERROR=0`). On the trial afterwards:
45/45 checks, 107 semantic metrics, 249 personal columns tagged with none missed, role tests as designed, 29 tables with
clustering keys, report tables suspended and no scheduled task of this project running.

## Left for a client deployment

Separate development, test and production; alerts that reach a person; row access by team; exposures; volume testing
above ten times.
