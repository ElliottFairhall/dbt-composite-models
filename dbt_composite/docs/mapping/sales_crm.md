# Sales crm source-to-target mapping

Last updated: 2026-12-23 · commit 879f6d199

Each column of each model, where it comes from and how it is built. Back to the [mapping index](README.md).

## dim_account

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `account_key` | varchar | derived | md5 of the version's row key and its valid_from. | ACCOUNT_KEY | was a number; now a text hash |
| `account_durable_key` | varchar | derived | md5 of the business key (account_id). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. | IS_CURRENT | same |
| `effective_from_date` | date | derived | Date of valid_from. | EFFECTIVE_FROM_DATE | same |
| `effective_to_date` | date | derived | Day before valid_to; null while current. | EFFECTIVE_TO_DATE | same |
| `md5_hash` | varchar | derived | The history table's hash_diff. | MD5_HASH | type was varchar(32) |
| `territory_key` | varchar | derived | Hash of feed territory_id finds the `dim_territory` current version; -1 when it has not arrived. |  | new |
| `account_owner_key` | varchar | derived | Hash of feed account_owner_id finds the `dim_employee` current version; -1 when it has not arrived. | ACCOUNT_OWNER_KEY | was a number; now a text hash |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` current version; -1 when it has not arrived. | CUSTOMER_KEY | was a number; now a text hash |
| `parent_account_key` | varchar | derived | Hash of feed parent_account_id gives the parent's durable key. | PARENT_ACCOUNT_KEY | was a number; now a text hash |
| `load_timestamp` | timestamp_ntz | stg_dim_account.load_timestamp | Passed through from the version's history row. | LOAD_TIMESTAMP | same |
| `is_deleted` | boolean | stg_dim_account.is_deleted | Passed through from the version's history row. |  | new |
| `account_id` | varchar | stg_dim_account.account_id | Passed through from the version's history row. | ACCOUNT_ID | type was varchar(255) |
| `account_name` | varchar(500) | stg_dim_account.account_name | Passed through from the version's history row. | ACCOUNT_NAME | same |
| `account_type` | varchar(100) | stg_dim_account.account_type | Passed through from the version's history row. | ACCOUNT_TYPE | same |
| `parent_account_id` | varchar | stg_dim_account.parent_account_id | Passed through from the version's history row. |  | new |
| `industry` | varchar(255) | stg_dim_account.industry | Passed through from the version's history row. | INDUSTRY | same |
| `sub_industry` | varchar(255) | stg_dim_account.sub_industry | Passed through from the version's history row. | SUB_INDUSTRY | same |
| `account_tier` | varchar(50) | stg_dim_account.account_tier | Passed through from the version's history row. | ACCOUNT_TIER | same |
| `account_segment` | varchar(100) | stg_dim_account.account_segment | Passed through from the version's history row. | ACCOUNT_SEGMENT | same |
| `company_size_range` | varchar(50) | stg_dim_account.company_size_range | Passed through from the version's history row. | COMPANY_SIZE_RANGE | same |
| `annual_revenue` | number(18,2) | stg_dim_account.annual_revenue | Passed through from the version's history row. | ANNUAL_REVENUE | same |
| `revenue_currency` | varchar(3) | stg_dim_account.revenue_currency | Passed through from the version's history row. | REVENUE_CURRENCY | same |
| `number_of_employees` | number(10,0) | stg_dim_account.number_of_employees | Passed through from the version's history row. | NUMBER_OF_EMPLOYEES | same |
| `website` | varchar(500) | stg_dim_account.website | Passed through from the version's history row. | WEBSITE | same |
| `phone` | varchar(100) | stg_dim_account.phone | Passed through from the version's history row. | PHONE | same |
| `fax` | varchar(100) | stg_dim_account.fax | Passed through from the version's history row. | FAX | same |
| `billing_street` | varchar(500) | stg_dim_account.billing_street | Passed through from the version's history row. | BILLING_STREET | same |
| `billing_city` | varchar(100) | stg_dim_account.billing_city | Passed through from the version's history row. | BILLING_CITY | same |
| `billing_state` | varchar(100) | stg_dim_account.billing_state | Passed through from the version's history row. | BILLING_STATE | same |
| `billing_postal_code` | varchar(50) | stg_dim_account.billing_postal_code | Passed through from the version's history row. | BILLING_POSTAL_CODE | same |
| `billing_country` | varchar(100) | stg_dim_account.billing_country | Passed through from the version's history row. | BILLING_COUNTRY | same |
| `shipping_street` | varchar(500) | stg_dim_account.shipping_street | Passed through from the version's history row. | SHIPPING_STREET | same |
| `shipping_city` | varchar(100) | stg_dim_account.shipping_city | Passed through from the version's history row. | SHIPPING_CITY | same |
| `shipping_state` | varchar(100) | stg_dim_account.shipping_state | Passed through from the version's history row. | SHIPPING_STATE | same |
| `shipping_postal_code` | varchar(50) | stg_dim_account.shipping_postal_code | Passed through from the version's history row. | SHIPPING_POSTAL_CODE | same |
| `shipping_country` | varchar(100) | stg_dim_account.shipping_country | Passed through from the version's history row. | SHIPPING_COUNTRY | same |
| `account_owner_id` | varchar | stg_dim_account.account_owner_id | Passed through from the version's history row. |  | new |
| `account_source` | varchar(100) | stg_dim_account.account_source | Passed through from the version's history row. | ACCOUNT_SOURCE | same |
| `account_rating` | varchar(20) | stg_dim_account.account_rating | Passed through from the version's history row. | ACCOUNT_RATING | same |
| `is_active` | boolean | stg_dim_account.is_active | Passed through from the version's history row. | IS_ACTIVE | same |
| `is_customer` | boolean | stg_dim_account.is_customer | Passed through from the version's history row. | IS_CUSTOMER | same |
| `is_partner` | boolean | stg_dim_account.is_partner | Passed through from the version's history row. | IS_PARTNER | same |
| `customer_since_date` | date | stg_dim_account.customer_since_date | Passed through from the version's history row. | CUSTOMER_SINCE_DATE | same |
| `last_activity_date` | date | stg_dim_account.last_activity_date | Passed through from the version's history row. | LAST_ACTIVITY_DATE | same |
| `total_lifetime_value` | number(18,2) | stg_dim_account.total_lifetime_value | Passed through from the version's history row. | TOTAL_LIFETIME_VALUE | same |
| `total_open_opportunities` | number(10,0) | stg_dim_account.total_open_opportunities | Passed through from the version's history row. | TOTAL_OPEN_OPPORTUNITIES | same |
| `total_open_pipeline_value` | number(18,2) | stg_dim_account.total_open_pipeline_value | Passed through from the version's history row. | TOTAL_OPEN_PIPELINE_VALUE | same |
| `customer_id` | varchar | stg_dim_account.customer_id | Passed through from the version's history row. |  | new |
| `territory_id` | varchar | stg_dim_account.territory_id | Passed through from the version's history row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_dim_account.record_created_timestamp | Passed through from the version's history row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_account.record_updated_timestamp | Passed through from the version's history row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(50) | stg_dim_account.source_system | Passed through from the version's history row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_dim_account.batch_id | Passed through from the version's history row. | BATCH_ID | type was number(38,0) |
| `account_email` | varchar(255) | stg_dim_account.account_email | Passed through from the version's history row. | ACCOUNT_EMAIL | same |

## dim_contact

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `contact_key` | varchar | derived | md5 of the version's row key and its valid_from. | CONTACT_KEY | was a number; now a text hash |
| `contact_durable_key` | varchar | derived | md5 of the business key (contact_id). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. | IS_CURRENT | same |
| `effective_from_date` | date | derived | Date of valid_from. | EFFECTIVE_FROM_DATE | same |
| `effective_to_date` | date | derived | Day before valid_to; null while current. | EFFECTIVE_TO_DATE | same |
| `md5_hash` | varchar | derived | The history table's hash_diff. | MD5_HASH | type was varchar(32) |
| `account_key` | varchar | derived | Hash of feed account_id finds the `dim_account` current version; -1 when it has not arrived. | ACCOUNT_KEY | was a number; now a text hash |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` current version; -1 when it has not arrived. | CUSTOMER_KEY | was a number; now a text hash |
| `contact_owner_key` | varchar | derived | Hash of feed contact_owner_id finds the `dim_employee` current version; -1 when it has not arrived. | CONTACT_OWNER_KEY | was a number; now a text hash |
| `reports_to_contact_key` | varchar | derived | Hash of feed reports_to_contact_id gives the parent's durable key. | REPORTS_TO_CONTACT_KEY | was a number; now a text hash |
| `load_timestamp` | timestamp_ntz | stg_dim_contact.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_contact.is_deleted | Passed through from the version's history row. |  | new |
| `contact_id` | varchar | stg_dim_contact.contact_id | Passed through from the version's history row. | CONTACT_ID | type was varchar(255) |
| `account_id` | varchar | stg_dim_contact.account_id | Passed through from the version's history row. |  | new |
| `customer_id` | varchar | stg_dim_contact.customer_id | Passed through from the version's history row. |  | new |
| `reports_to_contact_id` | varchar | stg_dim_contact.reports_to_contact_id | Passed through from the version's history row. |  | new |
| `first_name` | varchar(255) | stg_dim_contact.first_name | Passed through from the version's history row. | FIRST_NAME | same |
| `last_name` | varchar(255) | stg_dim_contact.last_name | Passed through from the version's history row. | LAST_NAME | same |
| `full_name` | varchar(500) | stg_dim_contact.full_name | Passed through from the version's history row. | FULL_NAME | same |
| `salutation` | varchar(20) | stg_dim_contact.salutation | Passed through from the version's history row. | SALUTATION | same |
| `title` | varchar(255) | stg_dim_contact.title | Passed through from the version's history row. | TITLE | same |
| `department` | varchar(255) | stg_dim_contact.department | Passed through from the version's history row. | DEPARTMENT | same |
| `email` | varchar(255) | stg_dim_contact.email | Passed through from the version's history row. | EMAIL | same |
| `phone` | varchar(100) | stg_dim_contact.phone | Passed through from the version's history row. | PHONE | same |
| `mobile_phone` | varchar(100) | stg_dim_contact.mobile_phone | Passed through from the version's history row. | MOBILE_PHONE | same |
| `mailing_street` | varchar(500) | stg_dim_contact.mailing_street | Passed through from the version's history row. | MAILING_STREET | same |
| `mailing_city` | varchar(100) | stg_dim_contact.mailing_city | Passed through from the version's history row. | MAILING_CITY | same |
| `mailing_state` | varchar(100) | stg_dim_contact.mailing_state | Passed through from the version's history row. | MAILING_STATE | same |
| `mailing_postal_code` | varchar(50) | stg_dim_contact.mailing_postal_code | Passed through from the version's history row. | MAILING_POSTAL_CODE | same |
| `mailing_country` | varchar(100) | stg_dim_contact.mailing_country | Passed through from the version's history row. | MAILING_COUNTRY | same |
| `contact_role` | varchar(100) | stg_dim_contact.contact_role | Passed through from the version's history row. | CONTACT_ROLE | same |
| `seniority_level` | varchar(50) | stg_dim_contact.seniority_level | Passed through from the version's history row. | SENIORITY_LEVEL | same |
| `is_primary_contact` | boolean | stg_dim_contact.is_primary_contact | Passed through from the version's history row. | IS_PRIMARY_CONTACT | same |
| `is_decision_maker` | boolean | stg_dim_contact.is_decision_maker | Passed through from the version's history row. | IS_DECISION_MAKER | same |
| `lead_source` | varchar(100) | stg_dim_contact.lead_source | Passed through from the version's history row. | LEAD_SOURCE | same |
| `contact_status` | varchar(50) | stg_dim_contact.contact_status | Passed through from the version's history row. | CONTACT_STATUS | same |
| `lead_score` | number(5,0) | stg_dim_contact.lead_score | Passed through from the version's history row. | LEAD_SCORE | same |
| `last_activity_date` | date | stg_dim_contact.last_activity_date | Passed through from the version's history row. | LAST_ACTIVITY_DATE | same |
| `last_email_date` | date | stg_dim_contact.last_email_date | Passed through from the version's history row. | LAST_EMAIL_DATE | same |
| `last_call_date` | date | stg_dim_contact.last_call_date | Passed through from the version's history row. | LAST_CALL_DATE | same |
| `last_meeting_date` | date | stg_dim_contact.last_meeting_date | Passed through from the version's history row. | LAST_MEETING_DATE | same |
| `email_opt_out` | boolean | stg_dim_contact.email_opt_out | Passed through from the version's history row. | EMAIL_OPT_OUT | same |
| `contact_owner_id` | varchar | stg_dim_contact.contact_owner_id | Passed through from the version's history row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_dim_contact.record_created_timestamp | Passed through from the version's history row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_contact.record_updated_timestamp | Passed through from the version's history row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(50) | stg_dim_contact.source_system | Passed through from the version's history row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_dim_contact.batch_id | Passed through from the version's history row. | BATCH_ID | type was number(38,0) |

