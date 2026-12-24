# reference_data

The shared reference data: the calendar and clock, currencies and exchange rates, legal entities, locations, employees, vendors, campaigns, promotions, channels and organisation units. Facts in every other project link to these.

**How it is used.** Foundations for every domain. dim_date, dim_time and dim_currency are used almost everywhere, so a change here needs the whole pipeline rebuilt and tested.

## At a glance

- **Models:** 35 SQL files, 19 with their columns described
- **Build order:** 5 of 31, after the projects it reads
- **Reads from:** nothing outside the feeds
- **Read by:** `customer_service`, `customers`, `email_marketing`, `engineering`, `finance`, `locations`, `marketing`, `orders`, `paid_media`, `payments`, `product_analytics`, `products`, `recruiting`, `reporting`, `risk_compliance`, `sales_crm`, `sectors_contracts`, `sectors_food_service`, `sectors_manufacturing`, `sectors_professional_services`, `shared`, `subscriptions`, `supply_chain`, `sustainability`, `work_management`, `workforce`

## Models

| Model | Kind | What it holds | Key or grain | Reads |
| --- | --- | --- | --- | --- |
| `dim_business_unit` | Type 1 dimension | Business unit hierarchy dimension providing ownership context for reporting across domains. | key: business_unit_id |  |
| `dim_campaign` | Type 2 dimension | CONFORMED DIMENSION: Campaign master for marketing attribution across all channels and platforms. | key: campaign_id | `dim_employee`, `ods_campaign` |
| `dim_channel` | Type 1 dimension | Conformed channel dimension covering ordering, marketing, and METADATA touchpoints. | key: channel_code |  |
| `dim_currency` | Type 2 dimension | CONFORMED DIMENSION: Currency master with historical exchange rates (SCD2). | key: currency_code | `ods_currency` |
| `dim_date` | Table | Conformed Date dimension with calendar and fiscal attributes for time-series analysis. |  |  |
| `dim_device` | Type 1 dimension | Device dimension for digital analytics and cross-channel attribution. | key: device_id |  |
| `dim_employee` | Type 2 dimension | Employee dimension (SCD2) capturing HR and staffing attributes for labour analytics. | key: employee_id | `dim_location`, `dim_org_unit`, `ods_employee` |
| `dim_legal_entity` | Type 2 dimension | Legal entities (companies, subsidiaries, branches and elimination entities) that keep their own books, with their functional currency and place in the group for consolidation. | key: legal_entity_id | `dim_currency`, `ods_legal_entity` |
| `dim_location` | Type 2 dimension | Conformed Location dimension for address, attributes, operating hours, and tier. | key: location_id | `dim_legal_entity`, `ods_location` |
| `dim_org_unit` | Type 2 dimension | Organisation unit dimension: one row per version of each organisation unit, with an unknown member. | key: org_unit_id | `dim_business_unit`, `ods_org_unit` |
| `dim_payment_method` | Type 1 dimension | CONFORMED DIMENSION: Payment method master for transaction analysis. | key: payment_method_id |  |
| `dim_promotion` | Type 2 dimension | Promotion dimension with SCD2 tracking for campaigns, coupons, bundles, and sales incentives. | key: promotion_id | `dim_channel`, `ods_promotion` |
| `dim_source_id` | Type 1 dimension | Every ID another system uses for a standard record (a web shop customer, a payment customer, a help desk user). | key: entity, source_system, source_id_type, source_id |  |
| `dim_time` | Table | Conformed Time-of-day dimension for intraday analysis at minute/second granularity. |  |  |
| `dim_vendor` | Type 2 dimension | Vendor/Supplier dimension with SCD2 tracking for procurement analytics. | key: vendor_id | `ods_vendor` |
| `dim_weather` | Type 1 dimension | Weather dimension keyed to location/date for demand forecasting and staffing analytics. | key: weather_date, location_id | `dim_location` |
| `fact_exchange_rate` | Fact | Exchange rates by day, currency pair and rate type (spot, closing, average, budget). | grain: rate_date, from_currency_code, to_currency_code, rate_type | `dim_currency` |
| `fact_fx_rate_daily` | Table | One exchange rate per day, currency pair and rate type, carried forward over days with no rate and given both ways round. |  | `dim_date`, `fact_exchange_rate` |
| `fact_target` | Fact | One row per target: a measure, a unit of the organisation and a period. | grain: target_id | `dim_currency`, `dim_org_unit` |
| `ods_campaign` | History table | History of the campaign: every version of each record, kept by the SCD2 materialisation and never rebuilt. |  | `stg_campaign` |
| `ods_currency` | History table | History of the currency: every version of each record, kept by the SCD2 materialisation and never rebuilt. |  | `stg_currency` |
| `ods_employee` | History table | History of the employee: every version of each record, kept by the SCD2 materialisation and never rebuilt. |  | `stg_employee` |
| `ods_legal_entity` | History table | History of the legal entity: every version of each record, kept by the SCD2 materialisation and never rebuilt. |  | `stg_legal_entity` |
| `ods_location` | History table | History of the location: every version of each record, kept by the SCD2 materialisation and never rebuilt. |  | `stg_location` |
| `ods_org_unit` | History table | History of the organisation unit: every version of each record, kept by the SCD2 materialisation. |  | `stg_org_unit` |
| `ods_promotion` | History table | History of the promotion: every version of each record, kept by the SCD2 materialisation and never rebuilt. |  | `stg_promotion` |
| `ods_vendor` | History table | History of the vendor: every version of each record, kept by the SCD2 materialisation and never rebuilt. |  | `stg_vendor` |

8 staging views (`stg_*`) read the feeds and give the models above clean, typed input; they are not listed.

## Build and test

From `solutions/dbt_composite`, with the dbt environment active and the Snowflake connection variables set (see operations):

```bash
dbt build --project-dir ../composite_projects/reference_data --profiles-dir .
```

The whole platform is built in dependency order by `python tools/dbt_pipeline.py deploy`; see [operations](../../dbt_composite/docs/operations.md) for the options and the variables.

## Read more

- [Definitions](../../dbt_composite/docs/definitions.md): what each figure means and what checks it
- [Architecture](../../dbt_composite/docs/architecture.md): how keys, links and history work
- [Glossary](../../dbt_composite/docs/glossary-business.md): business terms
- [Every column of every model in this project](../../dbt_composite/docs/models/reference_data.md)
- [Data dictionary](../../dbt_composite/docs/dictionary/README.md): types, roles and descriptions as CSV

Generated by `generate_project_docs.py` from `docs/projects.yml` and the models. Edit those, not this file.
