# Documentation

Last updated: 2026-12-09 · commit fa58582ac

Documentation for `solutions/dbt_composite`. The [project README](../README.md) is the short overview and the commands.

| Read | When you want |
| --- | --- |
| [architecture.md](architecture.md) | How the models are built, how keys and links work, and why |
| [using-together.md](using-together.md) | How to combine facts, dimensions, reports, scores and alerts, with queries |
| [definitions.md](definitions.md) | What each figure means, why, and what holds the rule |
| [models/index.md](models/index.md) | Each dimension and fact on its own: feed, key, links, columns, rules, who reads it |
| [reports/](reports/README.md) | The report catalogue: each of the 176 reports with its purpose, grain, and every column defined and calculated, by area |
| [reports.md](reports.md) | What each report reads, and the semantic models |
| [../../composite_projects/](../../composite_projects/) | A README in each of the 31 dbt projects: what it is for, its models, and what it reads and is read by |
| [data-quality.md](data-quality.md) | The checks, the score, and how to read it |
| [metadata.md](metadata.md) | The run log, pipeline runs, alerts, report usage and normalisation tables |
| [operations.md](operations.md) | Running, scheduling, variables, connecting, the check scripts, troubleshooting |
| [diagrams/](diagrams/) | The draw.io sources and PNGs: data flow, link resolution, metadata flow |
| [mapping/](mapping/README.md) | Feed to model, original table to model, and column-level source-to-target mapping, with CSV |
| [dictionary/](dictionary/README.md) | Every column of every model: type, role, description, rules, with CSV |
| [testing-plan.md](testing-plan.md) | What has been tested, what is outstanding and in what order |
| [testing-coverage.md](testing-coverage.md) | Each model: what compares its figures, generated |
| [glossary.md](glossary.md) | Technical terms |
| [glossary-business.md](glossary-business.md) | Business terms: domains, entities, common attributes, acronyms |

## Which files are generated

`models/`, `reports.md`, `mapping/`, `dictionary/` and `glossary-business.md` are written by `python generate_docs.py` and `python generate_mappings.py` from the model SQL, `sources.yml` and the `meta.dq`
rules. `reports/` and the report descriptions in the reporting yml are written by `python generate_report_docs.py` from each report's SQL and
[report_notes.yml](report_notes.yml); each project's `README.md` is written by `python generate_project_docs.py` from [projects.yml](projects.yml) and the models. Do not edit them by hand; change the code and regenerate. The other pages are written by hand and checked against
the code when they were written.

## Status

Everything was built and checked on DuckDB with made-up feeds. It has since run on a Snowflake trial account, not on real feeds. Business settings
(fiscal year, holidays, dayparts, data quality rules and thresholds, alert severities) are placeholders. See the known
limits in [operations.md](operations.md#known-limits).

## How this was built

The project was built with Claude Code as a complementary tool. Elliott Fairhall is the author and is the person who
debugs, tests and uses it. Treat anything marked `TODO: verify` as unconfirmed.

## Known gaps in the documentation

- Rationale in [architecture.md](architecture.md) is inferred from the code and the brief given while building; the
  repository does not record the decisions elsewhere.
- Model descriptions are generated from names and structure. Column descriptions come from the original table comments
  where they exist (3,116 of 3,750), are generated for columns dbt adds (587), or were drafted from the column name (47, marked *curated*).
  Business definitions need an owner to confirm them.
- Report output columns are defined in [reports/](reports/README.md), not in the dictionary. Their wording is generated from the SQL, so it describes the calculation exactly but not always the business reason; the purpose of each report is written by hand in [report_notes.yml](report_notes.yml).