## dim_lead

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `lead_key` | varchar | derived | md5 of the version's row key and its valid_from. |  | new |
| `lead_durable_key` | varchar | derived | md5 of the business key (lead_id). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. |  | new |
| `effective_from_date` | date | derived | Date of valid_from. |  | new |
| `effective_to_date` | date | derived | Day before valid_to; null while current. |  | new |
| `md5_hash` | varchar | derived | The history table's hash_diff. |  | new |
| `owner_key` | varchar | derived | Hash of feed owner_id finds the `dim_employee` current version; -1 when it has not arrived. |  | new |
| `campaign_key` | varchar | derived | Hash of feed campaign_id finds the `dim_campaign` current version; -1 when it has not arrived. |  | new |
| `converted_account_key` | varchar | derived | Hash of feed converted_account_id finds the `dim_account` current version; -1 when it has not arrived. |  | new |
| `converted_contact_key` | varchar | derived | Hash of feed converted_contact_id finds the `dim_contact` current version; -1 when it has not arrived. |  | new |
| `converted_opportunity_key` | varchar | derived | Hash of feed converted_opportunity_id finds the `dim_opportunity` current version; -1 when it has not arrived. |  | new |
| `load_timestamp` | timestamp_ntz | stg_dim_lead.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_lead.is_deleted | Passed through from the version's history row. |  | new |
| `lead_id` | varchar | stg_dim_lead.lead_id | Passed through from the version's history row. |  | new |
| `first_name` | varchar(100) | stg_dim_lead.first_name | Passed through from the version's history row. |  | new |
| `last_name` | varchar(100) | stg_dim_lead.last_name | Passed through from the version's history row. |  | new |
| `email` | varchar(255) | stg_dim_lead.email | Passed through from the version's history row. |  | new |
| `phone` | varchar(50) | stg_dim_lead.phone | Passed through from the version's history row. |  | new |
| `company_name` | varchar(255) | stg_dim_lead.company_name | Passed through from the version's history row. |  | new |
| `job_title` | varchar(100) | stg_dim_lead.job_title | Passed through from the version's history row. |  | new |
| `industry` | varchar(100) | stg_dim_lead.industry | Passed through from the version's history row. |  | new |
| `country` | varchar(100) | stg_dim_lead.country | Passed through from the version's history row. |  | new |
| `lead_source` | varchar(100) | stg_dim_lead.lead_source | Passed through from the version's history row. |  | new |
| `lead_status` | varchar(50) | stg_dim_lead.lead_status | Passed through from the version's history row. |  | new |
| `lead_score` | number(9,2) | stg_dim_lead.lead_score | Passed through from the version's history row. |  | new |
| `owner_id` | varchar | stg_dim_lead.owner_id | Passed through from the version's history row. |  | new |
| `campaign_id` | varchar | stg_dim_lead.campaign_id | Passed through from the version's history row. |  | new |
| `created_date` | date | stg_dim_lead.created_date | Passed through from the version's history row. |  | new |
| `qualified_date` | date | stg_dim_lead.qualified_date | Passed through from the version's history row. |  | new |
| `converted_date` | date | stg_dim_lead.converted_date | Passed through from the version's history row. |  | new |
| `converted_account_id` | varchar | stg_dim_lead.converted_account_id | Passed through from the version's history row. |  | new |
| `converted_contact_id` | varchar | stg_dim_lead.converted_contact_id | Passed through from the version's history row. |  | new |
| `converted_opportunity_id` | varchar | stg_dim_lead.converted_opportunity_id | Passed through from the version's history row. |  | new |
| `disqualified_reason_category` | varchar(100) | stg_dim_lead.disqualified_reason_category | Passed through from the version's history row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_dim_lead.record_created_timestamp | Passed through from the version's history row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_lead.record_updated_timestamp | Passed through from the version's history row. |  | staging only |
| `source_system` | varchar(50) | stg_dim_lead.source_system | Passed through from the version's history row. |  | staging only |
| `batch_id` | varchar | stg_dim_lead.batch_id | Passed through from the version's history row. |  | staging only |

