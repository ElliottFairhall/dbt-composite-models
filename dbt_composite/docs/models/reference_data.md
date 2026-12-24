# Reference data models

Last updated: 2026-12-23 · commit 28d0a157d

35 models. Back to the [index](index.md).

### dim_business_unit

Business unit hierarchy dimension providing ownership context for reporting across domains. dbt composite model: Type 1 dimension; key business_unit_key is a hash of the business key (business_unit_id); feed INTEGRATED_DB.REFERENCE_DATA.stg_dim_business_unit.

| | |
| --- | --- |
| Kind | Type 1 dimension (one current row per record, overwritten when the record changes) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.REFERENCE_DATA.stg_dim_business_unit` |
| Key | `business_unit_key`, a hash of the business key |
| Business key | `business_unit_id` |
| Reports reading it | `vw_business_unit_hierarchy` |
| Joined from | `dim_cost_center`, `dim_org_unit` |

Quality rules (warnings, from `meta.dq`): must be filled: `business_unit_key`, `business_unit_id`; `start_date` not after `end_date`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `business_unit_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `business_unit_id` | varchar | business key |
| `business_unit_name` | varchar(255) |  |
| `business_segment` | varchar(100) |  |
| `parent_business_unit_id` | varchar |  |
| `domain` | varchar(50) |  |
| `region` | varchar(100) |  |
| `owner_name` | varchar(100) |  |
| `owner_email` | varchar(255) |  |
| `start_date` | date |  |
| `end_date` | date |  |
| `is_active` | boolean |  |
| `created_by` | varchar(100) |  |
| `updated_by` | varchar(100) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `batch_id` | varchar |  |

</details>

### dim_campaign

CONFORMED DIMENSION: Campaign master for marketing attribution across all channels and platforms. Used by Marketing (ads, web analytics, email), Sales/CRM (opportunity source), and E-commerce (order attribution). Enables unified campaign ROI analysis and lead-to-cash attribution across domains. dbt composite model: Type 2 dimension; key campaign_key is a hash of the business key (campaign_id); feed INTEGRATED_DB.REFERENCE_DATA.stg_dim_campaign.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.REFERENCE_DATA.stg_dim_campaign` |
| Key | `campaign_key`, a hash of the business key |
| Business key | `campaign_id` |
| History table | `ods_campaign` |
| Durable key | `campaign_durable_key`, the same for every version |
| Reports reading it | `dim_campaign__marketing`, `dt_campaign_engagement_daily`, `dt_channel_spend_revenue`, `dt_customer_marketing_360`, `vw_marketing_channel_scorecard`, `vw_stg_customer_campaigns` |
| Joined from | `dim_ad__marketing`, `dim_ad_set`, `dim_creative`, `dim_lead`, `dim_opportunity`, `fact_abandoned_cart`, `fact_ad_performance_daily__marketing`, `fact_attribution_touchpoint`, `fact_campaign_performance`, `fact_customer_feedback`, `fact_customer_interaction`, `fact_customer_touchpoint`, `fact_digital_interaction`, `fact_email_send`, `fact_event_registration`, `fact_marketing_spend_daily`, `fact_order`, `fact_pipeline_snapshot_daily`, `fact_sales_activity`, `fact_web_event`, `fact_web_session` |
| Joins to | `dim_employee` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `owner_employee_key` | `dim_employee` | owner_employee_id | version in force at event time; domain `reference_data` |

Quality rules (warnings, from `meta.dq`): must be filled: `campaign_key`, `campaign_id`; `start_date` not after `end_date`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `campaign_key` | derived | added by the model |
| `owner_employee_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `campaign_id` | varchar | business key |
| `campaign_name` | varchar(255) |  |
| `campaign_description` | string |  |
| `campaign_type` | varchar(50) |  |
| `campaign_category` | varchar(50) |  |
| `campaign_objective` | varchar(255) |  |
| `start_date` | date |  |
| `end_date` | date |  |
| `is_active` | boolean |  |
| `is_evergreen` | boolean |  |
| `total_budget` | number(18,2) |  |
| `budget_currency` | varchar(3) |  |
| `target_impressions` | number(18,0) |  |
| `target_clicks` | number(18,0) |  |
| `target_conversions` | number(18,0) |  |
| `target_revenue` | number(18,2) |  |
| `utm_campaign` | varchar(255) |  |
| `utm_source` | varchar(255) |  |
| `utm_medium` | varchar(255) |  |
| `tracking_code` | varchar(255) |  |
| `target_audience` | varchar(255) |  |
| `target_geography` | varchar(255) |  |
| `target_age_range` | varchar(50) |  |
| `owner_employee_id` | varchar |  |
| `department` | varchar(100) |  |
| `business_unit` | varchar(100) |  |
| `primary_platform` | varchar(100) |  |
| `platforms` | variant |  |
| `is_high_priority` | boolean |  |
| `campaign_tags` | variant |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### dim_channel

Conformed channel dimension covering ordering, marketing, and METADATA touchpoints. dbt composite model: Type 1 dimension; key channel_key is a hash of the business key (channel_code); feed INTEGRATED_DB.REFERENCE_DATA.stg_dim_channel.

