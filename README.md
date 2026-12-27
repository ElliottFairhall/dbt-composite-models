# dbt Composite Models

> Architecture and design rationale: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)

[![Snowflake](https://img.shields.io/badge/Snowflake-Cloud%20Data%20Platform-29B5E8?style=flat&logo=snowflake)](https://www.snowflake.com/)
[![dbt](https://img.shields.io/badge/dbt-Core%201.9%2B-FF694B?style=flat&logo=dbt)](https://docs.getdbt.com/)
[![DuckDB](https://img.shields.io/badge/DuckDB-Local%20runs-FFF000?style=flat&logo=duckdb&logoColor=black)](https://duckdb.org/)
[![Status](https://img.shields.io/badge/Status-Learning%20project-blue)](docs/ARCHITECTURE.md#known-gaps)

A source-agnostic dbt model set for Snowflake, built as a learning and portfolio project. Any source system can feed it
by loading staging tables that carry business IDs; the models then build history, dimensions, facts and reports from
those feeds. It is split into 31 dbt projects, one per business domain, so a domain can be built, tested and read on its
own.

**Status:** built and tested with made-up data on DuckDB, and as a dbt project inside Snowflake on a trial account
(December 2026). It has not been run on real feeds, and business settings such as the fiscal year, holidays and data
quality thresholds are placeholders. [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md#known-gaps) lists the known gaps.

______________________________________________________________________

## Try it

Test everything on DuckDB, with no Snowflake account:

```bash
python -m venv .venv && source .venv/bin/activate
pip install -r dbt_composite/requirements-dbt.txt
python tools/dbt_pipeline.py check --full
```

To deploy to a Snowflake account, follow [docs/DEPLOYMENT.md](docs/DEPLOYMENT.md). It covers the account setup script,
the environments, the build and loading made-up sample data. No real data is included.

## Features

- **One dbt project per domain** - 31 projects that read each other's published tables through `source('pub_<project>')`
  and never each other's models, with a build order in `composite_projects/order.yml`.
- **Business IDs, not surrogate keys, at the interface** - a dimension and every fact that points at it build the key
  the same way, so neither needs to know when the other loads.
- **Dimensional model** - 79 dimensions, 116 facts and 3 bridges, built from shared macros so each model file holds only
  what is specific to it.
- **Type 2 history without rebuilds** - a shared SCD2 materialisation keeps every version of a record and is protected
  from `--full-refresh`.
- **176 reports** - dynamic tables and views over the facts and dimensions, ready for dashboards, plus semantic models.
- **Data quality and metadata** - quality scores per model and column, a run log, pipeline runs and alerts recorded as
  tables.
- **Generated documentation** - a page per model, a data dictionary, source-to-target mapping with CSV, ERDs and a
  glossary, all written from the code.

______________________________________________________________________

## Architecture

Data flow inside the models ([draw.io source](dbt_composite/docs/diagrams/data-flow.drawio)):

![Data flows from any integration into feeds, then dimensions and facts, then reports and semantic models](dbt_composite/docs/diagrams/data-flow.png)

How the 31 projects read each other ([draw.io source](docs/diagrams/project-dependencies.drawio)):

![Reporting reads the domain projects, which read orders, finance, customers, products and shared, which read reference_data](docs/diagrams/project-dependencies.png)

### Layer Overview

| Layer            | Models               | What it does                                                                  |
| ---------------- | -------------------- | ----------------------------------------------------------------------------- |
| **Feed**         | `sources.yml`        | The contract: the tables an integration loads, with key and freshness checks. |
| **Staging**      | `stg_*`              | Prepares a history feed for versioning (keys, change-detection hash).         |
| **History**      | `ods_*`              | Every version of each record, kept by the shared SCD2 materialisation.        |
| **Dimension**    | `dim_*`              | Type 1 (one current row) or Type 2 (one row per version), with a key per row. |
| **Fact, bridge** | `fact_*`, `bridge_*` | One row per grain, with a key for each dimension it links to.                 |
| **Reporting**    | `reporting/`         | Dynamic tables and views over the facts and dimensions.                       |
| **Metadata**     | `metadata/`          | Run log, pipeline runs, alerts, report usage and normalisation tables.        |
| **Data quality** | `data_quality/`      | Scores per model and column, and the latest status per table.                 |

______________________________________________________________________

## Domains

| Group      | Projects                                                                                                                      |
| ---------- | ----------------------------------------------------------------------------------------------------------------------------- |
| Commercial | `orders`, `products`, `customers`, `customer_service`, `sales_crm`, `subscriptions`, `payments`                               |
| Marketing  | `marketing`, `email_marketing`, `paid_media`, `product_analytics`                                                             |
| Finance    | `finance`                                                                                                                     |
| Operations | `supply_chain`, `workforce`, `recruiting`, `engineering`, `work_management`, `locations`, `sustainability`, `risk_compliance` |
| Sectors    | `sectors_contracts`, `sectors_food_service`, `sectors_manufacturing`, `sectors_professional_services`                         |
| Platform   | `feeds`, `reference_data`, `shared`, `metadata`, `data_quality`, `reporting`, `demo`                                          |

Each project has its own `README.md` listing its purpose, its models, and what it reads and is read by.

______________________________________________________________________

## Project Structure

```text
dbt-composite-models/
├── README.md
├── docs/
│   ├── ARCHITECTURE.md           # Design rationale, project dependencies, known gaps
│   ├── DEPLOYMENT.md             # Test on DuckDB, deploy to Snowflake
│   └── diagrams/                 # draw.io sources and PNGs
├── composite_projects/           # 31 dbt projects, one per domain
│   ├── order.yml                 # Build order and what each project reads
│   ├── orders/                   # Example: dbt_project.yml, models/, public.yml, README.md
│   └── ...
├── composite_core/               # Shared macros and generic tests
├── dbt_scd2/                     # SCD2 history materialisation and its tests
└── dbt_composite/                # Shared settings, profiles, tooling and documentation
    ├── profiles.yml              # DuckDB for local runs, Snowflake via environment variables
    ├── docs/                     # Architecture, data dictionary, mapping, ERDs, diagrams
    └── semantic_models/
```

______________________________________________________________________

## Getting Started

Run one domain locally on DuckDB with made-up data:

```bash
pip install -r dbt_composite/requirements-dbt.txt
dbt deps  --project-dir composite_projects/orders --profiles-dir dbt_composite
dbt build --project-dir composite_projects/orders --profiles-dir dbt_composite
```

A project reads other projects' published tables, so build what it reads first (see `composite_projects/order.yml`). To
build everything as one project, run `python dbt_composite/flatten.py /tmp/flat` and point `dbt build` at that folder.

`dbt_composite/profiles.yml` also has Snowflake targets that read their connection details from environment variables
(`SNOWFLAKE_ACCOUNT`, `SNOWFLAKE_USER` and so on). Nothing is stored in the repository.

______________________________________________________________________

## Documentation

| Read                                                                      | When you want                                           |
| ------------------------------------------------------------------------- | ------------------------------------------------------- |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)                              | The design in one page and what is not done yet         |
| [docs/DEPLOYMENT.md](docs/DEPLOYMENT.md)                                  | How to test on DuckDB and deploy to Snowflake           |
| [dbt_composite/docs/architecture.md](dbt_composite/docs/architecture.md)  | The full architecture: layers, keys, links, decisions   |
| [dbt_composite/docs/README.md](dbt_composite/docs/README.md)              | The index of all generated and written documentation    |
| [dbt_composite/docs/dictionary/](dbt_composite/docs/dictionary/README.md) | Every column of every model                             |
| [dbt_composite/docs/mapping/](dbt_composite/docs/mapping/README.md)       | Feed-to-model and column-level source-to-target mapping |

______________________________________________________________________

## How this was built

Built with Claude Code as a complementary tool. Elliott Fairhall is the author and is the person who debugs, tests and
uses it.

______________________________________________________________________

## Licence

Licensed under the [PolyForm Noncommercial License 1.0.0](LICENSE). You may use, copy and change the code for personal,
educational and research purposes and for other noncommercial uses. Commercial use is not permitted. This is a
source-available licence, not an open source one.

______________________________________________________________________

## Author

**Elliott Fairhall** *Data Engineering Portfolio*

______________________________________________________________________

More projects on [Data Flakes](https://www.data-flakes.dev/projects/).