## dim_opportunity

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `opportunity_key` | varchar | derived | md5 of the version's row key and its valid_from. | OPPORTUNITY_KEY | was a number; now a text hash |
| `opportunity_durable_key` | varchar | derived | md5 of the business key (opportunity_id). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. | IS_CURRENT | same |
| `effective_from_date` | date | derived | Date of valid_from. | EFFECTIVE_FROM_DATE | same |
| `effective_to_date` | date | derived | Day before valid_to; null while current. | EFFECTIVE_TO_DATE | same |
| `md5_hash` | varchar | derived | The history table's hash_diff. | MD5_HASH | type was varchar(32) |
| `account_key` | varchar | derived | Hash of feed account_id finds the `dim_account` current version; -1 when it has not arrived. | ACCOUNT_KEY | was a number; now a text hash |
| `primary_contact_key` | varchar | derived | Hash of feed primary_contact_id finds the `dim_contact` current version; -1 when it has not arrived. | PRIMARY_CONTACT_KEY | was a number; now a text hash |
| `campaign_key` | varchar | derived | Hash of feed campaign_id finds the `dim_campaign` current version; -1 when it has not arrived. | CAMPAIGN_KEY | was a number; now a text hash |
| `opportunity_stage_key` | varchar | derived | Hash of feed opportunity_stage_id matches `dim_opportunity_stage.opportunity_stage_key`; -1 when it has not arrived. | OPPORTUNITY_STAGE_KEY | was a number; now a text hash |
| `owner_key` | varchar | derived | Hash of feed owner_id finds the `dim_employee` current version; -1 when it has not arrived. | OWNER_KEY | was a number; now a text hash |
| `currency_key` | varchar | derived | Hash of feed currency_id finds the `dim_currency` current version; -1 when it has not arrived. | CURRENCY_KEY | was a number; now a text hash |
| `primary_product_key` | varchar | derived | Hash of feed primary_product_id finds the `dim_product` current version; -1 when it has not arrived. | PRIMARY_PRODUCT_KEY | was a number; now a text hash |
| `load_timestamp` | timestamp_ntz | stg_dim_opportunity.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_opportunity.is_deleted | Passed through from the version's history row. |  | new |
| `opportunity_id` | varchar | stg_dim_opportunity.opportunity_id | Passed through from the version's history row. | OPPORTUNITY_ID | type was varchar(255) |
| `opportunity_name` | varchar(500) | stg_dim_opportunity.opportunity_name | Passed through from the version's history row. | OPPORTUNITY_NAME | same |
| `account_id` | varchar | stg_dim_opportunity.account_id | Passed through from the version's history row. |  | new |
| `primary_contact_id` | varchar | stg_dim_opportunity.primary_contact_id | Passed through from the version's history row. |  | new |
| `campaign_id` | varchar | stg_dim_opportunity.campaign_id | Passed through from the version's history row. |  | new |
| `opportunity_stage_id` | varchar | stg_dim_opportunity.opportunity_stage_id | Passed through from the version's history row. |  | new |
| `owner_id` | varchar | stg_dim_opportunity.owner_id | Passed through from the version's history row. |  | new |
| `opportunity_type` | varchar(100) | stg_dim_opportunity.opportunity_type | Passed through from the version's history row. | OPPORTUNITY_TYPE | same |
| `lead_source` | varchar(100) | stg_dim_opportunity.lead_source | Passed through from the version's history row. | LEAD_SOURCE | same |
| `forecast_category` | varchar(50) | stg_dim_opportunity.forecast_category | Passed through from the version's history row. | FORECAST_CATEGORY | same |
| `amount` | number(18,2) | stg_dim_opportunity.amount | Passed through from the version's history row. | AMOUNT | same |
| `currency_code` | varchar(3) | stg_dim_opportunity.currency_code | Passed through from the version's history row. | CURRENCY_CODE | same |
| `currency_id` | varchar | stg_dim_opportunity.currency_id | Passed through from the version's history row. |  | new |
| `amount_reporting_currency` | number(18,2) | stg_dim_opportunity.amount_reporting_currency | Passed through from the version's history row. |  | new |
| `expected_revenue` | number(18,2) | stg_dim_opportunity.expected_revenue | Passed through from the version's history row. | EXPECTED_REVENUE | same |
| `current_stage_name` | varchar(255) | stg_dim_opportunity.current_stage_name | Passed through from the version's history row. | CURRENT_STAGE_NAME | same |
| `probability_pct` | number(5,2) | stg_dim_opportunity.probability_pct | Passed through from the version's history row. | PROBABILITY_PCT | same |
| `is_closed` | boolean | stg_dim_opportunity.is_closed | Passed through from the version's history row. | IS_CLOSED | same |
| `is_won` | boolean | stg_dim_opportunity.is_won | Passed through from the version's history row. | IS_WON | same |
| `created_date` | date | stg_dim_opportunity.created_date | Passed through from the version's history row. | CREATED_DATE | same |
| `close_date` | date | stg_dim_opportunity.close_date | Passed through from the version's history row. | CLOSE_DATE | same |
| `closed_date` | date | stg_dim_opportunity.closed_date | Passed through from the version's history row. | CLOSED_DATE | same |
| `first_meeting_date` | date | stg_dim_opportunity.first_meeting_date | Passed through from the version's history row. | FIRST_MEETING_DATE | same |
| `last_activity_date` | date | stg_dim_opportunity.last_activity_date | Passed through from the version's history row. | LAST_ACTIVITY_DATE | same |
| `stage_duration_days` | number(10,0) | stg_dim_opportunity.stage_duration_days | Passed through from the version's history row. | STAGE_DURATION_DAYS | same |
| `total_opportunity_age_days` | number(10,0) | stg_dim_opportunity.total_opportunity_age_days | Passed through from the version's history row. | TOTAL_OPPORTUNITY_AGE_DAYS | same |
| `sales_cycle_days` | number(10,0) | stg_dim_opportunity.sales_cycle_days | Passed through from the version's history row. | SALES_CYCLE_DAYS | same |
| `primary_competitor` | varchar(255) | stg_dim_opportunity.primary_competitor | Passed through from the version's history row. | PRIMARY_COMPETITOR | same |
| `loss_reason` | varchar(255) | stg_dim_opportunity.loss_reason | Passed through from the version's history row. | LOSS_REASON | same |
| `loss_description` | string | stg_dim_opportunity.loss_description | Passed through from the version's history row. | LOSS_DESCRIPTION | type was varchar |
| `primary_product_id` | varchar | stg_dim_opportunity.primary_product_id | Passed through from the version's history row. |  | new |
| `product_quantity` | number(18,2) | stg_dim_opportunity.product_quantity | Passed through from the version's history row. | PRODUCT_QUANTITY | same |
| `next_step` | string | stg_dim_opportunity.next_step | Passed through from the version's history row. | NEXT_STEP | type was varchar |
| `description` | string | stg_dim_opportunity.description | Passed through from the version's history row. | DESCRIPTION | type was varchar |
| `record_created_timestamp` | timestamp_ntz | stg_dim_opportunity.record_created_timestamp | Passed through from the version's history row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_opportunity.record_updated_timestamp | Passed through from the version's history row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(50) | stg_dim_opportunity.source_system | Passed through from the version's history row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_dim_opportunity.batch_id | Passed through from the version's history row. | BATCH_ID | type was number(38,0) |

