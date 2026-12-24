# Architecture

Last updated: 2026-12-12 · commit 455ae2619

How the composite models are built and why they connect without knowing what loads them.

## The idea

Any integration can feed the models, so the models make no assumption about the source. The only interface is the
**staging feed**: a table in `INTEGRATED_DB` whose columns carry **business IDs** (`customer_id`, `order_id`), never
surrogate keys. dbt turns IDs into keys, and because a dimension and everything pointing at it build the key the same
way, a fact finds its dimension without either knowing about the other's load.

![Data flows from any integration into feeds, then dimensions and facts, then reports and semantic models](diagrams/data-flow.png)

Source: [data-flow.drawio](diagrams/data-flow.drawio). Staging views and history tables (`stg_*`, `ods_*`) sit between a feed and a Type 2 dimension.

## The layers

| Layer | Models | What it does |
| --- | --- | --- |
| Feed | `sources.yml` (105 feeds) | The contract. Integrations load these. Key columns are checked for nulls, freshness is checked on `load_timestamp`. |
| Staging view | `stg_*` | Prepares a history feed for versioning: key columns, change-detection hash, columns left out. Only for Type 2 dimensions. |
| History table | `ods_*` | Every version of each record, kept by the shared SCD2 materialisation. A version is added when a run finds a record changed (`history_mode: latest`), because the feeds are overwritten in place. Never rebuilt, so it is protected from `--full-refresh`. |
| Dimension | `dim_*` | Type 1 (one current row) or Type 2 (one row per version) with a key per row. |
| Fact and bridge | `fact_*`, `bridge_*` | One row per grain, with a key column for each dimension it links to. |
| Calendar | `dim_date`, `dim_time` | Date key `YYYYMMDD` and time key `HHMMSS`. A fact works them out from its timestamp; a feed with no timestamp supplies them itself, in the same formats. |
| Reporting | `reporting/` (122) | Dynamic tables and views over the facts and dimensions. |
| Metadata | `metadata/` | Run log, pipeline runs, alerts, report usage, normalisation description. |
| Data quality | `data_quality/` | Recorded scores per model and column, and the latest status per table. |

The model reference for every dimension and fact is generated: see [models/index.md](models/index.md).

## The three model shapes

Every dimension and fact is one call to a macro in `macros/composite.sql`. The model file holds only what is specific:
the feed, the key, the business-key columns and the links.

| Shape | Macro | Row per | Used for |
| --- | --- | --- | --- |
| Type 1 dimension | `type1_dimension` | record | Reference data that is overwritten when it changes |
| Type 2 dimension | `history_dimension` | version | Records whose history matters (customer, product, employee) |
| Fact | `fact_model` | grain | Events and measurements; incremental merge on the key |

A few models are plain SQL because they do not fit a shape: `dim_date`, `dim_time`, `dim_ad_platform` (a fixed list),
`fact_email_campaign_daily` and `fact_list_snapshot_daily` (aggregates), `fact_subscription_mrr_movement`.

## Keys

- **Dimension key** is `md5` of the business-key columns. When any part is null it is `-1`, the **unknown member**.
- **Type 2 key** is `md5` of the record and the version start, so each version has its own key. The **durable key**
  (`<entity>_durable_key`) is the same for every version of a record.
- **Fact key** is `md5` of the grain columns. Parts may be empty.
- **Unknown member**: every dimension except `dim_date` and `dim_time` holds a row with key `-1`, and every link that cannot find its record points at it.
  A report never loses a fact row to an inner join, and the miss is countable.

## How a fact finds its dimension

For each link a fact carries the target's business ID from the feed. At build time it joins to the dimension:

- to a **Type 1** dimension on the key built from the IDs;
- to a **Type 2** dimension on the IDs and the event time, so the fact points at the **version in force when the event
  happened** (`effective_from <= event time < effective_to`). The first version is open back to 1900 so earlier events
  still match.

A fact with no event time (`fact_application`, `fact_interview`) points at the **current** version instead.

![How a fact finds its dimension: hash the business key, match on the key or on the durable key and event time, fall back to -1 and read again later](diagrams/link-resolution.png)

Source: [link-resolution.drawio](diagrams/link-resolution.drawio).

When no row is found the link is `-1` and the fact is marked `has_unresolved_link = true`. On every incremental run
those rows are read again, so when the dimension record arrives late the fact is connected to it with no manual repair.

Links into a domain that is switched off resolve to `-1`.

Two exceptions are by design:

- A fact is **not** repointed if an older dimension version arrives after the fact already matched a newer one.
- A link from one dimension to another Type 2 dimension (for example an employee's manager) holds the **durable key**,
  so it does not change when the parent is edited. Join it to `<entity>_durable_key`.

## Domains

Each domain is its own dbt project under `solutions/composite_projects/` and reads other domains only through the
tables they publish ([split-plan.md](split-plan.md)). The `domains` variable still switches domains off, in the
one-project copy that `flatten.py` makes or in the pipeline's build. The shared customer dimension is the project
`shared` and is selected as `customer`. Reports are not gated by domain, so use `reporting: false` for a subset.

## Where it runs

- **Snowflake** is the target. Facts use `merge`, reports are dynamic tables, run results come from the adapter.
- **DuckDB** runs the same models locally for the check scripts. Anything that needs Snowflake (the report-usage
  history, dynamic tables, row counts from DML) is empty or a plain table there.

The project has run as a dbt project inside a Snowflake trial account with made-up feeds (12 December 2026). It has not
run on real feeds. See [operations.md](operations.md) for what to test first.

## Design decisions

Each reason below is **inferred from the code and from the brief given while building**; none is recorded elsewhere in the
repository. TODO: confirm with the author before relying on them.

| Decision | Reason | Given up | Alternative not taken |
| --- | --- | --- | --- |
| Feeds carry business IDs; dbt derives keys | The source is unknown and may change; keys must not depend on a load order | Numeric surrogate keys and their compact joins | Surrogate keys assigned by the loader, which would tie every integration to the warehouse |
| Text hash keys | Both sides can compute the key independently, so a fact can be built before its dimension | Smaller, faster numeric joins | Sequences, which need the dimension loaded first |
| Unknown member `-1` and a flag | Reports keep every fact row, and the miss is countable and self-healing | A simple inner join meaning "known only" | Dropping unmatched rows, or failing the build |
| Three macros, not one model per table | 108 models share three behaviours; a fix lands once | A model's SQL is not self-contained | Generating full SQL per model, which drifts |
| Facts point at the version in force at event time | Reports reproduce the world as it was | Reporting "as now" needs the durable key (recipe 2) | Always current, which rewrites history |
| Rules in `meta.dq` beside the model | The rule is next to the thing it checks | Rules are guesses until reviewed | A central rules table, as the older framework used |
| Run log written by a hook | No file load step; works with the adapter alone | Facts lag one run | Reading dbt artefacts after each run |
| Descriptions in the model yml, written to Snowflake by `persist_docs` | One place to edit; the documents and the database comments cannot differ | Descriptions are not in the SQL | Running `COMMENT ON` statements by hand, which drift |
| DuckDB for local checks | Fast, free and no approval needed for a build | Some Snowflake behaviour only shows on Snowflake | A Snowflake dev account for every check |

## Known gaps

- Nothing has run on real feeds, and publishing to Snowflake is not part of CI.
- A fact is not repointed when an older dimension version arrives after it matched a newer one.
- Every run reads each feed in full.
- `DIM_CUSTOMER` is narrower than the existing table.
