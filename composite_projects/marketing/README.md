# marketing

Marketing activity and its results: campaigns, ads, audiences, offers, creatives, web sessions and events, touchpoints, attribution, spend, organic performance and event registrations.

**How it is used.** The source for channel performance, attribution and return on spend. Attribution links web sessions to customers and orders inside a window set by a project variable.

## At a glance

- **Models:** 34 SQL files, 22 with their columns described
- **Build order:** 18 of 31, after the projects it reads
- **Reads from:** `customer_service`, `orders`, `products`, `reference_data`, `shared`
- **Read by:** `reporting`

## Models

| Model | Kind | What it holds | Key or grain | Reads |
| --- | --- | --- | --- | --- |
| `dim_ad__marketing` | Type 2 dimension | Individual ad dimension (SCD2) tracking creative content, targeting, and performance. | key: ad_id, platform | `dim_ad_set`, `dim_campaign`, `dim_creative`, `ods_ad_marketing` |
| `dim_ad_account__marketing` | Type 2 dimension | Advertising account dimension (SCD2) for multi-platform digital marketing (Facebook, Google, LinkedIn). | key: ad_account_id, platform | `ods_ad_account_marketing` |
| `dim_ad_set` | Type 2 dimension | Ad set/ad group dimension (SCD2) tracking targeting criteria, budgets, and bid strategies. | key: ad_set_id, platform | `dim_ad_account__marketing`, `dim_campaign`, `ods_ad_set` |
| `dim_audience` | Type 2 dimension | Audience/targeting list dimension (SCD2) for custom audiences, lookalikes, and retargeting segments across advertising platforms. | key: audience_id, platform | `dim_ad_account__marketing`, `ods_audience` |
| `dim_creative` | Type 2 dimension | SCD2 creative asset dimension: one row per version of each creative. | key: creative_id | `dim_campaign`, `ods_creative` |
| `dim_marketing_channel` | Type 1 dimension | Dimension table for marketing channels and platforms. | key: channel_name |  |
| `dim_offer` | Type 2 dimension | Offer/promotion catalog dimension for analysing incentives, eligibility, and stacking rules. | key: offer_id | `ods_offer` |
| `dim_web_event` | Type 1 dimension | Web analytics event definition dimension. | key: event_name, web_property_id |  |
| `dim_web_page` | Type 1 dimension | Website page dimension for web analytics. | key: page_path, web_property_id |  |
| `fact_ad_performance_daily__marketing` | Fact | Daily ad performance fact at ad grain for multi-platform digital advertising (Facebook, Google, LinkedIn). | grain: ad_id, date_key, platform | `dim_ad__marketing`, `dim_ad_account__marketing`, `dim_ad_set`, `dim_campaign` |
| `fact_attribution_touchpoint` | Fact | Multi-touch attribution fact capturing all customer marketing touchpoints across channels (paid ads, email, website, social). | grain: touchpoint_id, source_system | `dim_ad__marketing`, `dim_ad_account__marketing`, `dim_campaign`, `dim_customer`, `dim_device`, `dim_marketing_channel` ... |
| `fact_campaign_performance` | Fact | Event-level marketing performance fact for engagement, attribution, and conversions. | grain: campaign_id, customer_id, date_key, event_timestamp | `dim_campaign`, `dim_customer` |
| `fact_customer_acquisition_monthly` | Table | Customer acquisition by month: marketing spend, customers whose first order fell in the month, first-order value, revenue in the 90 days from the first order, blended cost per new customer (CAC) and 90-day revenue over spend. |  | `fact_marketing_spend_daily`, `fact_order` |
| `fact_customer_feedback` | Fact | Voice-of-customer fact storing survey, review, and social feedback linked to marketing touchpoints. | grain: customer_id, date_key, feedback_source, feedback_type | `dim_campaign`, `dim_channel`, `dim_customer`, `dim_offer`, `dim_promotion`, `fact_customer_interaction` |
| `fact_customer_touchpoint` | Fact | Multi-touch attribution fact capturing sequenced customer exposures and weights across channels. | grain: customer_id, session_id, touchpoint_sequence, date_key | `dim_campaign`, `dim_channel`, `dim_creative`, `dim_customer`, `dim_device`, `dim_offer` ... |
| `fact_digital_interaction` | Fact | Clickstream-level fact capturing digital engagement events across web and app properties. | grain: event_id, session_id | `dim_campaign`, `dim_channel`, `dim_creative`, `dim_customer`, `dim_device`, `dim_offer` |
| `fact_email_send` | Fact | Email marketing fact at message-recipient grain. | grain: message_id, source_system | `dim_campaign`, `dim_customer`, `dim_marketing_channel` |
| `fact_event_registration` | Fact | One row per registration for an event or webinar. | grain: registration_id | `dim_campaign`, `dim_customer` |
| `fact_marketing_spend_daily` | Fact | Fact table for aggregated daily marketing spend and high-level performance metrics. | grain: date_key, channel_id, campaign_id | `dim_campaign`, `dim_marketing_channel` |
| `fact_organic_performance` | Fact | One row per day, platform and page or post of unpaid search or social results. | grain: organic_record_id |  |
| `fact_web_event` | Fact | Raw event-level fact from a web analytics export. | grain: session_id, event_name, event_timestamp | `dim_campaign`, `dim_customer`, `dim_device`, `dim_product`, `dim_web_event`, `dim_web_page` ... |
| `fact_web_session` | Fact | Web analytics session-level fact derived from the event export. | grain: session_id, web_property_id | `dim_campaign`, `dim_customer`, `dim_device`, `dim_marketing_channel`, `dim_web_page` |
| `ods_ad_account_marketing` | History table | History of the ad account marketing: every version of each record, kept by the SCD2 materialisation and never rebuilt. |  | `stg_ad_account_marketing` |
| `ods_ad_marketing` | History table | History of the ad marketing: every version of each record, kept by the SCD2 materialisation and never rebuilt. |  | `stg_ad_marketing` |
| `ods_ad_set` | History table | History of the ad set: every version of each record, kept by the SCD2 materialisation and never rebuilt. |  | `stg_ad_set` |
| `ods_audience` | History table | History of the audience: every version of each record, kept by the SCD2 materialisation and never rebuilt. |  | `stg_audience` |
| `ods_creative` | History table | History of the creative: every version of each record, kept by the SCD2 materialisation and never rebuilt. |  | `stg_creative` |
| `ods_offer` | History table | History of the offer: every version of each record, kept by the SCD2 materialisation and never rebuilt. |  | `stg_offer` |

6 staging views (`stg_*`) read the feeds and give the models above clean, typed input; they are not listed.

## Build and test

From `solutions/dbt_composite`, with the dbt environment active and the Snowflake connection variables set (see operations):

```bash
dbt build --project-dir ../composite_projects/marketing --profiles-dir .
```

The whole platform is built in dependency order by `python tools/dbt_pipeline.py deploy`; see [operations](../../dbt_composite/docs/operations.md) for the options and the variables.

## Read more

- [Definitions](../../dbt_composite/docs/definitions.md): what each figure means and what checks it
- [Architecture](../../dbt_composite/docs/architecture.md): how keys, links and history work
- [Glossary](../../dbt_composite/docs/glossary-business.md): business terms
- [Every column of every model in this project](../../dbt_composite/docs/models/marketing.md)
- [Data dictionary](../../dbt_composite/docs/dictionary/README.md): types, roles and descriptions as CSV

Generated by `generate_project_docs.py` from `docs/projects.yml` and the models. Edit those, not this file.
