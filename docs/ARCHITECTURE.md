# Architecture

Last updated: 2026-12-26

The shape of this repository and why it is built that way. How the models themselves work (feeds, keys, history,
dimensions, facts) is in [dbt_composite/docs/architecture.md](../dbt_composite/docs/architecture.md); setup and commands
are in the [README](../README.md).

## What this is

A set of dbt projects for Snowflake that turn any source's staging feeds into dimensions, facts and reports. The models
are split into 31 dbt projects, one per business domain. Each project builds, tests and fails on its own, and reads
other projects only through tables they publish.

## How the projects depend on each other

![31 dbt projects arranged in layers: reporting reads the domain projects, which read orders, finance, customers, products and shared, which read reference_data](diagrams/project-dependencies.png)

Source: [project-dependencies.drawio](diagrams/project-dependencies.drawio). An arrow points from the project that reads
to the project it reads from. The diagram is simplified to the main chains; the complete list is the `reads:` section of
[composite_projects/order.yml](../composite_projects/order.yml). Left out: `feeds` (it declares the sources and reads
nothing), `data_quality`, `metadata` (reads `data_quality`), `demo`, and the sector projects' individual reads.

- A project reads another's **published** tables with `source('pub_<project>', ...)`, never its models. Each project's
  `public.yml` lists what it publishes.
- `order.yml` also gives the build order. A failed project holds up only the projects that read it.
- `dbt_composite/generate_projects.py` writes each project's `dbt_project.yml`, sources, `public.yml` and `order.yml`
  from the model files, so the split stays consistent as models change.

## Design decisions

| Decision                                                         | Why it fits this project                                                                                                                  | Given up                                                                                   | Alternative not taken                                             |
| ---------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------ | ----------------------------------------------------------------- |
| One dbt project per domain                                       | A domain can build, fail and be released without touching another, and each domain's models, tests and documents are small enough to read | One dbt run and one lineage graph; extra tooling to generate and order the projects        | One dbt project with a folder per domain                          |
| Projects exchange published tables, not models                   | A change inside a project cannot break a reader unless it changes what the project publishes                                              | Direct `ref()` between projects; a `public.yml` to keep current                            | Reaching into another project's models                            |
| All projects in one repository                                   | One person maintains them, and a change that touches several projects lands as one commit                                                 | Releasing or reusing one project on its own without the shared folders                     | One repository per project, each pulling shared code as a package |
| Shared macros and the history materialisation in sibling folders | Every project uses the same macros, so a fix is made once                                                                                 | A project cannot be copied out alone; it needs `composite_core/` and `dbt_scd2/` beside it | Each project depending on a pinned `composite_core` package       |

The decisions inside each project (business IDs at the interface, hash keys, history tables that are never rebuilt) are
in [dbt_composite/docs/architecture.md](../dbt_composite/docs/architecture.md#design-decisions).

## Known gaps

- **No real data.** The models are shown to build, and a subset is shown to give the expected figures, on made-up data.
  None has run on real feeds. [testing-coverage.md](../dbt_composite/docs/testing-coverage.md) lists what each model is
  compared against.
- **Placeholder business settings.** Fiscal year, holidays, dayparts, data quality rules and thresholds, and alert
  severities need setting for a real organisation.
- **Generated descriptions.** Model and many column descriptions are generated from names and structure and need a
  business owner to confirm them.
- **Some figures in generated pages may be out of date.** This page and the README use counts taken from the files: 31
  projects, 79 dimensions, 116 facts, 3 bridges and 176 reports. A few pages written earlier give other counts.
- **The default environment has not been set up on an empty account.** [DEPLOYMENT.md](DEPLOYMENT.md) lists what has
  been run and where. The DuckDB check runs on every push.
- **A few generator scripts read the author's original SQL scripts**, which are not included. They only matter when
  regenerating some documents, not for building or deploying.

## How this project was built

Built with Claude Code, Anthropic's AI coding assistant, as a complementary tool. Elliott Fairhall is the author and
owner, and debugs, tests and uses the project for learning and development.
