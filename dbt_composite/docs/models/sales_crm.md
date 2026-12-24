# Sales crm models

Last updated: 2026-12-23 · commit 28d0a157d

24 models. Back to the [index](index.md).

### dim_account

CRM Account dimension (SCD2) for B2B customer accounts, prospects, and partners. Links to REFERENCE_DATA.DIM_CUSTOMER via ACCOUNT_ID for unified customer view. Supports account hierarchies and territory management. dbt composite model: Type 2 dimension; key account_key is a hash of the business key (account_id); feed INTEGRATED_DB.SALES_CRM.stg_dim_account.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.SALES_CRM.stg_dim_account` |
| Key | `account_key`, a hash of the business key |
| Business key | `account_id` |
| History table | `ods_account` |
| Durable key | `account_durable_key`, the same for every version |
| Reports reading it | `dt_pipeline_by_territory` |
| Joined from | `dim_contact`, `dim_lead`, `dim_opportunity`, `fact_opportunity_stage_change`, `fact_pipeline_snapshot_daily`, `fact_quote`, `fact_sales_activity` |
| Joins to | `dim_customer`, `dim_employee`, `dim_territory` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `territory_key` | `dim_territory` | territory_id | version in force at event time; domain `sales_crm` |
| `account_owner_key` | `dim_employee` | account_owner_id | version in force at event time; domain `reference_data` |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |
| `parent_account_key` | `dim_account` (durable key) | parent_account_id | parent or manager |

Quality rules (warnings, from `meta.dq`): must be filled: `account_key`, `account_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `account_key` | derived | added by the model |
| `territory_key` | derived | added by the model |
| `account_owner_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `parent_account_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `account_id` | varchar | business key |
| `account_name` | varchar(500) |  |
| `account_type` | varchar(100) |  |
| `parent_account_id` | varchar |  |
| `industry` | varchar(255) |  |
| `sub_industry` | varchar(255) |  |
| `account_tier` | varchar(50) |  |
| `account_segment` | varchar(100) |  |
| `company_size_range` | varchar(50) |  |
| `annual_revenue` | number(18,2) |  |
| `revenue_currency` | varchar(3) |  |
| `number_of_employees` | number(10,0) |  |
| `website` | varchar(500) |  |
| `phone` | varchar(100) |  |
| `fax` | varchar(100) |  |
| `billing_street` | varchar(500) |  |
| `billing_city` | varchar(100) |  |
| `billing_state` | varchar(100) |  |
| `billing_postal_code` | varchar(50) |  |
| `billing_country` | varchar(100) |  |
| `shipping_street` | varchar(500) |  |
| `shipping_city` | varchar(100) |  |
| `shipping_state` | varchar(100) |  |
| `shipping_postal_code` | varchar(50) |  |
| `shipping_country` | varchar(100) |  |
| `account_owner_id` | varchar |  |
| `account_source` | varchar(100) |  |
| `account_rating` | varchar(20) |  |
| `is_active` | boolean |  |
| `is_customer` | boolean |  |
| `is_partner` | boolean |  |
| `customer_since_date` | date |  |
| `last_activity_date` | date |  |
| `total_lifetime_value` | number(18,2) |  |
| `total_open_opportunities` | number(10,0) |  |
| `total_open_pipeline_value` | number(18,2) |  |
| `customer_id` | varchar |  |
| `territory_id` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |
| `account_email` | varchar(255) |  |

</details>

### dim_contact

CRM Contact dimension (SCD2) for B2B contacts within accounts. Links to REFERENCE_DATA.DIM_CUSTOMER via CONTACT_ID for unified customer 360 view. Tracks contact roles, engagement, and reporting relationships. dbt composite model: Type 2 dimension; key contact_key is a hash of the business key (contact_id); feed INTEGRATED_DB.SALES_CRM.stg_dim_contact.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.SALES_CRM.stg_dim_contact` |
| Key | `contact_key`, a hash of the business key |
| Business key | `contact_id` |
| History table | `ods_contact` |
| Durable key | `contact_durable_key`, the same for every version |
| Joined from | `dim_lead`, `dim_opportunity`, `fact_pipeline_snapshot_daily`, `fact_quote`, `fact_sales_activity` |
| Joins to | `dim_account`, `dim_customer`, `dim_employee` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `account_key` | `dim_account` | account_id | version in force at event time; domain `sales_crm` |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |
| `contact_owner_key` | `dim_employee` | contact_owner_id | version in force at event time; domain `reference_data` |
| `reports_to_contact_key` | `dim_contact` (durable key) | reports_to_contact_id | parent or manager |

Quality rules (warnings, from `meta.dq`): must be filled: `contact_key`, `contact_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `contact_key` | derived | added by the model |
| `account_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `contact_owner_key` | derived | added by the model |
| `reports_to_contact_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `contact_id` | varchar | business key |
| `account_id` | varchar |  |
| `customer_id` | varchar |  |
| `reports_to_contact_id` | varchar |  |
| `first_name` | varchar(255) |  |
| `last_name` | varchar(255) |  |
| `full_name` | varchar(500) |  |
| `salutation` | varchar(20) |  |
| `title` | varchar(255) |  |
| `department` | varchar(255) |  |
| `email` | varchar(255) |  |
| `phone` | varchar(100) |  |
| `mobile_phone` | varchar(100) |  |
| `mailing_street` | varchar(500) |  |
| `mailing_city` | varchar(100) |  |
| `mailing_state` | varchar(100) |  |
| `mailing_postal_code` | varchar(50) |  |
| `mailing_country` | varchar(100) |  |
| `contact_role` | varchar(100) |  |
| `seniority_level` | varchar(50) |  |
| `is_primary_contact` | boolean |  |
| `is_decision_maker` | boolean |  |
| `lead_source` | varchar(100) |  |
| `contact_status` | varchar(50) |  |
| `lead_score` | number(5,0) |  |
| `last_activity_date` | date |  |
| `last_email_date` | date |  |
| `last_call_date` | date |  |
| `last_meeting_date` | date |  |
| `email_opt_out` | boolean |  |
| `contact_owner_id` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### dim_lead