| | |
| --- | --- |
| Kind | Type 1 dimension (one current row per record, overwritten when the record changes) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.REFERENCE_DATA.stg_dim_channel` |
| Key | `channel_key`, a hash of the business key |
| Business key | `channel_code` |
| Joined from | `dim_promotion`, `fact_customer_feedback`, `fact_customer_interaction`, `fact_customer_touchpoint`, `fact_digital_interaction`, `fact_payment` |

Quality rules (warnings, from `meta.dq`): must be filled: `channel_key`, `channel_code`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `channel_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `channel_code` | varchar(30) | business key |
| `channel_name` | varchar(100) |  |
| `channel_group` | varchar(100) |  |
| `description` | string |  |
| `is_active` | boolean |  |
| `created_source_system` | varchar(50) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `created_by` | varchar(100) |  |
| `updated_by` | varchar(100) |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### dim_currency

CONFORMED DIMENSION: Currency master with historical exchange rates (SCD2). Used across Finance (GL, AR, AP), Orders, Payments, Sales/CRM for multi-currency transaction support and accurate revenue reporting. Exchange rates updated daily for financial consolidation and FX gain/loss calculation. dbt composite model: Type 2 dimension; key currency_key is a hash of the business key (currency_code); feed INTEGRATED_DB.REFERENCE_DATA.stg_dim_currency.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.REFERENCE_DATA.stg_dim_currency` |
| Key | `currency_key`, a hash of the business key |
| Business key | `currency_code` |
| History table | `ods_currency` |
| Durable key | `currency_durable_key`, the same for every version |
| Reports reading it | `dt_benefit_cost`, `dt_commission_monthly`, `dt_debt_repayments_monthly`, `dt_equipment_downtime_monthly`, `dt_forecast_submissions`, `dt_headcount_plan_monthly`, `dt_intercompany_monthly`, `dt_lease_commitments_monthly`, `dt_payout_reconciliation`, `dt_price_list_current`, `dt_quote_conversion_monthly`, `dt_revenue_recognition_monthly`, `dt_tax_return_summary` |
| Joined from | `dim_legal_entity`, `dim_opportunity`, `fact_abandoned_cart`, `fact_ap_bill`, `fact_ap_payment`, `fact_ar_invoice`, `fact_ar_receipt`, `fact_asset_depreciation`, `fact_bank_transaction`, `fact_benefit_enrolment`, `fact_commission`, `fact_corporate_spend`, `fact_exchange_rate`, `fact_forecast_submission`, `fact_general_ledger`, `fact_gl_period_balance`, `fact_headcount_plan`, `fact_intercompany`, `fact_inventory_transaction`, `fact_lease_schedule`, `fact_loan_schedule`, `fact_maintenance_job`, `fact_order`, `fact_payment_dispute`, `fact_payment_transaction`, `fact_payout`, `fact_payroll_summary`, `fact_price`, `fact_quote`, `fact_revenue_schedule`, `fact_sales_quota`, `fact_shipment`, `fact_target`, `fact_tax_transaction` |

Quality rules (warnings, from `meta.dq`): must be filled: `currency_key`, `currency_code`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `currency_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `currency_code` | varchar(3) | business key |
| `currency_name` | varchar(100) |  |
| `currency_symbol` | varchar(10) |  |
| `decimal_places` | number(1,0) |  |
| `minor_unit_name` | varchar(50) |  |
| `exchange_rate_to_usd` | number(18,10) |  |
| `exchange_rate_from_usd` | number(18,10) |  |
| `exchange_rate_source` | varchar(100) |  |
| `exchange_rate_date` | date |  |
| `primary_country_code` | varchar(3) |  |
| `primary_country_name` | varchar(100) |  |
| `region` | varchar(100) |  |
| `countries_used` | variant |  |
| `is_active` | boolean |  |
| `is_base_currency` | boolean |  |
| `is_cryptocurrency` | boolean |  |
| `is_freely_convertible` | boolean |  |
| `is_pegged` | boolean |  |
| `pegged_to_currency_code` | varchar(3) |  |
| `symbol_position` | varchar(10) |  |
| `thousands_separator` | varchar(5) |  |
| `decimal_separator` | varchar(5) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### dim_date

Conformed Date dimension with calendar and fiscal attributes for time-series analysis. dbt composite model: table built by its own SQL.

| | |
| --- | --- |
| Kind | Table (built by its own SQL, not from one of the three shapes) |
| Materialisation | table |

Quality rules (warnings, from `meta.dq`): must be filled: `date_key`, `full_date`.

### dim_device

Device dimension for digital analytics and cross-channel attribution. dbt composite model: Type 1 dimension; key device_key is a hash of the business key (device_id); feed INTEGRATED_DB.REFERENCE_DATA.stg_dim_device.

