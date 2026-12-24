# Architecture

Last updated: 2026-12-24 · commit b39f34d75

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

| Decision                                                         | Why it fits this project                                                                                                                  | Given up                                                                                   | Alternative not taken                                                                    | Evidence                                                                                                     |
| ---------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------ | ---------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------ |
| One dbt project per domain                                       | A domain can build, fail and be released without touching another, and each domain's models, tests and documents are small enough to read | One dbt run and one lineage graph; extra tooling to generate and order the projects        | One project with a folder per domain, which is the shape before the split                | Documented: [split-plan.md](../dbt_composite/docs/split-plan.md), decided 17 December 2026                   |
| Projects exchange published tables, not models                   | A change inside a project cannot break a reader unless it changes what the project publishes                                              | Direct `ref()` between projects; a `public.yml` to keep current                            | Reaching into another project's models                                                   | Documented: [split-plan.md](../dbt_composite/docs/split-plan.md)                                             |
| All projects in one repository                                   | One person maintains them, and a change that touches several projects lands as one commit                                                 | Releasing or reusing one project on its own without the shared folders                     | One repository per project, each pulling shared code as a versioned package              | Documented: [split-plan.md](../dbt_composite/docs/split-plan.md) says one repository, one folder per project |
| Shared macros and the history materialisation in sibling folders | Every project uses the same macros, so a fix is made once                                                                                 | A project cannot be copied out alone; it needs `composite_core/` and `dbt_scd2/` beside it | Each project depending on a pinned `composite_core` package, as the split plan describes | Inferred: see Rationale to confirm                                                                           |
| This repository is a generated copy                              | The private repository stays the single source of truth and holds the Snowflake deployment and credentials handling                       | Changes cannot be proposed here; some documents link to files that are not in the copy     | Moving the code out of the private repository, or keeping two hand-maintained copies     | Documented: `tools/export_public_dbt.py` in the private repository, chosen by the owner on 24 December 2026  |

The decisions inside each project (business IDs at the interface, hash keys, history tables that are never rebuilt) are
in [dbt_composite/docs/architecture.md](../dbt_composite/docs/architecture.md#design-decisions), which states that those
reasons are also inferred from the code.

## Rationale to confirm

- **Relative paths instead of a package.** The split plan says every project lists `composite_core` in `packages.yml`,
  pinned by version. The projects instead reach the shared folders through `macro-paths` such as
  `../../composite_core/macros` in each `dbt_project.yml`. The repository does not say whether this was a deliberate
  change. TODO: verify.
- **Why one repository.** The plan states the choice but not the reasons given above; those are reconstructed from the
  size of the work and the single maintainer. TODO: verify.

## Known gaps

- **No real data.** The models are shown to build, and a subset is shown to give the expected figures, on made-up data.
  None has run on real feeds. [testing-plan.md](../dbt_composite/docs/testing-plan.md) records what is compared.
- **Placeholder business settings.** Fiscal year, holidays, dayparts, data quality rules and thresholds, and alert
  severities need setting for a real organisation.
- **Generated descriptions.** Model and many column descriptions are generated from names and structure and need a
  business owner to confirm them.
- **Counts differ between documents.** The number of projects (29 or 31) and of reports (122, 133, 145 or 176) varies
  because the documents were written at different times. This page and the README use counts taken from the files in
  this copy: 31 projects, 79 dimensions, 116 facts, 3 bridges and 176 reports.
- **Documents link to files outside this copy.** Deployment to Snowflake is automated from the private repository, so
  links such as `../../docs/DEPLOYMENT.md` in the generated pages do not resolve here.

## How this project was built

Built with Claude Code, Anthropic's AI coding assistant, as a complementary tool. Elliott Fairhall is the author and
owner, and debugs, tests and uses the project for learning and development.