Lead dimension: one row per version of each lead, with an unknown member.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.SALES_CRM.stg_dim_lead` |
| Key | `lead_key`, a hash of the business key |
| Business key | `lead_id` |
| History table | `ods_lead` |
| Durable key | `lead_durable_key`, the same for every version |
| Joins to | `dim_account`, `dim_campaign`, `dim_contact`, `dim_employee`, `dim_opportunity` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `owner_key` | `dim_employee` | owner_id | version in force at event time; domain `reference_data` |
| `campaign_key` | `dim_campaign` | campaign_id | version in force at event time; domain `reference_data` |
| `converted_account_key` | `dim_account` | converted_account_id | version in force at event time; domain `sales_crm` |
| `converted_contact_key` | `dim_contact` | converted_contact_id | version in force at event time; domain `sales_crm` |
| `converted_opportunity_key` | `dim_opportunity` | converted_opportunity_id | version in force at event time; domain `sales_crm` |

Quality rules (warnings, from `meta.dq`): must be filled: `lead_key`, `lead_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `lead_key` | derived | added by the model |
| `owner_key` | derived | added by the model |
| `campaign_key` | derived | added by the model |
| `converted_account_key` | derived | added by the model |
| `converted_contact_key` | derived | added by the model |
| `converted_opportunity_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `lead_id` | varchar | business key |
| `first_name` | varchar(100) |  |
| `last_name` | varchar(100) |  |
| `email` | varchar(255) |  |
| `phone` | varchar(50) |  |
| `company_name` | varchar(255) |  |
| `job_title` | varchar(100) |  |
| `industry` | varchar(100) |  |
| `country` | varchar(100) |  |
| `lead_source` | varchar(100) |  |
| `lead_status` | varchar(50) |  |
| `lead_score` | number(9,2) |  |
| `owner_id` | varchar |  |
| `campaign_id` | varchar |  |
| `created_date` | date |  |
| `qualified_date` | date |  |
| `converted_date` | date |  |
| `converted_account_id` | varchar |  |
| `converted_contact_id` | varchar |  |
| `converted_opportunity_id` | varchar |  |
| `disqualified_reason_category` | varchar(100) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### dim_opportunity

CRM Opportunity dimension (SCD2) tracking B2B sales deals through pipeline. Links to MARKETING.DIM_CAMPAIGN for marketing attribution and PRODUCTS.DIM_PRODUCT for product tracking. Stage changes tracked in FACT_OPPORTUNITY_STAGE_CHANGE for pipeline velocity analysis. dbt composite model: Type 2 dimension; key opportunity_key is a hash of the business key (opportunity_id); feed INTEGRATED_DB.SALES_CRM.stg_dim_opportunity.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.SALES_CRM.stg_dim_opportunity` |
| Key | `opportunity_key`, a hash of the business key |
| Business key | `opportunity_id` |
| History table | `ods_opportunity` |
| Durable key | `opportunity_durable_key`, the same for every version |
| Reports reading it | `dt_sales_activity_metrics`, `vw_forecast_snapshot_accuracy`, `vw_revenue_forecast` |
| Joined from | `dim_lead`, `fact_commission`, `fact_opportunity_stage_change`, `fact_pipeline_snapshot_daily`, `fact_quote`, `fact_sales_activity` |
| Joins to | `dim_account`, `dim_campaign`, `dim_contact`, `dim_currency`, `dim_employee`, `dim_opportunity_stage`, `dim_product` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `account_key` | `dim_account` | account_id | version in force at event time; domain `sales_crm` |
| `primary_contact_key` | `dim_contact` | primary_contact_id | version in force at event time; domain `sales_crm` |
| `campaign_key` | `dim_campaign` | campaign_id | version in force at event time; domain `reference_data` |
| `opportunity_stage_key` | `dim_opportunity_stage` | opportunity_stage_id | domain `sales_crm` |
| `owner_key` | `dim_employee` | owner_id | version in force at event time; domain `reference_data` |
| `currency_key` | `dim_currency` | currency_id | version in force at event time; domain `reference_data` |
| `primary_product_key` | `dim_product` | primary_product_id | version in force at event time; domain `products` |