| | |
| --- | --- |
| Kind | Type 1 dimension (one current row per record, overwritten when the record changes) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.REFERENCE_DATA.stg_dim_device` |
| Key | `device_key`, a hash of the business key |
| Business key | `device_id` |
| Reports reading it | `vw_session_customer` |
| Joined from | `fact_attribution_touchpoint`, `fact_customer_interaction`, `fact_customer_touchpoint`, `fact_digital_interaction`, `fact_web_event`, `fact_web_session` |

Quality rules (warnings, from `meta.dq`): must be filled: `device_key`, `device_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `device_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `device_id` | varchar | business key |
| `device_type` | varchar(50) |  |
| `platform` | varchar(50) |  |
| `browser` | varchar(100) |  |
| `app_version` | varchar(50) |  |
| `os_version` | varchar(100) |  |
| `is_shared` | boolean |  |
| `first_seen_timestamp` | timestamp_ntz |  |
| `last_seen_timestamp` | timestamp_ntz |  |
| `created_by` | varchar(100) |  |
| `updated_by` | varchar(100) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### dim_employee

Employee dimension (SCD2) capturing HR and staffing attributes for labour analytics. dbt composite model: Type 2 dimension; key employee_key is a hash of the business key (employee_id); feed INTEGRATED_DB.REFERENCE_DATA.stg_dim_employee.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.REFERENCE_DATA.stg_dim_employee` |
| Key | `employee_key`, a hash of the business key |
| Business key | `employee_id` |
| History table | `ods_employee` |
| Durable key | `employee_durable_key`, the same for every version |
| Reports reading it | `dt_absence_monthly`, `dt_activity_metrics`, `dt_employee_performance`, `dt_payroll_summary_monthly`, `dt_sales_activity_metrics`, `dt_training_completion`, `dt_workforce_metrics_monthly` |
| Joined from | `dim_account`, `dim_accounting_period`, `dim_agent`, `dim_campaign`, `dim_contact`, `dim_contract`, `dim_cost_center`, `dim_engineer`, `dim_fixed_asset`, `dim_lead`, `dim_opportunity`, `dim_project`, `dim_project_risk`, `dim_risk`, `dim_service`, `dim_territory`, `dim_work_item`, `fact_ap_bill`, `fact_ap_payment`, `fact_benefit_enrolment`, `fact_commission`, `fact_contract_obligation`, `fact_control_test`, `fact_corporate_spend`, `fact_employee_change`, `fact_employee_sentiment`, `fact_food_safety_check`, `fact_forecast_submission`, `fact_general_ledger`, `fact_inventory_transaction`, `fact_leave_request`, `fact_opportunity_stage_change`, `fact_order_table_service`, `fact_payroll_summary`, `fact_performance_review`, `fact_pipeline_snapshot_daily`, `fact_project_milestone`, `fact_quality_inspection`, `fact_quote`, `fact_receiving`, `fact_resource_booking`, `fact_safety_incident`, `fact_sales_activity`, `fact_sales_quota`, `fact_shift_labor`, `fact_time_punch`, `fact_timesheet_entry`, `fact_training_progress`, `fact_work_item_status_change`, `fact_work_order` |
| Joins to | `dim_location`, `dim_org_unit` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `org_unit_key` | `dim_org_unit` | org_unit_id | version in force at event time; domain `reference_data` |
| `location_key` | `dim_location` | location_id | version in force at event time; domain `reference_data` |
| `manager_employee_key` | `dim_employee` (durable key) | manager_employee_id | parent or manager |

Quality rules (warnings, from `meta.dq`): must be filled: `employee_key`, `employee_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `employee_key` | derived | added by the model |
| `org_unit_key` | derived | added by the model |
| `location_key` | derived | added by the model |
| `manager_employee_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `employee_id` | varchar | business key |
| `first_name` | varchar(100) |  |
| `last_name` | varchar(100) |  |
| `full_name` | varchar(300) |  |
| `email_address` | varchar(255) |  |
| `phone_number` | varchar(30) |  |
| `hire_date` | date |  |
| `termination_date` | date |  |
| `employment_status` | varchar(50) |  |
| `employee_type` | varchar(50) |  |
| `job_title` | varchar(200) |  |
| `job_family` | varchar(100) |  |
| `department` | varchar(100) |  |
| `location_id` | varchar |  |
| `manager_employee_id` | varchar |  |
| `org_unit_id` | varchar |  |
| `hourly_rate` | number(10,2) |  |
| `annual_salary` | number(12,2) |  |
| `is_union_member` | boolean |  |
| `certifications` | variant |  |
| `shift_preference` | varchar(50) |  |
| `gender` | varchar(20) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### dim_legal_entity

Legal entities (companies, subsidiaries, branches and elimination entities) that keep their own books, with their functional currency and place in the group for consolidation. dbt composite model: Type 2 dimension; key legal_entity_key is a hash of the business key (legal_entity_id); feed INTEGRATED_DB.FINANCE.stg_dim_legal_entity.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.FINANCE.stg_dim_legal_entity` |
| Key | `legal_entity_key`, a hash of the business key |
| Business key | `legal_entity_id` |
| History table | `ods_legal_entity` |
| Durable key | `legal_entity_durable_key`, the same for every version |
| Reports reading it | `dt_ap_payments_monthly`, `dt_ar_collections_monthly`, `dt_balance_sheet_monthly`, `dt_cash_flow_monthly`, `dt_fixed_asset_rollforward`, `dt_gl_budget_variance_monthly`, `dt_intercompany_monthly`, `dt_period_close_status`, `dt_revenue_recognition_monthly`, `dt_tax_return_summary`, `dt_working_capital_monthly`, `vw_cash_forecast`, `vw_finance_forecast_period` |
| Joined from | `dim_accounting_period`, `dim_bank_account`, `dim_contract`, `dim_cost_center`, `dim_fixed_asset`, `dim_lease`, `dim_loan`, `dim_location`, `dim_project`, `fact_ap_bill`, `fact_ap_payment`, `fact_ar_invoice`, `fact_ar_receipt`, `fact_asset_depreciation`, `fact_bank_transaction`, `fact_emission`, `fact_general_ledger`, `fact_gl_period_balance`, `fact_intercompany`, `fact_inventory_transaction`, `fact_order`, `fact_revenue_schedule`, `fact_shipment`, `fact_tax_transaction` |
| Joins to | `dim_currency` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `functional_currency_key` | `dim_currency` | functional_currency_code | version in force at event time; domain `reference_data` |
| `parent_legal_entity_key` | `dim_legal_entity` (durable key) | parent_legal_entity_id | parent or manager |

Quality rules (warnings, from `meta.dq`): must be filled: `legal_entity_key`, `legal_entity_id`; `start_date` not after `end_date`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `legal_entity_key` | derived | added by the model |
| `functional_currency_key` | derived | added by the model |
| `parent_legal_entity_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `legal_entity_id` | varchar | business key |
| `legal_entity_code` | varchar(50) |  |
| `legal_entity_name` | varchar(255) |  |
| `registered_name` | varchar(255) |  |
| `entity_type` | varchar(50) |  |
| `parent_legal_entity_id` | varchar |  |
| `country_code` | varchar(2) |  |
| `functional_currency_code` | varchar(3) |  |
| `consolidation_method` | varchar(50) |  |
| `ownership_pct` | number(7,4) |  |
| `is_elimination_entity` | boolean |  |
| `fiscal_year_start_month` | number(2,0) |  |
| `tax_registration_number` | varchar(100) |  |
| `company_registration_number` | varchar(100) |  |
| `is_active` | boolean |  |
| `start_date` | date |  |
| `end_date` | date |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### dim_location