## dim_opportunity_stage

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `opportunity_stage_key` | varchar | derived | md5 of the business key (stage_id); -1 when any part is null. | OPPORTUNITY_STAGE_KEY | was a number; now a text hash |
| `load_timestamp` | timestamp_ntz | stg_dim_opportunity_stage.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_dim_opportunity_stage.is_deleted | Passed through from the latest row. |  | new |
| `stage_id` | varchar | stg_dim_opportunity_stage.stage_id | Passed through from the latest row. | STAGE_ID | type was varchar(100) |
| `stage_name` | varchar(255) | stg_dim_opportunity_stage.stage_name | Passed through from the latest row. | STAGE_NAME | same |
| `stage_category` | varchar(50) | stg_dim_opportunity_stage.stage_category | Passed through from the latest row. | STAGE_CATEGORY | same |
| `stage_order` | number(3,0) | stg_dim_opportunity_stage.stage_order | Passed through from the latest row. | STAGE_ORDER | same |
| `is_closed` | boolean | stg_dim_opportunity_stage.is_closed | Passed through from the latest row. | IS_CLOSED | same |
| `is_won` | boolean | stg_dim_opportunity_stage.is_won | Passed through from the latest row. | IS_WON | same |
| `is_lost` | boolean | stg_dim_opportunity_stage.is_lost | Passed through from the latest row. | IS_LOST | same |
| `default_probability_pct` | number(5,2) | stg_dim_opportunity_stage.default_probability_pct | Passed through from the latest row. | DEFAULT_PROBABILITY_PCT | same |
| `forecast_category` | varchar(50) | stg_dim_opportunity_stage.forecast_category | Passed through from the latest row. | FORECAST_CATEGORY | same |
| `is_active` | boolean | stg_dim_opportunity_stage.is_active | Passed through from the latest row. | IS_ACTIVE | same |
| `description` | string | stg_dim_opportunity_stage.description | Passed through from the latest row. | DESCRIPTION | type was varchar |
| `record_created_timestamp` | timestamp_ntz | stg_dim_opportunity_stage.record_created_timestamp | Passed through from the latest row. | RECORD_CREATED_TIMESTAMP | same |
| `source_system` | varchar(50) | stg_dim_opportunity_stage.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_dim_opportunity_stage.batch_id | Passed through from the latest row. |  | staging only |

## dim_territory

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `territory_key` | varchar | derived | md5 of the version's row key and its valid_from. |  | new |
| `territory_durable_key` | varchar | derived | md5 of the business key (territory_id). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. |  | new |
| `effective_from_date` | date | derived | Date of valid_from. |  | new |
| `effective_to_date` | date | derived | Day before valid_to; null while current. |  | new |
| `md5_hash` | varchar | derived | The history table's hash_diff. |  | new |
| `owner_key` | varchar | derived | Hash of feed owner_employee_id finds the `dim_employee` current version; -1 when it has not arrived. |  | new |
| `parent_territory_key` | varchar | derived | Hash of feed parent_territory_id gives the parent's durable key. |  | new |
| `load_timestamp` | timestamp_ntz | stg_dim_territory.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_territory.is_deleted | Passed through from the version's history row. |  | new |
| `territory_id` | varchar | stg_dim_territory.territory_id | Passed through from the version's history row. |  | new |
| `parent_territory_id` | varchar | stg_dim_territory.parent_territory_id | Passed through from the version's history row. |  | new |
| `territory_name` | varchar(255) | stg_dim_territory.territory_name | Passed through from the version's history row. |  | new |
| `region` | varchar(100) | stg_dim_territory.region | Passed through from the version's history row. |  | new |
| `territory_country_code` | varchar(2) | stg_dim_territory.territory_country_code | Passed through from the version's history row. |  | new |
| `owner_employee_id` | varchar | stg_dim_territory.owner_employee_id | Passed through from the version's history row. |  | new |
| `is_active` | boolean | stg_dim_territory.is_active | Passed through from the version's history row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_dim_territory.record_created_timestamp | Passed through from the version's history row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_territory.record_updated_timestamp | Passed through from the version's history row. |  | staging only |
| `source_system` | varchar(50) | stg_dim_territory.source_system | Passed through from the version's history row. |  | staging only |
| `batch_id` | varchar | stg_dim_territory.batch_id | Passed through from the version's history row. |  | staging only |

## fact_commission

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `commission_key` | varchar | derived | md5 of the grain (commission_id); empty parts allowed. |  | new |
| `employee_key` | varchar | derived | Hash of feed employee_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. |  | new |
| `opportunity_key` | varchar | derived | Hash of feed opportunity_id finds the `dim_opportunity` version in force at the event time; -1 when it has not arrived. |  | new |
| `currency_key` | varchar | derived | Hash of feed currency_id finds the `dim_currency` version in force at the event time; -1 when it has not arrived. |  | new |
| `period_start_date_key` | integer | derived | YYYYMMDD of feed period_start_date. |  | new |
| `paid_date_key` | integer | derived | YYYYMMDD of feed paid_date. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_commission.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_commission.is_deleted | Passed through from the latest row. |  | new |
| `commission_id` | varchar | stg_fact_commission.commission_id | Passed through from the latest row. |  | new |
| `employee_id` | varchar | stg_fact_commission.employee_id | Passed through from the latest row. |  | new |
| `opportunity_id` | varchar | stg_fact_commission.opportunity_id | Passed through from the latest row. |  | new |
| `currency_id` | varchar | stg_fact_commission.currency_id | Passed through from the latest row. |  | new |
| `period_start_date` | date | stg_fact_commission.period_start_date | Passed through from the latest row. |  | new |
| `period_end_date` | date | stg_fact_commission.period_end_date | Passed through from the latest row. |  | new |
| `base_amount` | number(18,2) | stg_fact_commission.base_amount | Passed through from the latest row. |  | new |
| `commission_rate` | number(9,6) | stg_fact_commission.commission_rate | Passed through from the latest row. |  | new |
| `commission_amount` | number(18,2) | stg_fact_commission.commission_amount | Passed through from the latest row. |  | new |
| `commission_status` | varchar(50) | stg_fact_commission.commission_status | Passed through from the latest row. |  | new |
| `paid_date` | date | stg_fact_commission.paid_date | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_commission.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_commission.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(50) | stg_fact_commission.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_commission.batch_id | Passed through from the latest row. |  | staging only |