Quality rules (warnings, from `meta.dq`): must be filled: `opportunity_key`, `opportunity_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `opportunity_key` | derived | added by the model |
| `account_key` | derived | added by the model |
| `primary_contact_key` | derived | added by the model |
| `campaign_key` | derived | added by the model |
| `opportunity_stage_key` | derived | added by the model |
| `owner_key` | derived | added by the model |
| `currency_key` | derived | added by the model |
| `primary_product_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `opportunity_id` | varchar | business key |
| `opportunity_name` | varchar(500) |  |
| `account_id` | varchar |  |
| `primary_contact_id` | varchar |  |
| `campaign_id` | varchar |  |
| `opportunity_stage_id` | varchar |  |
| `owner_id` | varchar |  |
| `opportunity_type` | varchar(100) |  |
| `lead_source` | varchar(100) |  |
| `forecast_category` | varchar(50) |  |
| `amount` | number(18,2) |  |
| `currency_code` | varchar(3) |  |
| `currency_id` | varchar |  |
| `amount_reporting_currency` | number(18,2) |  |
| `expected_revenue` | number(18,2) |  |
| `current_stage_name` | varchar(255) |  |
| `probability_pct` | number(5,2) |  |
| `is_closed` | boolean |  |
| `is_won` | boolean |  |
| `created_date` | date |  |
| `close_date` | date |  |
| `closed_date` | date |  |
| `first_meeting_date` | date |  |
| `last_activity_date` | date |  |
| `stage_duration_days` | number(10,0) |  |
| `total_opportunity_age_days` | number(10,0) |  |
| `sales_cycle_days` | number(10,0) |  |
| `primary_competitor` | varchar(255) |  |
| `loss_reason` | varchar(255) |  |
| `loss_description` | string |  |
| `primary_product_id` | varchar |  |
| `product_quantity` | number(18,2) |  |
| `next_step` | string |  |
| `description` | string |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### dim_opportunity_stage

Opportunity stage master dimension defining the sales pipeline stages. Used by DIM_OPPORTUNITY and FACT_OPPORTUNITY_STAGE_CHANGE to track deal progression through the sales funnel. dbt composite model: Type 1 dimension; key opportunity_stage_key is a hash of the business key (stage_id); feed INTEGRATED_DB.SALES_CRM.stg_dim_opportunity_stage.

| | |
| --- | --- |
| Kind | Type 1 dimension (one current row per record, overwritten when the record changes) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.SALES_CRM.stg_dim_opportunity_stage` |
| Key | `opportunity_stage_key`, a hash of the business key |
| Business key | `stage_id` |
| Joined from | `dim_opportunity`, `fact_opportunity_stage_change`, `fact_pipeline_snapshot_daily` |

Quality rules (warnings, from `meta.dq`): must be filled: `opportunity_stage_key`, `stage_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `opportunity_stage_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `stage_id` | varchar | business key |
| `stage_name` | varchar(255) |  |
| `stage_category` | varchar(50) |  |
| `stage_order` | number(3,0) |  |
| `is_closed` | boolean |  |
| `is_won` | boolean |  |
| `is_lost` | boolean |  |
| `default_probability_pct` | number(5,2) |  |
| `forecast_category` | varchar(50) |  |
| `is_active` | boolean |  |
| `description` | string |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### dim_territory

Sales territory dimension: one row per version of each sales territory, with an unknown member.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.SALES_CRM.stg_dim_territory` |
| Key | `territory_key`, a hash of the business key |
| Business key | `territory_id` |
| History table | `ods_territory` |
| Durable key | `territory_durable_key`, the same for every version |
| Reports reading it | `dt_forecast_submissions`, `dt_pipeline_by_territory` |
| Joined from | `dim_account`, `fact_forecast_submission`, `fact_sales_quota` |
| Joins to | `dim_employee` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `owner_key` | `dim_employee` | owner_employee_id | version in force at event time; domain `reference_data` |
| `parent_territory_key` | `dim_territory` (durable key) | parent_territory_id | parent or manager |

Quality rules (warnings, from `meta.dq`): must be filled: `territory_key`, `territory_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `territory_key` | derived | added by the model |
| `owner_key` | derived | added by the model |
| `parent_territory_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `territory_id` | varchar | business key |
| `parent_territory_id` | varchar |  |
| `territory_name` | varchar(255) |  |
| `region` | varchar(100) |  |
| `territory_country_code` | varchar(2) |  |
| `owner_employee_id` | varchar |  |
| `is_active` | boolean |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_commission