Conformed Location dimension for address, attributes, operating hours, and tier. dbt composite model: Type 2 dimension; key location_key is a hash of the business key (location_id); feed INTEGRATED_DB.REFERENCE_DATA.stg_dim_location.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.REFERENCE_DATA.stg_dim_location` |
| Key | `location_key`, a hash of the business key |
| Business key | `location_id` |
| History table | `ods_location` |
| Durable key | `location_durable_key`, the same for every version |
| Reports reading it | `dt_budget_vs_actual`, `dt_daily_location_sales`, `dt_emissions_monthly`, `dt_food_safety_monthly`, `dt_inventory_health`, `dt_inventory_status`, `dt_inventory_turnover_weekly`, `dt_inventory_vs_orders`, `dt_labor_cost_daily`, `dt_location_capacity_utilization`, `dt_location_performance`, `dt_location_targets_monthly`, `dt_product_daypart_performance`, `dt_promotion_performance`, `dt_purchase_order_summary`, `dt_receiving_quality_summary`, `dt_reservations_monthly`, `dt_safety_incidents_monthly`, `dt_store_performance_weekly`, `dt_vendor_performance`, `view_supply_chain_risk`, `vw_daypart_scorecard` |
| Joined from | `dim_cost_center`, `dim_employee`, `dim_equipment`, `dim_fixed_asset`, `dim_weather`, `fact_ap_bill`, `fact_ar_invoice`, `fact_budget_daily`, `fact_demand_forecast`, `fact_emission`, `fact_food_safety_check`, `fact_general_ledger`, `fact_inventory`, `fact_inventory_transaction`, `fact_location_target`, `fact_order`, `fact_order_return`, `fact_payment`, `fact_purchase_order`, `fact_quality_inspection`, `fact_receiving`, `fact_safety_incident`, `fact_shift_labor`, `fact_shipment`, `fact_table_reservation`, `fact_time_punch`, `fact_weather`, `fact_work_order` |
| Joins to | `dim_legal_entity` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `legal_entity_key` | `dim_legal_entity` | legal_entity_id | version in force at event time; domain `reference_data` |

Quality rules (warnings, from `meta.dq`): must be filled: `location_key`, `location_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `location_key` | derived | added by the model |
| `legal_entity_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `location_id` | varchar | business key |
| `location_name` | varchar(255) |  |
| `location_type` | varchar(50) |  |
| `capacity` | number(18,2) |  |
| `capacity_unit` | varchar(30) |  |
| `legal_entity_id` | varchar |  |
| `cost_center_id` | varchar |  |
| `brand` | varchar(100) |  |
| `address_line_1` | varchar(255) |  |
| `city` | varchar(100) |  |
| `state_province` | varchar(100) |  |
| `postal_code` | varchar(20) |  |
| `country_code` | varchar(3) |  |
| `latitude` | number(10,7) |  |
| `longitude` | number(10,7) |  |
| `region` | varchar(100) |  |
| `district` | varchar(100) |  |
| `market` | varchar(100) |  |
| `site_manager` | varchar(200) |  |
| `opening_date` | date |  |
| `closing_date` | date |  |
| `is_active` | boolean |  |
| `square_footage` | number(8,0) |  |
| `weekday_open_time` | time |  |
| `weekday_close_time` | time |  |
| `weekend_open_time` | time |  |
| `weekend_close_time` | time |  |
| `location_tier` | varchar(50) |  |
| `annual_revenue_target` | number(15,2) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `attributes` | variant |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### dim_org_unit

Organisation unit dimension: one row per version of each organisation unit, with an unknown member.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.REFERENCE_DATA.stg_dim_org_unit` |
| Key | `org_unit_key`, a hash of the business key |
| Business key | `org_unit_id` |
| History table | `ods_org_unit` |
| Durable key | `org_unit_durable_key`, the same for every version |
| Reports reading it | `dt_headcount_plan_monthly`, `dt_targets_by_org_unit` |
| Joined from | `dim_employee`, `fact_headcount_plan`, `fact_target` |
| Joins to | `dim_business_unit` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `business_unit_key` | `dim_business_unit` | business_unit_id | domain `reference_data` |
| `parent_org_unit_key` | `dim_org_unit` (durable key) | parent_org_unit_id | parent or manager |

Quality rules (warnings, from `meta.dq`): must be filled: `org_unit_key`, `org_unit_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `org_unit_key` | derived | added by the model |
| `business_unit_key` | derived | added by the model |
| `parent_org_unit_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `org_unit_id` | varchar | business key |
| `parent_org_unit_id` | varchar |  |
| `business_unit_id` | varchar |  |
| `org_unit_code` | varchar(50) |  |
| `org_unit_name` | varchar(255) |  |
| `org_unit_type` | varchar(50) |  |
| `cost_center_id` | varchar |  |
| `manager_employee_id` | varchar |  |
| `is_active` | boolean |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### dim_payment_method

