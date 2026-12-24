# sales_crm

The sales process: leads, accounts, contacts, opportunities and their stage changes, the daily pipeline snapshot, quotes, forecasts, quotas and commission.

**How it is used.** The source for pipeline, win rate, forecast accuracy and sales activity. The daily pipeline snapshot is kept so a past day can be seen as it was.

## At a glance

- **Models:** 24 SQL files, 14 with their columns described
- **Build order:** 22 of 31, after the projects it reads
- **Reads from:** `products`, `reference_data`, `shared`
- **Read by:** `reporting`

## Models

| Model | Kind | What it holds | Key or grain | Reads |
| --- | --- | --- | --- | --- |
| `dim_account` | Type 2 dimension | CRM Account dimension (SCD2) for B2B customer accounts, prospects, and partners. | key: account_id | `dim_customer`, `dim_employee`, `dim_territory`, `ods_account` |
| `dim_contact` | Type 2 dimension | CRM Contact dimension (SCD2) for B2B contacts within accounts. | key: contact_id | `dim_account`, `dim_customer`, `dim_employee`, `ods_contact` |
| `dim_lead` | Type 2 dimension | Lead dimension: one row per version of each lead, with an unknown member. | key: lead_id | `dim_account`, `dim_campaign`, `dim_contact`, `dim_employee`, `dim_opportunity`, `ods_lead` |
| `dim_opportunity` | Type 2 dimension | CRM Opportunity dimension (SCD2) tracking B2B sales deals through pipeline. | key: opportunity_id | `dim_account`, `dim_campaign`, `dim_contact`, `dim_currency`, `dim_employee`, `dim_opportunity_stage` ... |
| `dim_opportunity_stage` | Type 1 dimension | Opportunity stage master dimension defining the sales pipeline stages. | key: stage_id |  |
| `dim_territory` | Type 2 dimension | Sales territory dimension: one row per version of each sales territory, with an unknown member. | key: territory_id | `dim_employee`, `ods_territory` |
| `fact_commission` | Fact | One row per commission earned by a seller in a period. | grain: commission_id | `dim_currency`, `dim_employee`, `dim_opportunity` |
| `fact_forecast_submission` | Fact | One row per forecast a seller submitted for a period and category. | grain: submission_id | `dim_currency`, `dim_employee`, `dim_territory` |
| `fact_opportunity_stage_change` | Fact | CRM opportunity stage movement fact (transaction grain). | grain: opportunity_id, change_timestamp | `dim_account`, `dim_employee`, `dim_opportunity`, `dim_opportunity_stage` |
| `fact_pipeline_snapshot_daily` | Fact | Daily snapshot of sales pipeline for trend analysis and forecasting. | grain: opportunity_id, snapshot_date | `dim_account`, `dim_campaign`, `dim_contact`, `dim_customer`, `dim_employee`, `dim_opportunity` ... |
| `fact_quota_attainment` | Table | Quota attainment by quota: won opportunities the owner closed in the quota period, counted for count quotas (a quota type naming logos or deals) and summed otherwise in the quota currency, against the target. |  | `dim_opportunity`, `fact_sales_quota` |
| `fact_quote` | Fact | One row per line of a sales quote, with its status and the order it became. | grain: quote_id, line_number | `dim_account`, `dim_contact`, `dim_currency`, `dim_employee`, `dim_opportunity`, `dim_product` |
| `fact_sales_activity` | Fact | CRM sales activity fact at transaction grain (one row per activity). | grain: activity_id, source_system | `dim_account`, `dim_campaign`, `dim_contact`, `dim_employee`, `dim_opportunity` |
| `fact_sales_quota` | Fact | Sales quotas: the target each seller carries for a period and measure (bookings, revenue, new logos). | grain: owner_id, quota_period_start_date, quota_type | `dim_currency`, `dim_employee`, `dim_territory` |
| `ods_account` | History table | History of the account: every version of each record, kept by the SCD2 materialisation and never rebuilt. |  | `stg_account` |
| `ods_contact` | History table | History of the contact: every version of each record, kept by the SCD2 materialisation and never rebuilt. |  | `stg_contact` |
| `ods_lead` | History table | History of the lead: every version of each record, kept by the SCD2 materialisation. |  | `stg_lead` |
| `ods_opportunity` | History table | History of the opportunity: every version of each record, kept by the SCD2 materialisation and never rebuilt. |  | `stg_opportunity` |
| `ods_territory` | History table | History of the sales territory: every version of each record, kept by the SCD2 materialisation. |  | `stg_territory` |

5 staging views (`stg_*`) read the feeds and give the models above clean, typed input; they are not listed.

## Build and test

From `solutions/dbt_composite`, with the dbt environment active and the Snowflake connection variables set (see operations):

```bash
dbt build --project-dir ../composite_projects/sales_crm --profiles-dir .
```

The whole platform is built in dependency order by `python tools/dbt_pipeline.py deploy`; see [operations](../../dbt_composite/docs/operations.md) for the options and the variables.

## Read more

- [Definitions](../../dbt_composite/docs/definitions.md): what each figure means and what checks it
- [Architecture](../../dbt_composite/docs/architecture.md): how keys, links and history work
- [Glossary](../../dbt_composite/docs/glossary-business.md): business terms
- [Every column of every model in this project](../../dbt_composite/docs/models/sales_crm.md)
- [Data dictionary](../../dbt_composite/docs/dictionary/README.md): types, roles and descriptions as CSV

Generated by `generate_project_docs.py` from `docs/projects.yml` and the models. Edit those, not this file.