One row per commission earned by a seller in a period.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.SALES_CRM.stg_fact_commission` |
| Key | `commission_key`, a hash of the grain |
| Grain | `commission_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_commission_monthly` |
| Joins to | `dim_currency`, `dim_employee`, `dim_opportunity` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `employee_key` | `dim_employee` | employee_id | version in force at event time; domain `reference_data` |
| `opportunity_key` | `dim_opportunity` | opportunity_id | version in force at event time; domain `sales_crm` |
| `currency_key` | `dim_currency` | currency_id | version in force at event time; domain `reference_data` |

Derived columns: `period_start_date_key`, `paid_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `commission_key`, `commission_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `commission_key` | derived | added by the model |
| `employee_key` | derived | added by the model |
| `opportunity_key` | derived | added by the model |
| `currency_key` | derived | added by the model |
| `period_start_date_key` | derived | added by the model |
| `paid_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `commission_id` | varchar | business key |
| `employee_id` | varchar |  |
| `opportunity_id` | varchar |  |
| `currency_id` | varchar |  |
| `period_start_date` | date |  |
| `period_end_date` | date |  |
| `base_amount` | number(18,2) |  |
| `commission_rate` | number(9,6) |  |
| `commission_amount` | number(18,2) |  |
| `commission_status` | varchar(50) |  |
| `paid_date` | date |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_forecast_submission

One row per forecast a seller submitted for a period and category.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.SALES_CRM.stg_fact_forecast_submission` |
| Key | `forecast_submission_key`, a hash of the grain |
| Grain | `submission_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_forecast_submissions` |
| Joins to | `dim_currency`, `dim_employee`, `dim_territory` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `owner_key` | `dim_employee` | owner_id | version in force at event time; domain `reference_data` |
| `territory_key` | `dim_territory` | territory_id | version in force at event time; domain `sales_crm` |
| `currency_key` | `dim_currency` | currency_id | version in force at event time; domain `reference_data` |

Derived columns: `submitted_date_key`, `period_start_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `forecast_submission_key`, `submission_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `forecast_submission_key` | derived | added by the model |
| `owner_key` | derived | added by the model |
| `territory_key` | derived | added by the model |
| `currency_key` | derived | added by the model |
| `submitted_date_key` | derived | added by the model |
| `period_start_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `submission_id` | varchar | business key |
| `owner_id` | varchar |  |
| `territory_id` | varchar |  |
| `currency_id` | varchar |  |
| `submitted_date` | date |  |
| `period_start_date` | date |  |
| `forecast_category` | varchar(50) |  |
| `forecast_amount` | number(18,2) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_opportunity_stage_change

CRM opportunity stage movement fact (transaction grain). Tracks deal progression through sales pipeline for velocity analysis, win/loss rates by stage, and stage conversion metrics. One row per stage change event. dbt composite model: Fact; key stage_change_key is a hash of the grain (opportunity_id, change_timestamp); feed INTEGRATED_DB.SALES_CRM.stg_fact_opportunity_stage_change.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.SALES_CRM.stg_fact_opportunity_stage_change` |
| Key | `stage_change_key`, a hash of the grain |
| Grain | `opportunity_id`, `change_timestamp` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_sales_velocity` |
| Joins to | `dim_account`, `dim_employee`, `dim_opportunity`, `dim_opportunity_stage` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `opportunity_key` | `dim_opportunity` | opportunity_id | version in force at event time; domain `sales_crm` |
| `account_key` | `dim_account` | account_id | version in force at event time; domain `sales_crm` |
| `from_stage_key` | `dim_opportunity_stage` | from_stage_id | domain `sales_crm` |
| `to_stage_key` | `dim_opportunity_stage` | to_stage_id | domain `sales_crm` |
| `owner_key` | `dim_employee` | owner_id | version in force at event time; domain `reference_data` |
| `changed_by_key` | `dim_employee` | changed_by_id | version in force at event time; domain `reference_data` |