CONFORMED DIMENSION: Payment method master for transaction analysis. Used by Payments (FACT_PAYMENT_TRANSACTION) and Orders (FACT_ORDER) for payment method performance, fee optimisation, and fraud analysis. Enables comparison of card networks, digital wallets, and alternative payment methods. dbt composite model: Type 1 dimension; key payment_method_key is a hash of the business key (payment_method_id); feed INTEGRATED_DB.REFERENCE_DATA.stg_dim_payment_method.

| | |
| --- | --- |
| Kind | Type 1 dimension (one current row per record, overwritten when the record changes) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.REFERENCE_DATA.stg_dim_payment_method` |
| Key | `payment_method_key`, a hash of the business key |
| Business key | `payment_method_id` |
| Joined from | `fact_payment_transaction` |

Quality rules (warnings, from `meta.dq`): must be filled: `payment_method_key`, `payment_method_id`; zero or more: `typical_settlement_days`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `payment_method_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `payment_method_id` | varchar | business key |
| `payment_method_name` | varchar(100) |  |
| `payment_type` | varchar(50) |  |
| `payment_category` | varchar(50) |  |
| `payment_sub_type` | varchar(100) |  |
| `card_network` | varchar(50) |  |
| `card_type` | varchar(50) |  |
| `card_issuer_type` | varchar(50) |  |
| `wallet_provider` | varchar(100) |  |
| `wallet_type` | varchar(50) |  |
| `is_digital` | boolean |  |
| `is_contactless` | boolean |  |
| `is_card_present` | boolean |  |
| `requires_3d_secure` | boolean |  |
| `is_instant` | boolean |  |
| `typical_settlement_days` | number(3,0) |  |
| `supports_refunds` | boolean |  |
| `supports_recurring` | boolean |  |
| `supports_partial_payments` | boolean |  |
| `typical_merchant_fee_pct` | number(5,2) |  |
| `typical_fixed_fee_usd` | number(10,2) |  |
| `interchange_rate_pct` | number(5,2) |  |
| `fraud_risk_level` | varchar(20) |  |
| `chargeback_risk_level` | varchar(20) |  |
| `requires_cvv` | boolean |  |
| `requires_avs` | boolean |  |
| `supported_regions` | variant |  |
| `primary_region` | varchar(100) |  |
| `is_global` | boolean |  |
| `is_active` | boolean |  |
| `is_preferred` | boolean |  |
| `activation_date` | date |  |
| `deactivation_date` | date |  |
| `gateway_provider` | varchar(100) |  |
| `gateway_method_code` | varchar(100) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### dim_promotion

Promotion dimension with SCD2 tracking for campaigns, coupons, bundles, and sales incentives. dbt composite model: Type 2 dimension; key promotion_key is a hash of the business key (promotion_id); feed INTEGRATED_DB.MARKETING.stg_dim_promotion.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.MARKETING.stg_dim_promotion` |
| Key | `promotion_key`, a hash of the business key |
| Business key | `promotion_id` |
| History table | `ods_promotion` |
| Durable key | `promotion_durable_key`, the same for every version |
| Joined from | `bridge_order_promotion`, `fact_customer_feedback`, `fact_customer_interaction`, `fact_customer_touchpoint`, `fact_membership_activity` |
| Joins to | `dim_channel` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `channel_key` | `dim_channel` | channel_id | domain `reference_data` |

Quality rules (warnings, from `meta.dq`): must be filled: `promotion_key`, `promotion_id`; `start_date` not after `end_date`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `promotion_key` | derived | added by the model |
| `channel_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `promotion_id` | varchar | business key |
| `promotion_name` | varchar(255) |  |
| `promotion_description` | string |  |
| `promotion_type` | varchar(50) |  |
| `promotion_category` | varchar(50) |  |
| `promotion_subtype` | varchar(50) |  |
| `start_date` | date |  |
| `end_date` | date |  |
| `promotion_status` | varchar(20) |  |
| `stacking_allowed` | boolean |  |
| `max_uses_per_customer` | number(5,0) |  |
| `max_global_uses` | number(12,0) |  |
| `minimum_order_amount` | number(12,2) |  |
| `channel_id` | varchar |  |
| `data_quality_score` | number(5,2) |  |
| `created_by` | varchar(100) |  |
| `updated_by` | varchar(100) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### dim_source_id

Every ID another system uses for a standard record (a web shop customer, a payment customer, a help desk user). Join entity_durable_key to the durable key of the dimension the entity names, in place of a column per vendor. dbt composite model: Type 1 dimension; key source_id_key is a hash of the business key (entity, source_system, source_id_type, source_id); feed INTEGRATED_DB.REFERENCE_DATA.stg_dim_source_id.

| | |
| --- | --- |
| Kind | Type 1 dimension (one current row per record, overwritten when the record changes) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.REFERENCE_DATA.stg_dim_source_id` |
| Key | `source_id_key`, a hash of the business key |
| Business key | `entity`, `source_system`, `source_id_type`, `source_id` |

Quality rules (warnings, from `meta.dq`): must be filled: `source_id_key`, `entity`, `source_system`, `source_id_type`, `source_id`, `entity_id`; not in the future: `first_seen_timestamp`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `source_id_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `entity` | varchar(100) | business key |
| `source_system` | varchar(100) | business key |
| `source_id_type` | varchar(100) | business key |
| `source_id` | varchar | business key |
| `entity_id` | varchar | must be filled |
| `is_primary` | boolean |  |
| `first_seen_timestamp` | timestamp_ntz |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `batch_id` | varchar |  |