## fact_forecast_submission

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `forecast_submission_key` | varchar | derived | md5 of the grain (submission_id); empty parts allowed. |  | new |
| `owner_key` | varchar | derived | Hash of feed owner_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. |  | new |
| `territory_key` | varchar | derived | Hash of feed territory_id finds the `dim_territory` version in force at the event time; -1 when it has not arrived. |  | new |
| `currency_key` | varchar | derived | Hash of feed currency_id finds the `dim_currency` version in force at the event time; -1 when it has not arrived. |  | new |
| `submitted_date_key` | integer | derived | YYYYMMDD of feed submitted_date. |  | new |
| `period_start_date_key` | integer | derived | YYYYMMDD of feed period_start_date. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_forecast_submission.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_forecast_submission.is_deleted | Passed through from the latest row. |  | new |
| `submission_id` | varchar | stg_fact_forecast_submission.submission_id | Passed through from the latest row. |  | new |
| `owner_id` | varchar | stg_fact_forecast_submission.owner_id | Passed through from the latest row. |  | new |
| `territory_id` | varchar | stg_fact_forecast_submission.territory_id | Passed through from the latest row. |  | new |
| `currency_id` | varchar | stg_fact_forecast_submission.currency_id | Passed through from the latest row. |  | new |
| `submitted_date` | date | stg_fact_forecast_submission.submitted_date | Passed through from the latest row. |  | new |
| `period_start_date` | date | stg_fact_forecast_submission.period_start_date | Passed through from the latest row. |  | new |
| `forecast_category` | varchar(50) | stg_fact_forecast_submission.forecast_category | Passed through from the latest row. |  | new |
| `forecast_amount` | number(18,2) | stg_fact_forecast_submission.forecast_amount | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_forecast_submission.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_forecast_submission.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(50) | stg_fact_forecast_submission.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_forecast_submission.batch_id | Passed through from the latest row. |  | staging only |