Derived columns: `change_date_key`, `change_time_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `stage_change_key`, `opportunity_id`, `change_timestamp`; zero or more: `variance_from_expected_days`, `total_opportunity_age_days`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `stage_change_key` | derived | added by the model |
| `opportunity_key` | derived | added by the model |
| `account_key` | derived | added by the model |
| `from_stage_key` | derived | added by the model |
| `to_stage_key` | derived | added by the model |
| `owner_key` | derived | added by the model |
| `changed_by_key` | derived | added by the model |
| `change_date_key` | derived | added by the model |
| `change_time_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `change_timestamp` | timestamp_ntz | business key |
| `opportunity_id` | varchar | business key |
| `account_id` | varchar |  |
| `from_stage_id` | varchar |  |
| `to_stage_id` | varchar |  |
| `owner_id` | varchar |  |
| `from_stage_name` | varchar(255) |  |
| `to_stage_name` | varchar(255) |  |
| `from_stage_order` | number(3,0) |  |
| `to_stage_order` | number(3,0) |  |
| `is_forward_movement` | boolean |  |
| `is_backward_movement` | boolean |  |
| `opportunity_amount` | number(18,2) |  |
| `opportunity_close_date` | date |  |
| `probability_pct` | number(5,2) |  |
| `from_probability_pct` | number(5,2) |  |
| `to_probability_pct` | number(5,2) |  |
| `probability_change` | number(5,2) |  |
| `from_amount` | number(18,2) |  |
| `to_amount` | number(18,2) |  |
| `amount_change` | number(18,2) |  |
| `days_in_previous_stage` | number(10,0) |  |
| `business_days_in_previous_stage` | number(10,0) |  |
| `expected_days_in_stage` | number(10,2) |  |
| `variance_from_expected_days` | number(10,2) |  |
| `is_first_stage` | boolean |  |
| `is_closed_won` | boolean |  |
| `is_closed_lost` | boolean |  |
| `is_reopened` | boolean |  |
| `change_reason` | varchar(255) |  |
| `changed_by_id` | varchar |  |
| `total_opportunity_age_days` | number(10,0) |  |
| `loaded_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_pipeline_snapshot_daily

Daily snapshot of sales pipeline for trend analysis and forecasting. Tracks opportunity state (amount, stage, owner, dates) on each calendar day. Enables pipeline coverage analysis, win rate trending, and forecast accuracy metrics. Grain: one row per opportunity per day. dbt composite model: Fact; key snapshot_key is a hash of the grain (opportunity_id, snapshot_date); feed INTEGRATED_DB.SALES_CRM.stg_fact_pipeline_snapshot_daily.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.SALES_CRM.stg_fact_pipeline_snapshot_daily` |
| Key | `snapshot_key`, a hash of the grain |
| Grain | `opportunity_id`, `snapshot_date` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_forecast_accuracy`, `dt_pipeline_summary`, `dt_sales_pipeline_snapshot` |
| Joins to | `dim_account`, `dim_campaign`, `dim_contact`, `dim_customer`, `dim_employee`, `dim_opportunity`, `dim_opportunity_stage` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `opportunity_key` | `dim_opportunity` | opportunity_id | version in force at event time; domain `sales_crm` |
| `account_key` | `dim_account` | account_id | version in force at event time; domain `sales_crm` |
| `stage_key` | `dim_opportunity_stage` | stage_id | domain `sales_crm` |
| `owner_key` | `dim_employee` | owner_id | version in force at event time; domain `reference_data` |
| `primary_contact_key` | `dim_contact` | primary_contact_id | version in force at event time; domain `sales_crm` |
| `campaign_key` | `dim_campaign` | campaign_id | version in force at event time; domain `reference_data` |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |

Derived columns: `snapshot_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `snapshot_key`, `opportunity_id`, `snapshot_date`; zero or more: `age_days`, `close_date_change_days`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `snapshot_key` | derived | added by the model |
| `opportunity_key` | derived | added by the model |
| `account_key` | derived | added by the model |
| `stage_key` | derived | added by the model |
| `owner_key` | derived | added by the model |
| `primary_contact_key` | derived | added by the model |
| `campaign_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `snapshot_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `snapshot_date` | date | business key |
| `opportunity_id` | varchar | business key |
| `account_id` | varchar |  |
| `stage_id` | varchar |  |
| `owner_id` | varchar |  |
| `primary_contact_id` | varchar |  |
| `campaign_id` | varchar |  |
| `opportunity_name` | varchar(500) |  |
| `current_stage_name` | varchar(255) |  |
| `current_stage_order` | number(3,0) |  |
| `probability_pct` | number(5,2) |  |
| `amount` | number(18,2) |  |
| `currency_code` | varchar(3) |  |
| `amount_reporting_currency` | number(18,2) |  |
| `weighted_amount` | number(18,2) |  |
| `created_date` | date |  |
| `close_date` | date |  |
| `actual_close_date` | date |  |
| `is_open` | boolean |  |
| `is_closed` | boolean |  |
| `is_won` | boolean |  |
| `is_lost` | boolean |  |
| `age_days` | number(10,0) |  |
| `days_in_current_stage` | number(10,0) |  |
| `days_to_close` | number(10,0) |  |
| `days_overdue` | number(10,0) |  |
| `opportunity_type` | varchar(100) |  |
| `forecast_category` | varchar(50) |  |
| `is_new_this_week` | boolean |  |
| `is_new_this_month` | boolean |  |
| `is_closing_this_week` | boolean |  |
| `is_closing_this_month` | boolean |  |
| `is_closing_this_quarter` | boolean |  |
| `is_stale` | boolean |  |
| `stage_changed_flag` | boolean |  |
| `amount_changed_flag` | boolean |  |
| `owner_changed_flag` | boolean |  |
| `close_date_pushed_flag` | boolean |  |
| `amount_change_from_prior_day` | number(18,2) |  |
| `close_date_change_days` | number(10,0) |  |
| `owner_name` | varchar(500) |  |
| `owner_territory` | varchar(255) |  |
| `customer_id` | varchar |  |
| `loaded_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_quota_attainment

Quota attainment by quota: won opportunities the owner closed in the quota period, counted for count quotas (a quota type naming logos or deals) and summed otherwise in the quota currency, against the target. dbt composite model: table built by its own SQL; key quota_attainment_key is a hash of the grain (owner_id, quota_period_start_date, quota_type); reads fact_sales_quota, dim_opportunity.

| | |
| --- | --- |
| Kind | Table (built by its own SQL, not from one of the three shapes) |
| Materialisation | table |

Quality rules (warnings, from `meta.dq`): must be filled: `quota_attainment_key`, `sales_quota_key`; zero or more: `won_deal_count`.

### fact_quote

One row per line of a sales quote, with its status and the order it became.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.SALES_CRM.stg_fact_quote` |
| Key | `quote_line_key`, a hash of the grain |
| Grain | `quote_id`, `line_number` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_quote_conversion_monthly` |
| Joins to | `dim_account`, `dim_contact`, `dim_currency`, `dim_employee`, `dim_opportunity`, `dim_product` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `account_key` | `dim_account` | account_id | version in force at event time; domain `sales_crm` |
| `contact_key` | `dim_contact` | contact_id | version in force at event time; domain `sales_crm` |
| `opportunity_key` | `dim_opportunity` | opportunity_id | version in force at event time; domain `sales_crm` |
| `product_key` | `dim_product` | product_id | version in force at event time; domain `products` |
| `owner_key` | `dim_employee` | owner_id | version in force at event time; domain `reference_data` |
| `currency_key` | `dim_currency` | currency_id | version in force at event time; domain `reference_data` |

Derived columns: `quote_date_key`, `expiry_date_key`, `accepted_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `quote_line_key`, `quote_id`, `line_number`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `quote_line_key` | derived | added by the model |
| `account_key` | derived | added by the model |
| `contact_key` | derived | added by the model |
| `opportunity_key` | derived | added by the model |
| `product_key` | derived | added by the model |
| `owner_key` | derived | added by the model |
| `currency_key` | derived | added by the model |
| `quote_date_key` | derived | added by the model |
| `expiry_date_key` | derived | added by the model |
| `accepted_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `quote_id` | varchar | business key |
| `line_number` | number(9,0) | business key |
| `account_id` | varchar |  |
| `contact_id` | varchar |  |
| `opportunity_id` | varchar |  |
| `product_id` | varchar |  |
| `owner_id` | varchar |  |
| `currency_id` | varchar |  |
| `quote_date` | date |  |
| `expiry_date` | date |  |
| `quote_status` | varchar(50) |  |
| `accepted_date` | date |  |
| `quantity` | number(18,4) |  |
| `unit_price` | number(18,2) |  |
| `discount_amount` | number(18,2) |  |
| `line_total_amount` | number(18,2) |  |
| `quote_total_amount` | number(18,2) |  |
| `converted_order_id` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_sales_activity

CRM sales activity fact at transaction grain (one row per activity). Tracks calls, emails, meetings, and tasks for sales productivity analysis, engagement tracking, and activity-based pipeline metrics. Links to opportunities, accounts, contacts, and campaigns for attribution. dbt composite model: Fact; key sales_activity_key is a hash of the grain (activity_id, source_system); feed INTEGRATED_DB.SALES_CRM.stg_fact_sales_activity.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.SALES_CRM.stg_fact_sales_activity` |
| Key | `sales_activity_key`, a hash of the grain |
| Grain | `activity_id`, `source_system` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_activity_metrics`, `dt_sales_activity_metrics` |
| Joins to | `dim_account`, `dim_campaign`, `dim_contact`, `dim_employee`, `dim_opportunity` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `opportunity_key` | `dim_opportunity` | opportunity_id | version in force at event time; domain `sales_crm` |
| `account_key` | `dim_account` | account_id | version in force at event time; domain `sales_crm` |
| `contact_key` | `dim_contact` | contact_id | version in force at event time; domain `sales_crm` |
| `owner_key` | `dim_employee` | owner_id | version in force at event time; domain `reference_data` |
| `campaign_key` | `dim_campaign` | campaign_id | version in force at event time; domain `reference_data` |
| `created_by_key` | `dim_employee` | created_by_id | version in force at event time; domain `reference_data` |

Derived columns: `activity_date_key`, `activity_time_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `sales_activity_key`, `activity_id`, `source_system`; zero or more: `call_duration_seconds`, `meeting_duration_minutes`, `attendee_count`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `sales_activity_key` | derived | added by the model |
| `opportunity_key` | derived | added by the model |
| `account_key` | derived | added by the model |
| `contact_key` | derived | added by the model |
| `owner_key` | derived | added by the model |
| `campaign_key` | derived | added by the model |
| `created_by_key` | derived | added by the model |
| `activity_date_key` | derived | added by the model |
| `activity_time_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `activity_id` | varchar | business key |
| `activity_timestamp` | timestamp_ntz |  |
| `completed_timestamp` | timestamp_ntz |  |
| `opportunity_id` | varchar |  |
| `account_id` | varchar |  |
| `contact_id` | varchar |  |
| `owner_id` | varchar |  |
| `campaign_id` | varchar |  |
| `activity_type` | varchar(100) |  |
| `activity_subtype` | varchar(100) |  |
| `activity_category` | varchar(50) |  |
| `subject` | varchar(500) |  |
| `description` | string |  |
| `status` | varchar(50) |  |
| `priority` | varchar(20) |  |
| `call_duration_seconds` | number(10,0) |  |
| `call_result` | varchar(100) |  |
| `call_disposition` | varchar(100) |  |
| `is_inbound_call` | boolean |  |
| `meeting_duration_minutes` | number(10,0) |  |
| `attendee_count` | number(5,0) |  |
| `is_demo` | boolean |  |
| `is_onsite` | boolean |  |
| `is_email_sent` | boolean |  |
| `is_email_opened` | boolean |  |
| `is_email_clicked` | boolean |  |
| `is_email_bounced` | boolean |  |
| `is_task_completed` | boolean |  |
| `days_to_complete` | number(10,0) |  |
| `is_completed` | boolean |  |
| `is_overdue` | boolean |  |
| `due_date` | date |  |
| `is_logged_call` | boolean |  |
| `is_cadence_activity` | boolean |  |
| `cadence_name` | varchar(255) |  |
| `cadence_step` | number(5,0) |  |
| `is_marketing_attributed` | boolean |  |
| `source_campaign_id` | varchar |  |
| `has_notes` | boolean |  |
| `note_length` | number(10,0) |  |
| `next_step` | string |  |
| `follow_up_date` | date |  |
| `created_by_id` | varchar |  |
| `loaded_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) | business key |
| `batch_id` | varchar |  |