</details>

### dim_time

Conformed Time-of-day dimension for intraday analysis at minute/second granularity. dbt composite model: table built by its own SQL.

| | |
| --- | --- |
| Kind | Table (built by its own SQL, not from one of the three shapes) |
| Materialisation | table |

Quality rules (warnings, from `meta.dq`): must be filled: `time_key`, `full_time`.

### dim_vendor

Vendor/Supplier dimension with SCD2 tracking for procurement analytics. dbt composite model: Type 2 dimension; key vendor_key is a hash of the business key (vendor_id); feed INTEGRATED_DB.REFERENCE_DATA.stg_dim_vendor.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.REFERENCE_DATA.stg_dim_vendor` |
| Key | `vendor_key`, a hash of the business key |
| Business key | `vendor_id` |
| History table | `ods_vendor` |
| Durable key | `vendor_durable_key`, the same for every version |
| Reports reading it | `dt_ap_aging_summary`, `dt_po_tracking`, `dt_vendor_scorecard`, `dt_vendor_scorecard_monthly` |
| Joined from | `dim_contract`, `dim_fixed_asset`, `dim_lease`, `fact_ap_bill`, `fact_ap_payment`, `fact_corporate_spend`, `fact_general_ledger`, `fact_inventory_transaction`, `fact_purchase_order`, `fact_quality_inspection`, `fact_vendor_performance_monthly` |

Quality rules (warnings, from `meta.dq`): must be filled: `vendor_key`, `vendor_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `vendor_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `vendor_id` | varchar | business key |
| `vendor_name` | varchar(255) |  |
| `vendor_type` | varchar(50) |  |
| `status` | varchar(30) |  |
| `tax_id` | varchar |  |
| `contact_name` | varchar(200) |  |
| `contact_email` | varchar(255) |  |
| `contact_phone` | varchar(30) |  |
| `address_line_1` | varchar(255) |  |
| `address_line_2` | varchar(255) |  |
| `city` | varchar(100) |  |
| `state_province` | varchar(100) |  |
| `postal_code` | varchar(20) |  |
| `country_code` | varchar(3) |  |
| `payment_terms` | varchar(50) |  |
| `lead_time_days` | number(4,0) |  |
| `min_order_amount` | number(12,2) |  |
| `certifications` | variant |  |
| `preferred_vendor_flag` | boolean |  |
| `risk_rating` | varchar(20) |  |
| `vendor_rating` | number(3,2) |  |
| `spend_category` | varchar(100) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `attributes` | variant |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### dim_weather

Weather dimension keyed to location/date for demand forecasting and staffing analytics. dbt composite model: Type 1 dimension; key weather_key is a hash of the business key (weather_date, location_id); feed INTEGRATED_DB.REFERENCE_DATA.stg_dim_weather.

| | |
| --- | --- |
| Kind | Type 1 dimension (one current row per record, overwritten when the record changes) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.REFERENCE_DATA.stg_dim_weather` |
| Key | `weather_key`, a hash of the business key |
| Business key | `weather_date`, `location_id` |
| Joined from | `fact_weather` |
| Joins to | `dim_location` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `location_key` | `dim_location` | location_id | version in force at event time; domain `reference_data` |

Quality rules (warnings, from `meta.dq`): must be filled: `weather_key`, `weather_date`, `location_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `weather_key` | derived | added by the model |
| `location_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `weather_date` | date | business key |
| `location_id` | varchar | business key |
| `weather_station_id` | varchar |  |
| `weather_source` | varchar(100) |  |
| `temperature_high_f` | number(5,1) |  |
| `temperature_low_f` | number(5,1) |  |
| `precipitation_in` | number(5,2) |  |
| `snowfall_in` | number(5,2) |  |
| `humidity_avg_pct` | number(5,2) |  |
| `wind_speed_avg_mph` | number(5,2) |  |
| `weather_condition` | varchar(100) |  |
| `weather_alert_flag` | boolean |  |
| `alert_description` | varchar(500) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### fact_exchange_rate

Exchange rates by day, currency pair and rate type (spot, closing, average, budget). Reports convert amounts to the reporting currency with it; works with one rate type or several. dbt composite model: Fact; key exchange_rate_key is a hash of the grain (rate_date, from_currency_code, to_currency_code, rate_type); feed INTEGRATED_DB.REFERENCE_DATA.stg_fact_exchange_rate.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.REFERENCE_DATA.stg_fact_exchange_rate` |
| Key | `exchange_rate_key`, a hash of the grain |
| Grain | `rate_date`, `from_currency_code`, `to_currency_code`, `rate_type` |
| Freshness column | `load_timestamp` |
| Joins to | `dim_currency` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `from_currency_key` | `dim_currency` | from_currency_code | version in force at event time; domain `reference_data` |
| `to_currency_key` | `dim_currency` | to_currency_code | version in force at event time; domain `reference_data` |

Derived columns: `rate_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `exchange_rate_key`, `rate_date`, `from_currency_code`, `to_currency_code`, `rate_type`; zero or more: `exchange_rate`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `exchange_rate_key` | derived | added by the model |
| `from_currency_key` | derived | added by the model |
| `to_currency_key` | derived | added by the model |
| `rate_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `rate_date` | date | business key |
| `from_currency_code` | varchar(3) | business key |
| `to_currency_code` | varchar(3) | business key |
| `rate_type` | varchar(50) | business key |
| `exchange_rate` | number(18,10) |  |
| `rate_source` | varchar(100) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### fact_fx_rate_daily

One exchange rate per day, currency pair and rate type, carried forward over days with no rate and given both ways round. dbt composite model: Fact; key fx_rate_key is a hash of the grain (rate_date, from_currency_code, to_currency_code, rate_type).

| | |
| --- | --- |
| Kind | Table (built by its own SQL, not from one of the three shapes) |
| Materialisation | table |

Quality rules (warnings, from `meta.dq`): must be filled: `fx_rate_key`, `rate_date`, `from_currency_code`, `to_currency_code`, `rate_type`.

### fact_target

One row per target: a measure, a unit of the organisation and a period.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.REFERENCE_DATA.stg_fact_target` |
| Key | `target_key`, a hash of the grain |
| Grain | `target_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_targets_by_org_unit` |
| Joins to | `dim_currency`, `dim_org_unit` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `org_unit_key` | `dim_org_unit` | org_unit_id | version in force at event time; domain `reference_data` |
| `currency_key` | `dim_currency` | currency_id | version in force at event time; domain `reference_data` |