## fact_opportunity_stage_change

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `stage_change_key` | varchar | derived | md5 of the grain (opportunity_id, change_timestamp); empty parts allowed. | STAGE_CHANGE_KEY | was a number; now a text hash |
| `opportunity_key` | varchar | derived | Hash of feed opportunity_id finds the `dim_opportunity` version in force at the event time; -1 when it has not arrived. | OPPORTUNITY_KEY | was a number; now a text hash |
| `account_key` | varchar | derived | Hash of feed account_id finds the `dim_account` version in force at the event time; -1 when it has not arrived. | ACCOUNT_KEY | was a number; now a text hash |
| `from_stage_key` | varchar | derived | Hash of feed from_stage_id matches `dim_opportunity_stage.opportunity_stage_key`; -1 when it has not arrived. | FROM_STAGE_KEY | was a number; now a text hash |
| `to_stage_key` | varchar | derived | Hash of feed to_stage_id matches `dim_opportunity_stage.opportunity_stage_key`; -1 when it has not arrived. | TO_STAGE_KEY | was a number; now a text hash |
| `owner_key` | varchar | derived | Hash of feed owner_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. | OWNER_KEY | was a number; now a text hash |
| `changed_by_key` | varchar | derived | Hash of feed changed_by_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. | CHANGED_BY_KEY | was a number; now a text hash |
| `change_date_key` | integer | derived | YYYYMMDD of feed change_timestamp. | CHANGE_DATE_KEY | type was number(8,0) |
| `change_time_key` | integer | derived | HHMMSS of feed change_timestamp. | CHANGE_TIME_KEY | type was number(6,0) |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_opportunity_stage_change.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_opportunity_stage_change.is_deleted | Passed through from the latest row. |  | new |
| `change_timestamp` | timestamp_ntz | stg_fact_opportunity_stage_change.change_timestamp | Passed through from the latest row. | CHANGE_TIMESTAMP | same |
| `opportunity_id` | varchar | stg_fact_opportunity_stage_change.opportunity_id | Passed through from the latest row. |  | new |
| `account_id` | varchar | stg_fact_opportunity_stage_change.account_id | Passed through from the latest row. |  | new |
| `from_stage_id` | varchar | stg_fact_opportunity_stage_change.from_stage_id | Passed through from the latest row. |  | new |
| `to_stage_id` | varchar | stg_fact_opportunity_stage_change.to_stage_id | Passed through from the latest row. |  | new |
| `owner_id` | varchar | stg_fact_opportunity_stage_change.owner_id | Passed through from the latest row. |  | new |
| `from_stage_name` | varchar(255) | stg_fact_opportunity_stage_change.from_stage_name | Passed through from the latest row. | FROM_STAGE_NAME | same |
| `to_stage_name` | varchar(255) | stg_fact_opportunity_stage_change.to_stage_name | Passed through from the latest row. | TO_STAGE_NAME | same |
| `from_stage_order` | number(3,0) | stg_fact_opportunity_stage_change.from_stage_order | Passed through from the latest row. | FROM_STAGE_ORDER | same |
| `to_stage_order` | number(3,0) | stg_fact_opportunity_stage_change.to_stage_order | Passed through from the latest row. | TO_STAGE_ORDER | same |
| `is_forward_movement` | boolean | stg_fact_opportunity_stage_change.is_forward_movement | Passed through from the latest row. | IS_FORWARD_MOVEMENT | same |
| `is_backward_movement` | boolean | stg_fact_opportunity_stage_change.is_backward_movement | Passed through from the latest row. | IS_BACKWARD_MOVEMENT | same |
| `opportunity_amount` | number(18,2) | stg_fact_opportunity_stage_change.opportunity_amount | Passed through from the latest row. | OPPORTUNITY_AMOUNT | same |
| `opportunity_close_date` | date | stg_fact_opportunity_stage_change.opportunity_close_date | Passed through from the latest row. | OPPORTUNITY_CLOSE_DATE | same |
| `probability_pct` | number(5,2) | stg_fact_opportunity_stage_change.probability_pct | Passed through from the latest row. | PROBABILITY_PCT | same |
| `from_probability_pct` | number(5,2) | stg_fact_opportunity_stage_change.from_probability_pct | Passed through from the latest row. | FROM_PROBABILITY_PCT | same |
| `to_probability_pct` | number(5,2) | stg_fact_opportunity_stage_change.to_probability_pct | Passed through from the latest row. | TO_PROBABILITY_PCT | same |
| `probability_change` | number(5,2) | stg_fact_opportunity_stage_change.probability_change | Passed through from the latest row. | PROBABILITY_CHANGE | same |
| `from_amount` | number(18,2) | stg_fact_opportunity_stage_change.from_amount | Passed through from the latest row. | FROM_AMOUNT | same |
| `to_amount` | number(18,2) | stg_fact_opportunity_stage_change.to_amount | Passed through from the latest row. | TO_AMOUNT | same |
| `amount_change` | number(18,2) | stg_fact_opportunity_stage_change.amount_change | Passed through from the latest row. | AMOUNT_CHANGE | same |
| `days_in_previous_stage` | number(10,0) | stg_fact_opportunity_stage_change.days_in_previous_stage | Passed through from the latest row. | DAYS_IN_PREVIOUS_STAGE | same |
| `business_days_in_previous_stage` | number(10,0) | stg_fact_opportunity_stage_change.business_days_in_previous_stage | Passed through from the latest row. | BUSINESS_DAYS_IN_PREVIOUS_STAGE | same |
| `expected_days_in_stage` | number(10,2) | stg_fact_opportunity_stage_change.expected_days_in_stage | Passed through from the latest row. | EXPECTED_DAYS_IN_STAGE | same |
| `variance_from_expected_days` | number(10,2) | stg_fact_opportunity_stage_change.variance_from_expected_days | Passed through from the latest row. | VARIANCE_FROM_EXPECTED_DAYS | same |
| `is_first_stage` | boolean | stg_fact_opportunity_stage_change.is_first_stage | Passed through from the latest row. | IS_FIRST_STAGE | same |
| `is_closed_won` | boolean | stg_fact_opportunity_stage_change.is_closed_won | Passed through from the latest row. | IS_CLOSED_WON | same |
| `is_closed_lost` | boolean | stg_fact_opportunity_stage_change.is_closed_lost | Passed through from the latest row. | IS_CLOSED_LOST | same |
| `is_reopened` | boolean | stg_fact_opportunity_stage_change.is_reopened | Passed through from the latest row. | IS_REOPENED | same |
| `change_reason` | varchar(255) | stg_fact_opportunity_stage_change.change_reason | Passed through from the latest row. | CHANGE_REASON | same |
| `changed_by_id` | varchar | stg_fact_opportunity_stage_change.changed_by_id | Passed through from the latest row. |  | new |
| `total_opportunity_age_days` | number(10,0) | stg_fact_opportunity_stage_change.total_opportunity_age_days | Passed through from the latest row. | TOTAL_OPPORTUNITY_AGE_DAYS | same |
| `loaded_timestamp` | timestamp_ntz | stg_fact_opportunity_stage_change.loaded_timestamp | Passed through from the latest row. | LOADED_TIMESTAMP | same |
| `source_system` | varchar(50) | stg_fact_opportunity_stage_change.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_opportunity_stage_change.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_pipeline_snapshot_daily

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `snapshot_key` | varchar | derived | md5 of the grain (opportunity_id, snapshot_date); empty parts allowed. | SNAPSHOT_KEY | was a number; now a text hash |
| `opportunity_key` | varchar | derived | Hash of feed opportunity_id finds the `dim_opportunity` version in force at the event time; -1 when it has not arrived. | OPPORTUNITY_KEY | was a number; now a text hash |
| `account_key` | varchar | derived | Hash of feed account_id finds the `dim_account` version in force at the event time; -1 when it has not arrived. | ACCOUNT_KEY | was a number; now a text hash |
| `stage_key` | varchar | derived | Hash of feed stage_id matches `dim_opportunity_stage.opportunity_stage_key`; -1 when it has not arrived. | STAGE_KEY | was a number; now a text hash |
| `owner_key` | varchar | derived | Hash of feed owner_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. | OWNER_KEY | was a number; now a text hash |
| `primary_contact_key` | varchar | derived | Hash of feed primary_contact_id finds the `dim_contact` version in force at the event time; -1 when it has not arrived. | PRIMARY_CONTACT_KEY | was a number; now a text hash |
| `campaign_key` | varchar | derived | Hash of feed campaign_id finds the `dim_campaign` version in force at the event time; -1 when it has not arrived. | CAMPAIGN_KEY | was a number; now a text hash |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` version in force at the event time; -1 when it has not arrived. | CUSTOMER_KEY | was a number; now a text hash |
| `snapshot_date_key` | integer | derived | YYYYMMDD of feed snapshot_date. | SNAPSHOT_DATE_KEY | type was number(8,0) |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_pipeline_snapshot_daily.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_pipeline_snapshot_daily.is_deleted | Passed through from the latest row. |  | new |
| `snapshot_date` | date | stg_fact_pipeline_snapshot_daily.snapshot_date | Passed through from the latest row. | SNAPSHOT_DATE | same |
| `opportunity_id` | varchar | stg_fact_pipeline_snapshot_daily.opportunity_id | Passed through from the latest row. | OPPORTUNITY_ID | type was varchar(255) |
| `account_id` | varchar | stg_fact_pipeline_snapshot_daily.account_id | Passed through from the latest row. |  | new |
| `stage_id` | varchar | stg_fact_pipeline_snapshot_daily.stage_id | Passed through from the latest row. |  | new |
| `owner_id` | varchar | stg_fact_pipeline_snapshot_daily.owner_id | Passed through from the latest row. |  | new |
| `primary_contact_id` | varchar | stg_fact_pipeline_snapshot_daily.primary_contact_id | Passed through from the latest row. |  | new |
| `campaign_id` | varchar | stg_fact_pipeline_snapshot_daily.campaign_id | Passed through from the latest row. |  | new |
| `opportunity_name` | varchar(500) | stg_fact_pipeline_snapshot_daily.opportunity_name | Passed through from the latest row. | OPPORTUNITY_NAME | same |
| `current_stage_name` | varchar(255) | stg_fact_pipeline_snapshot_daily.current_stage_name | Passed through from the latest row. | CURRENT_STAGE_NAME | same |
| `current_stage_order` | number(3,0) | stg_fact_pipeline_snapshot_daily.current_stage_order | Passed through from the latest row. | CURRENT_STAGE_ORDER | same |
| `probability_pct` | number(5,2) | stg_fact_pipeline_snapshot_daily.probability_pct | Passed through from the latest row. | PROBABILITY_PCT | same |
| `amount` | number(18,2) | stg_fact_pipeline_snapshot_daily.amount | Passed through from the latest row. | AMOUNT | same |
| `currency_code` | varchar(3) | stg_fact_pipeline_snapshot_daily.currency_code | Passed through from the latest row. | CURRENCY_CODE | same |
| `amount_reporting_currency` | number(18,2) | stg_fact_pipeline_snapshot_daily.amount_reporting_currency | Passed through from the latest row. |  | new |
| `weighted_amount` | number(18,2) | stg_fact_pipeline_snapshot_daily.weighted_amount | Passed through from the latest row. | WEIGHTED_AMOUNT | same |
| `created_date` | date | stg_fact_pipeline_snapshot_daily.created_date | Passed through from the latest row. | CREATED_DATE | same |
| `close_date` | date | stg_fact_pipeline_snapshot_daily.close_date | Passed through from the latest row. | CLOSE_DATE | same |
| `actual_close_date` | date | stg_fact_pipeline_snapshot_daily.actual_close_date | Passed through from the latest row. | ACTUAL_CLOSE_DATE | same |
| `is_open` | boolean | stg_fact_pipeline_snapshot_daily.is_open | Passed through from the latest row. | IS_OPEN | same |
| `is_closed` | boolean | stg_fact_pipeline_snapshot_daily.is_closed | Passed through from the latest row. | IS_CLOSED | same |
| `is_won` | boolean | stg_fact_pipeline_snapshot_daily.is_won | Passed through from the latest row. | IS_WON | same |
| `is_lost` | boolean | stg_fact_pipeline_snapshot_daily.is_lost | Passed through from the latest row. | IS_LOST | same |
| `age_days` | number(10,0) | stg_fact_pipeline_snapshot_daily.age_days | Passed through from the latest row. | AGE_DAYS | same |
| `days_in_current_stage` | number(10,0) | stg_fact_pipeline_snapshot_daily.days_in_current_stage | Passed through from the latest row. | DAYS_IN_CURRENT_STAGE | same |
| `days_to_close` | number(10,0) | stg_fact_pipeline_snapshot_daily.days_to_close | Passed through from the latest row. | DAYS_TO_CLOSE | same |
| `days_overdue` | number(10,0) | stg_fact_pipeline_snapshot_daily.days_overdue | Passed through from the latest row. | DAYS_OVERDUE | same |
| `opportunity_type` | varchar(100) | stg_fact_pipeline_snapshot_daily.opportunity_type | Passed through from the latest row. | OPPORTUNITY_TYPE | same |
| `forecast_category` | varchar(50) | stg_fact_pipeline_snapshot_daily.forecast_category | Passed through from the latest row. | FORECAST_CATEGORY | same |
| `is_new_this_week` | boolean | stg_fact_pipeline_snapshot_daily.is_new_this_week | Passed through from the latest row. | IS_NEW_THIS_WEEK | same |
| `is_new_this_month` | boolean | stg_fact_pipeline_snapshot_daily.is_new_this_month | Passed through from the latest row. | IS_NEW_THIS_MONTH | same |
| `is_closing_this_week` | boolean | stg_fact_pipeline_snapshot_daily.is_closing_this_week | Passed through from the latest row. | IS_CLOSING_THIS_WEEK | same |
| `is_closing_this_month` | boolean | stg_fact_pipeline_snapshot_daily.is_closing_this_month | Passed through from the latest row. | IS_CLOSING_THIS_MONTH | same |
| `is_closing_this_quarter` | boolean | stg_fact_pipeline_snapshot_daily.is_closing_this_quarter | Passed through from the latest row. | IS_CLOSING_THIS_QUARTER | same |
| `is_stale` | boolean | stg_fact_pipeline_snapshot_daily.is_stale | Passed through from the latest row. | IS_STALE | same |
| `stage_changed_flag` | boolean | stg_fact_pipeline_snapshot_daily.stage_changed_flag | Passed through from the latest row. | STAGE_CHANGED_FLAG | same |
| `amount_changed_flag` | boolean | stg_fact_pipeline_snapshot_daily.amount_changed_flag | Passed through from the latest row. | AMOUNT_CHANGED_FLAG | same |
| `owner_changed_flag` | boolean | stg_fact_pipeline_snapshot_daily.owner_changed_flag | Passed through from the latest row. | OWNER_CHANGED_FLAG | same |
| `close_date_pushed_flag` | boolean | stg_fact_pipeline_snapshot_daily.close_date_pushed_flag | Passed through from the latest row. | CLOSE_DATE_PUSHED_FLAG | same |
| `amount_change_from_prior_day` | number(18,2) | stg_fact_pipeline_snapshot_daily.amount_change_from_prior_day | Passed through from the latest row. | AMOUNT_CHANGE_FROM_PRIOR_DAY | same |
| `close_date_change_days` | number(10,0) | stg_fact_pipeline_snapshot_daily.close_date_change_days | Passed through from the latest row. | CLOSE_DATE_CHANGE_DAYS | same |
| `owner_name` | varchar(500) | stg_fact_pipeline_snapshot_daily.owner_name | Passed through from the latest row. | OWNER_NAME | same |
| `owner_territory` | varchar(255) | stg_fact_pipeline_snapshot_daily.owner_territory | Passed through from the latest row. | OWNER_TERRITORY | same |
| `customer_id` | varchar | stg_fact_pipeline_snapshot_daily.customer_id | Passed through from the latest row. |  | new |
| `loaded_timestamp` | timestamp_ntz | stg_fact_pipeline_snapshot_daily.loaded_timestamp | Passed through from the latest row. | LOADED_TIMESTAMP | same |
| `source_system` | varchar(50) | stg_fact_pipeline_snapshot_daily.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_pipeline_snapshot_daily.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_quota_attainment

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `quota_attainment_key` |  | model SQL | See the model SQL. |  | new |
| `quota_target` |  | model SQL | See the model SQL. |  | new |
| `achieved` |  | model SQL | See the model SQL. |  | new |
| `attainment_pct` |  | model SQL | See the model SQL. |  | new |

## fact_quote

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `quote_line_key` | varchar | derived | md5 of the grain (quote_id, line_number); empty parts allowed. |  | new |
| `account_key` | varchar | derived | Hash of feed account_id finds the `dim_account` version in force at the event time; -1 when it has not arrived. |  | new |
| `contact_key` | varchar | derived | Hash of feed contact_id finds the `dim_contact` version in force at the event time; -1 when it has not arrived. |  | new |
| `opportunity_key` | varchar | derived | Hash of feed opportunity_id finds the `dim_opportunity` version in force at the event time; -1 when it has not arrived. |  | new |
| `product_key` | varchar | derived | Hash of feed product_id finds the `dim_product` version in force at the event time; -1 when it has not arrived. |  | new |
| `owner_key` | varchar | derived | Hash of feed owner_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. |  | new |
| `currency_key` | varchar | derived | Hash of feed currency_id finds the `dim_currency` version in force at the event time; -1 when it has not arrived. |  | new |
| `quote_date_key` | integer | derived | YYYYMMDD of feed quote_date. |  | new |
| `expiry_date_key` | integer | derived | YYYYMMDD of feed expiry_date. |  | new |
| `accepted_date_key` | integer | derived | YYYYMMDD of feed accepted_date. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_quote.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_quote.is_deleted | Passed through from the latest row. |  | new |
| `quote_id` | varchar | stg_fact_quote.quote_id | Passed through from the latest row. |  | new |
| `line_number` | number(9,0) | stg_fact_quote.line_number | Passed through from the latest row. |  | new |
| `account_id` | varchar | stg_fact_quote.account_id | Passed through from the latest row. |  | new |
| `contact_id` | varchar | stg_fact_quote.contact_id | Passed through from the latest row. |  | new |
| `opportunity_id` | varchar | stg_fact_quote.opportunity_id | Passed through from the latest row. |  | new |
| `product_id` | varchar | stg_fact_quote.product_id | Passed through from the latest row. |  | new |
| `owner_id` | varchar | stg_fact_quote.owner_id | Passed through from the latest row. |  | new |
| `currency_id` | varchar | stg_fact_quote.currency_id | Passed through from the latest row. |  | new |
| `quote_date` | date | stg_fact_quote.quote_date | Passed through from the latest row. |  | new |
| `expiry_date` | date | stg_fact_quote.expiry_date | Passed through from the latest row. |  | new |
| `quote_status` | varchar(50) | stg_fact_quote.quote_status | Passed through from the latest row. |  | new |
| `accepted_date` | date | stg_fact_quote.accepted_date | Passed through from the latest row. |  | new |
| `quantity` | number(18,4) | stg_fact_quote.quantity | Passed through from the latest row. |  | new |
| `unit_price` | number(18,2) | stg_fact_quote.unit_price | Passed through from the latest row. |  | new |
| `discount_amount` | number(18,2) | stg_fact_quote.discount_amount | Passed through from the latest row. |  | new |
| `line_total_amount` | number(18,2) | stg_fact_quote.line_total_amount | Passed through from the latest row. |  | new |
| `quote_total_amount` | number(18,2) | stg_fact_quote.quote_total_amount | Passed through from the latest row. |  | new |
| `converted_order_id` | varchar | stg_fact_quote.converted_order_id | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_quote.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_quote.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(50) | stg_fact_quote.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_quote.batch_id | Passed through from the latest row. |  | staging only |

## fact_sales_activity

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `sales_activity_key` | varchar | derived | md5 of the grain (activity_id, source_system); empty parts allowed. | SALES_ACTIVITY_KEY | was a number; now a text hash |
| `opportunity_key` | varchar | derived | Hash of feed opportunity_id finds the `dim_opportunity` version in force at the event time; -1 when it has not arrived. | OPPORTUNITY_KEY | was a number; now a text hash |
| `account_key` | varchar | derived | Hash of feed account_id finds the `dim_account` version in force at the event time; -1 when it has not arrived. | ACCOUNT_KEY | was a number; now a text hash |
| `contact_key` | varchar | derived | Hash of feed contact_id finds the `dim_contact` version in force at the event time; -1 when it has not arrived. | CONTACT_KEY | was a number; now a text hash |
| `owner_key` | varchar | derived | Hash of feed owner_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. | OWNER_KEY | was a number; now a text hash |
| `campaign_key` | varchar | derived | Hash of feed campaign_id finds the `dim_campaign` version in force at the event time; -1 when it has not arrived. | CAMPAIGN_KEY | was a number; now a text hash |
| `created_by_key` | varchar | derived | Hash of feed created_by_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. | CREATED_BY_KEY | was a number; now a text hash |
| `activity_date_key` | integer | derived | YYYYMMDD of feed activity_timestamp. | ACTIVITY_DATE_KEY | type was number(8,0) |
| `activity_time_key` | integer | derived | HHMMSS of feed activity_timestamp. | ACTIVITY_TIME_KEY | type was number(6,0) |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_sales_activity.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_sales_activity.is_deleted | Passed through from the latest row. |  | new |
| `activity_id` | varchar | stg_fact_sales_activity.activity_id | Passed through from the latest row. | ACTIVITY_ID | type was varchar(255) |
| `activity_timestamp` | timestamp_ntz | stg_fact_sales_activity.activity_timestamp | Passed through from the latest row. | ACTIVITY_TIMESTAMP | same |
| `completed_timestamp` | timestamp_ntz | stg_fact_sales_activity.completed_timestamp | Passed through from the latest row. | COMPLETED_TIMESTAMP | same |
| `opportunity_id` | varchar | stg_fact_sales_activity.opportunity_id | Passed through from the latest row. |  | new |
| `account_id` | varchar | stg_fact_sales_activity.account_id | Passed through from the latest row. |  | new |
| `contact_id` | varchar | stg_fact_sales_activity.contact_id | Passed through from the latest row. |  | new |
| `owner_id` | varchar | stg_fact_sales_activity.owner_id | Passed through from the latest row. |  | new |
| `campaign_id` | varchar | stg_fact_sales_activity.campaign_id | Passed through from the latest row. |  | new |
| `activity_type` | varchar(100) | stg_fact_sales_activity.activity_type | Passed through from the latest row. | ACTIVITY_TYPE | same |
| `activity_subtype` | varchar(100) | stg_fact_sales_activity.activity_subtype | Passed through from the latest row. | ACTIVITY_SUBTYPE | same |
| `activity_category` | varchar(50) | stg_fact_sales_activity.activity_category | Passed through from the latest row. | ACTIVITY_CATEGORY | same |
| `subject` | varchar(500) | stg_fact_sales_activity.subject | Passed through from the latest row. | SUBJECT | same |
| `description` | string | stg_fact_sales_activity.description | Passed through from the latest row. | DESCRIPTION | type was varchar |
| `status` | varchar(50) | stg_fact_sales_activity.status | Passed through from the latest row. | STATUS | same |
| `priority` | varchar(20) | stg_fact_sales_activity.priority | Passed through from the latest row. | PRIORITY | same |
| `call_duration_seconds` | number(10,0) | stg_fact_sales_activity.call_duration_seconds | Passed through from the latest row. | CALL_DURATION_SECONDS | same |
| `call_result` | varchar(100) | stg_fact_sales_activity.call_result | Passed through from the latest row. | CALL_RESULT | same |
| `call_disposition` | varchar(100) | stg_fact_sales_activity.call_disposition | Passed through from the latest row. | CALL_DISPOSITION | same |
| `is_inbound_call` | boolean | stg_fact_sales_activity.is_inbound_call | Passed through from the latest row. | IS_INBOUND_CALL | same |
| `meeting_duration_minutes` | number(10,0) | stg_fact_sales_activity.meeting_duration_minutes | Passed through from the latest row. | MEETING_DURATION_MINUTES | same |
| `attendee_count` | number(5,0) | stg_fact_sales_activity.attendee_count | Passed through from the latest row. | ATTENDEE_COUNT | same |
| `is_demo` | boolean | stg_fact_sales_activity.is_demo | Passed through from the latest row. | IS_DEMO | same |
| `is_onsite` | boolean | stg_fact_sales_activity.is_onsite | Passed through from the latest row. | IS_ONSITE | same |
| `is_email_sent` | boolean | stg_fact_sales_activity.is_email_sent | Passed through from the latest row. | IS_EMAIL_SENT | same |
| `is_email_opened` | boolean | stg_fact_sales_activity.is_email_opened | Passed through from the latest row. | IS_EMAIL_OPENED | same |
| `is_email_clicked` | boolean | stg_fact_sales_activity.is_email_clicked | Passed through from the latest row. | IS_EMAIL_CLICKED | same |
| `is_email_bounced` | boolean | stg_fact_sales_activity.is_email_bounced | Passed through from the latest row. | IS_EMAIL_BOUNCED | same |
| `is_task_completed` | boolean | stg_fact_sales_activity.is_task_completed | Passed through from the latest row. | IS_TASK_COMPLETED | same |
| `days_to_complete` | number(10,0) | stg_fact_sales_activity.days_to_complete | Passed through from the latest row. | DAYS_TO_COMPLETE | same |
| `is_completed` | boolean | stg_fact_sales_activity.is_completed | Passed through from the latest row. | IS_COMPLETED | same |
| `is_overdue` | boolean | stg_fact_sales_activity.is_overdue | Passed through from the latest row. | IS_OVERDUE | same |
| `due_date` | date | stg_fact_sales_activity.due_date | Passed through from the latest row. | DUE_DATE | same |
| `is_logged_call` | boolean | stg_fact_sales_activity.is_logged_call | Passed through from the latest row. | IS_LOGGED_CALL | same |
| `is_cadence_activity` | boolean | stg_fact_sales_activity.is_cadence_activity | Passed through from the latest row. | IS_CADENCE_ACTIVITY | same |
| `cadence_name` | varchar(255) | stg_fact_sales_activity.cadence_name | Passed through from the latest row. | CADENCE_NAME | same |
| `cadence_step` | number(5,0) | stg_fact_sales_activity.cadence_step | Passed through from the latest row. | CADENCE_STEP | same |
| `is_marketing_attributed` | boolean | stg_fact_sales_activity.is_marketing_attributed | Passed through from the latest row. | IS_MARKETING_ATTRIBUTED | same |
| `source_campaign_id` | varchar | stg_fact_sales_activity.source_campaign_id | Passed through from the latest row. | SOURCE_CAMPAIGN_ID | type was varchar(255) |
| `has_notes` | boolean | stg_fact_sales_activity.has_notes | Passed through from the latest row. | HAS_NOTES | same |
| `note_length` | number(10,0) | stg_fact_sales_activity.note_length | Passed through from the latest row. | NOTE_LENGTH | same |
| `next_step` | string | stg_fact_sales_activity.next_step | Passed through from the latest row. | NEXT_STEP | type was varchar |
| `follow_up_date` | date | stg_fact_sales_activity.follow_up_date | Passed through from the latest row. | FOLLOW_UP_DATE | same |
| `created_by_id` | varchar | stg_fact_sales_activity.created_by_id | Passed through from the latest row. |  | new |
| `loaded_timestamp` | timestamp_ntz | stg_fact_sales_activity.loaded_timestamp | Passed through from the latest row. | LOADED_TIMESTAMP | same |
| `source_system` | varchar(50) | stg_fact_sales_activity.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_sales_activity.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_sales_quota

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `sales_quota_key` | varchar | derived | md5 of the grain (owner_id, quota_period_start_date, quota_type); empty parts allowed. |  | new |
| `territory_key` | varchar | derived | Hash of feed territory_id finds the `dim_territory` version in force at the event time; -1 when it has not arrived. |  | new |
| `owner_key` | varchar | derived | Hash of feed owner_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. |  | new |
| `currency_key` | varchar | derived | Hash of feed currency_code finds the `dim_currency` version in force at the event time; -1 when it has not arrived. |  | new |
| `quota_period_start_date_key` | integer | derived | YYYYMMDD of feed quota_period_start_date. |  | new |
| `quota_period_end_date_key` | integer | derived | YYYYMMDD of feed quota_period_end_date. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_sales_quota.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_sales_quota.is_deleted | Passed through from the latest row. |  | new |
| `owner_id` | varchar | stg_fact_sales_quota.owner_id | Passed through from the latest row. |  | new |
| `quota_period_start_date` | date | stg_fact_sales_quota.quota_period_start_date | Passed through from the latest row. |  | new |
| `quota_type` | varchar(50) | stg_fact_sales_quota.quota_type | Passed through from the latest row. |  | new |
| `quota_period_end_date` | date | stg_fact_sales_quota.quota_period_end_date | Passed through from the latest row. |  | new |
| `quota_period_name` | varchar(50) | stg_fact_sales_quota.quota_period_name | Passed through from the latest row. |  | new |
| `territory_name` | varchar(255) | stg_fact_sales_quota.territory_name | Passed through from the latest row. |  | new |
| `team_name` | varchar(255) | stg_fact_sales_quota.team_name | Passed through from the latest row. |  | new |
| `quota_amount` | number(18,2) | stg_fact_sales_quota.quota_amount | Passed through from the latest row. |  | new |
| `quota_count` | number(9,0) | stg_fact_sales_quota.quota_count | Passed through from the latest row. |  | new |
| `currency_code` | varchar(3) | stg_fact_sales_quota.currency_code | Passed through from the latest row. |  | new |
| `territory_id` | varchar | stg_fact_sales_quota.territory_id | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_sales_quota.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_sales_quota.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(100) | stg_fact_sales_quota.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_sales_quota.batch_id | Passed through from the latest row. |  | staging only |