</details>

### fact_sales_quota

Sales quotas: the target each seller carries for a period and measure (bookings, revenue, new logos). Feeds quota attainment. dbt composite model: Fact; key sales_quota_key is a hash of the grain (owner_id, quota_period_start_date, quota_type); feed INTEGRATED_DB.SALES_CRM.stg_fact_sales_quota.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.SALES_CRM.stg_fact_sales_quota` |
| Key | `sales_quota_key`, a hash of the grain |
| Grain | `owner_id`, `quota_period_start_date`, `quota_type` |
| Freshness column | `load_timestamp` |
| Joins to | `dim_currency`, `dim_employee`, `dim_territory` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `territory_key` | `dim_territory` | territory_id | version in force at event time; domain `sales_crm` |
| `owner_key` | `dim_employee` | owner_id | version in force at event time; domain `reference_data` |
| `currency_key` | `dim_currency` | currency_code | version in force at event time; domain `reference_data` |

Derived columns: `quota_period_start_date_key`, `quota_period_end_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `sales_quota_key`, `owner_id`, `quota_period_start_date`, `quota_type`; zero or more: `quota_amount`, `quota_count`; `quota_period_start_date` not after `quota_period_end_date`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `sales_quota_key` | derived | added by the model |
| `territory_key` | derived | added by the model |
| `owner_key` | derived | added by the model |
| `currency_key` | derived | added by the model |
| `quota_period_start_date_key` | derived | added by the model |
| `quota_period_end_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `owner_id` | varchar | business key |
| `quota_period_start_date` | date | business key |
| `quota_type` | varchar(50) | business key |
| `quota_period_end_date` | date |  |
| `quota_period_name` | varchar(50) |  |
| `territory_name` | varchar(255) |  |
| `team_name` | varchar(255) |  |
| `quota_amount` | number(18,2) |  |
| `quota_count` | number(9,0) |  |
| `currency_code` | varchar(3) |  |
| `territory_id` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### ods_account

History of the account: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_account.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_account` |

