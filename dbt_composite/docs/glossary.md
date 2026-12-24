# Technical glossary

Last updated: 2026-12-09 · commit fa58582ac

Business terms are in [glossary-business.md](glossary-business.md).

| Term | Meaning |
| --- | --- |
| Feed | A staging table in `INTEGRATED_DB` that an integration loads. Declared in `models/sources.yml`. Carries business IDs. |
| Business ID | An identifier from the source system, such as `customer_id`. |
| Business key | The business ID columns that identify one record, in a fixed order. |
| Key | A hash (`md5`) of the business key, or of the grain for a fact. Text, not a number. |
| Unknown member | The row with key `-1` that every dimension holds, and that unmatched links point at. |
| Durable key | `<entity>_durable_key`: the same for every version of a Type 2 record. |
| Type 1 dimension | One current row per record, overwritten on change. |
| Type 2 dimension | One row per version, with `effective_from`, `effective_to` and `is_current`. |
| History table | `ods_*`: every version of each record, kept by the SCD2 materialisation. |
| Fact | A table with one row per grain (an event or measurement) and a key column per dimension. |
| Grain | The columns that make one fact row unique. |
| Bridge | A fact that resolves a many-to-many link, such as order line to promotion. |
| Link | A key column in a model that points at another model, with the rule for finding the row. |
| Unresolved link | A link whose record had not arrived; set to `-1` and flagged `has_unresolved_link`. |
| Domain | A folder of related models (`orders`, `customers`). Can be switched on or off. |
| Conformed dimension | A dimension several facts share, so they can be compared. |
| Semantic model | A YAML description of tables, joins and measures for a BI or natural language tool. |
| Report | A model under `reporting/`: a dynamic table or view over facts and dimensions. |
| `meta.dq` | The data quality rules a model declares in its yml. |
| Score | `overall_dq_score` in `dq_metrics`: the mean of the quality components that apply. |
| Run log | `dbt_run_log`: one row per node result per dbt invocation. |