Derived columns: `period_start_date_key`, `period_end_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `target_key`, `target_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `target_key` | derived | added by the model |
| `org_unit_key` | derived | added by the model |
| `currency_key` | derived | added by the model |
| `period_start_date_key` | derived | added by the model |
| `period_end_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `target_id` | varchar | business key |
| `measure_name` | varchar(255) |  |
| `measure_category` | varchar(100) |  |
| `org_unit_id` | varchar |  |
| `currency_id` | varchar |  |
| `period_type` | varchar(50) |  |
| `period_start_date` | date |  |
| `period_end_date` | date |  |
| `target_value` | number(18,4) |  |
| `unit_of_measure` | varchar(50) |  |
| `target_direction` | varchar(50) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### ods_campaign

History of the campaign: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_campaign.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_campaign` |

### ods_currency

History of the currency: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_currency.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_currency` |

### ods_employee

History of the employee: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_employee.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_employee` |

### ods_legal_entity

History of the legal entity: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_legal_entity.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_legal_entity` |

### ods_location

History of the location: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_location.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_location` |

### ods_org_unit

History of the organisation unit: every version of each record, kept by the SCD2 materialisation.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_org_unit` |

### ods_promotion

History of the promotion: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_promotion.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_promotion` |

### ods_vendor

History of the vendor: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_vendor.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_vendor` |

### stg_campaign

Staging view of campaign: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.REFERENCE_DATA.stg_dim_campaign` |
| Business key | `campaign_id` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `campaign_id` | varchar | business key |
| `campaign_name` | varchar(255) |  |
| `campaign_description` | string |  |
| `campaign_type` | varchar(50) |  |
| `campaign_category` | varchar(50) |  |
| `campaign_objective` | varchar(255) |  |
| `start_date` | date |  |
| `end_date` | date |  |
| `is_active` | boolean |  |
| `is_evergreen` | boolean |  |
| `total_budget` | number(18,2) |  |
| `budget_currency` | varchar(3) |  |
| `target_impressions` | number(18,0) |  |
| `target_clicks` | number(18,0) |  |
| `target_conversions` | number(18,0) |  |
| `target_revenue` | number(18,2) |  |
| `utm_campaign` | varchar(255) |  |
| `utm_source` | varchar(255) |  |
| `utm_medium` | varchar(255) |  |
| `tracking_code` | varchar(255) |  |
| `target_audience` | varchar(255) |  |
| `target_geography` | varchar(255) |  |
| `target_age_range` | varchar(50) |  |
| `owner_employee_id` | varchar |  |
| `department` | varchar(100) |  |
| `business_unit` | varchar(100) |  |
| `primary_platform` | varchar(100) |  |
| `platforms` | variant |  |
| `is_high_priority` | boolean |  |
| `campaign_tags` | variant |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### stg_currency

Staging view of currency: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.REFERENCE_DATA.stg_dim_currency` |
| Business key | `currency_code` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `currency_code` | varchar(3) | business key |
| `currency_name` | varchar(100) |  |
| `currency_symbol` | varchar(10) |  |
| `decimal_places` | number(1,0) |  |
| `minor_unit_name` | varchar(50) |  |
| `exchange_rate_to_usd` | number(18,10) |  |
| `exchange_rate_from_usd` | number(18,10) |  |
| `exchange_rate_source` | varchar(100) |  |
| `exchange_rate_date` | date |  |
| `primary_country_code` | varchar(3) |  |
| `primary_country_name` | varchar(100) |  |
| `region` | varchar(100) |  |
| `countries_used` | variant |  |
| `is_active` | boolean |  |
| `is_base_currency` | boolean |  |
| `is_cryptocurrency` | boolean |  |
| `is_freely_convertible` | boolean |  |
| `is_pegged` | boolean |  |
| `pegged_to_currency_code` | varchar(3) |  |
| `symbol_position` | varchar(10) |  |
| `thousands_separator` | varchar(5) |  |
| `decimal_separator` | varchar(5) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### stg_employee

Staging view of employee: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.REFERENCE_DATA.stg_dim_employee` |
| Business key | `employee_id` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `employee_id` | varchar | business key |
| `first_name` | varchar(100) |  |
| `last_name` | varchar(100) |  |
| `full_name` | varchar(300) |  |
| `email_address` | varchar(255) |  |
| `phone_number` | varchar(30) |  |
| `hire_date` | date |  |
| `termination_date` | date |  |
| `employment_status` | varchar(50) |  |
| `employee_type` | varchar(50) |  |
| `job_title` | varchar(200) |  |
| `job_family` | varchar(100) |  |
| `department` | varchar(100) |  |
| `location_id` | varchar |  |
| `manager_employee_id` | varchar |  |
| `org_unit_id` | varchar |  |
| `hourly_rate` | number(10,2) |  |
| `annual_salary` | number(12,2) |  |
| `is_union_member` | boolean |  |
| `certifications` | variant |  |
| `shift_preference` | varchar(50) |  |
| `gender` | varchar(20) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### stg_legal_entity