### ods_contact

History of the contact: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_contact.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_contact` |

### ods_lead

History of the lead: every version of each record, kept by the SCD2 materialisation.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_lead` |

### ods_opportunity

History of the opportunity: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_opportunity.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_opportunity` |

### ods_territory

History of the sales territory: every version of each record, kept by the SCD2 materialisation.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_territory` |

### stg_account

Staging view of account: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.SALES_CRM.stg_dim_account` |
| Business key | `account_id` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `account_id` | varchar | business key |
| `account_name` | varchar(500) |  |
| `account_type` | varchar(100) |  |
| `parent_account_id` | varchar |  |
| `industry` | varchar(255) |  |
| `sub_industry` | varchar(255) |  |
| `account_tier` | varchar(50) |  |
| `account_segment` | varchar(100) |  |
| `company_size_range` | varchar(50) |  |
| `annual_revenue` | number(18,2) |  |
| `revenue_currency` | varchar(3) |  |
| `number_of_employees` | number(10,0) |  |
| `website` | varchar(500) |  |
| `phone` | varchar(100) |  |
| `fax` | varchar(100) |  |
| `billing_street` | varchar(500) |  |
| `billing_city` | varchar(100) |  |
| `billing_state` | varchar(100) |  |
| `billing_postal_code` | varchar(50) |  |
| `billing_country` | varchar(100) |  |
| `shipping_street` | varchar(500) |  |
| `shipping_city` | varchar(100) |  |
| `shipping_state` | varchar(100) |  |
| `shipping_postal_code` | varchar(50) |  |
| `shipping_country` | varchar(100) |  |
| `account_owner_id` | varchar |  |
| `account_source` | varchar(100) |  |
| `account_rating` | varchar(20) |  |
| `is_active` | boolean |  |
| `is_customer` | boolean |  |
| `is_partner` | boolean |  |
| `customer_since_date` | date |  |
| `last_activity_date` | date |  |
| `total_lifetime_value` | number(18,2) |  |
| `total_open_opportunities` | number(10,0) |  |
| `total_open_pipeline_value` | number(18,2) |  |
| `customer_id` | varchar |  |
| `territory_id` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |
| `account_email` | varchar(255) |  |

</details>

### stg_contact

Staging view of contact: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.SALES_CRM.stg_dim_contact` |
| Business key | `contact_id` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `contact_id` | varchar | business key |
| `account_id` | varchar |  |
| `customer_id` | varchar |  |
| `reports_to_contact_id` | varchar |  |
| `first_name` | varchar(255) |  |
| `last_name` | varchar(255) |  |
| `full_name` | varchar(500) |  |
| `salutation` | varchar(20) |  |
| `title` | varchar(255) |  |
| `department` | varchar(255) |  |
| `email` | varchar(255) |  |
| `phone` | varchar(100) |  |
| `mobile_phone` | varchar(100) |  |
| `mailing_street` | varchar(500) |  |
| `mailing_city` | varchar(100) |  |
| `mailing_state` | varchar(100) |  |
| `mailing_postal_code` | varchar(50) |  |
| `mailing_country` | varchar(100) |  |
| `contact_role` | varchar(100) |  |
| `seniority_level` | varchar(50) |  |
| `is_primary_contact` | boolean |  |
| `is_decision_maker` | boolean |  |
| `lead_source` | varchar(100) |  |
| `contact_status` | varchar(50) |  |
| `lead_score` | number(5,0) |  |
| `last_activity_date` | date |  |
| `last_email_date` | date |  |
| `last_call_date` | date |  |
| `last_meeting_date` | date |  |
| `email_opt_out` | boolean |  |
| `contact_owner_id` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### stg_lead