Staging view of legal entity: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.FINANCE.stg_dim_legal_entity` |
| Business key | `legal_entity_id` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `legal_entity_id` | varchar | business key |
| `legal_entity_code` | varchar(50) |  |
| `legal_entity_name` | varchar(255) |  |
| `registered_name` | varchar(255) |  |
| `entity_type` | varchar(50) |  |
| `parent_legal_entity_id` | varchar |  |
| `country_code` | varchar(2) |  |
| `functional_currency_code` | varchar(3) |  |
| `consolidation_method` | varchar(50) |  |
| `ownership_pct` | number(7,4) |  |
| `is_elimination_entity` | boolean |  |
| `fiscal_year_start_month` | number(2,0) |  |
| `tax_registration_number` | varchar(100) |  |
| `company_registration_number` | varchar(100) |  |
| `is_active` | boolean |  |
| `start_date` | date |  |
| `end_date` | date |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### stg_location

Staging view of location: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.REFERENCE_DATA.stg_dim_location` |
| Business key | `location_id` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `location_id` | varchar | business key |
| `location_name` | varchar(255) |  |
| `location_type` | varchar(50) |  |
| `capacity` | number(18,2) |  |
| `capacity_unit` | varchar(30) |  |
| `legal_entity_id` | varchar |  |
| `cost_center_id` | varchar |  |
| `brand` | varchar(100) |  |
| `address_line_1` | varchar(255) |  |
| `city` | varchar(100) |  |
| `state_province` | varchar(100) |  |
| `postal_code` | varchar(20) |  |
| `country_code` | varchar(3) |  |
| `latitude` | number(10,7) |  |
| `longitude` | number(10,7) |  |
| `region` | varchar(100) |  |
| `district` | varchar(100) |  |
| `market` | varchar(100) |  |
| `site_manager` | varchar(200) |  |
| `opening_date` | date |  |
| `closing_date` | date |  |
| `is_active` | boolean |  |
| `square_footage` | number(8,0) |  |
| `weekday_open_time` | time |  |
| `weekday_close_time` | time |  |
| `weekend_open_time` | time |  |
| `weekend_close_time` | time |  |
| `location_tier` | varchar(50) |  |
| `annual_revenue_target` | number(15,2) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `attributes` | variant |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### stg_org_unit

Cleaned feed of the organisation unit, with the key and change hash the history table needs.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.REFERENCE_DATA.stg_dim_org_unit` |
| Business key | `org_unit_id` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `org_unit_id` | varchar | business key |
| `parent_org_unit_id` | varchar |  |
| `business_unit_id` | varchar |  |
| `org_unit_code` | varchar(50) |  |
| `org_unit_name` | varchar(255) |  |
| `org_unit_type` | varchar(50) |  |
| `cost_center_id` | varchar |  |
| `manager_employee_id` | varchar |  |
| `is_active` | boolean |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### stg_promotion

Staging view of promotion: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.MARKETING.stg_dim_promotion` |
| Business key | `promotion_id` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `promotion_id` | varchar | business key |
| `promotion_name` | varchar(255) |  |
| `promotion_description` | string |  |
| `promotion_type` | varchar(50) |  |
| `promotion_category` | varchar(50) |  |
| `promotion_subtype` | varchar(50) |  |
| `start_date` | date |  |
| `end_date` | date |  |
| `promotion_status` | varchar(20) |  |
| `stacking_allowed` | boolean |  |
| `max_uses_per_customer` | number(5,0) |  |
| `max_global_uses` | number(12,0) |  |
| `minimum_order_amount` | number(12,2) |  |
| `channel_id` | varchar |  |
| `data_quality_score` | number(5,2) |  |
| `created_by` | varchar(100) |  |
| `updated_by` | varchar(100) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### stg_vendor

Staging view of vendor: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.REFERENCE_DATA.stg_dim_vendor` |
| Business key | `vendor_id` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `vendor_id` | varchar | business key |
| `vendor_name` | varchar(255) |  |
| `vendor_type` | varchar(50) |  |
| `status` | varchar(30) |  |
| `tax_id` | varchar |  |
| `contact_name` | varchar(200) |  |
| `contact_email` | varchar(255) |  |
| `contact_phone` | varchar(30) |  |
| `address_line_1` | varchar(255) |  |
| `address_line_2` | varchar(255) |  |
| `city` | varchar(100) |  |
| `state_province` | varchar(100) |  |
| `postal_code` | varchar(20) |  |
| `country_code` | varchar(3) |  |
| `payment_terms` | varchar(50) |  |
| `lead_time_days` | number(4,0) |  |
| `min_order_amount` | number(12,2) |  |
| `certifications` | variant |  |
| `preferred_vendor_flag` | boolean |  |
| `risk_rating` | varchar(20) |  |
| `vendor_rating` | number(3,2) |  |
| `spend_category` | varchar(100) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `attributes` | variant |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>