Cleaned feed of the lead, with the key and change hash the history table needs.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.SALES_CRM.stg_dim_lead` |
| Business key | `lead_id` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `lead_id` | varchar | business key |
| `first_name` | varchar(100) |  |
| `last_name` | varchar(100) |  |
| `email` | varchar(255) |  |
| `phone` | varchar(50) |  |
| `company_name` | varchar(255) |  |
| `job_title` | varchar(100) |  |
| `industry` | varchar(100) |  |
| `country` | varchar(100) |  |
| `lead_source` | varchar(100) |  |
| `lead_status` | varchar(50) |  |
| `lead_score` | number(9,2) |  |
| `owner_id` | varchar |  |
| `campaign_id` | varchar |  |
| `created_date` | date |  |
| `qualified_date` | date |  |
| `converted_date` | date |  |
| `converted_account_id` | varchar |  |
| `converted_contact_id` | varchar |  |
| `converted_opportunity_id` | varchar |  |
| `disqualified_reason_category` | varchar(100) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### stg_opportunity

Staging view of opportunity: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.SALES_CRM.stg_dim_opportunity` |
| Business key | `opportunity_id` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `opportunity_id` | varchar | business key |
| `opportunity_name` | varchar(500) |  |
| `account_id` | varchar |  |
| `primary_contact_id` | varchar |  |
| `campaign_id` | varchar |  |
| `opportunity_stage_id` | varchar |  |
| `owner_id` | varchar |  |
| `opportunity_type` | varchar(100) |  |
| `lead_source` | varchar(100) |  |
| `forecast_category` | varchar(50) |  |
| `amount` | number(18,2) |  |
| `currency_code` | varchar(3) |  |
| `currency_id` | varchar |  |
| `amount_reporting_currency` | number(18,2) |  |
| `expected_revenue` | number(18,2) |  |
| `current_stage_name` | varchar(255) |  |
| `probability_pct` | number(5,2) |  |
| `is_closed` | boolean |  |
| `is_won` | boolean |  |
| `created_date` | date |  |
| `close_date` | date |  |
| `closed_date` | date |  |
| `first_meeting_date` | date |  |
| `last_activity_date` | date |  |
| `stage_duration_days` | number(10,0) |  |
| `total_opportunity_age_days` | number(10,0) |  |
| `sales_cycle_days` | number(10,0) |  |
| `primary_competitor` | varchar(255) |  |
| `loss_reason` | varchar(255) |  |
| `loss_description` | string |  |
| `primary_product_id` | varchar |  |
| `product_quantity` | number(18,2) |  |
| `next_step` | string |  |
| `description` | string |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### stg_territory

Cleaned feed of the sales territory, with the key and change hash the history table needs.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.SALES_CRM.stg_dim_territory` |
| Business key | `territory_id` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `territory_id` | varchar | business key |
| `parent_territory_id` | varchar |  |
| `territory_name` | varchar(255) |  |
| `region` | varchar(100) |  |
| `territory_country_code` | varchar(2) |  |
| `owner_employee_id` | varchar |  |
| `is_active` | boolean |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>
