# Reference data source-to-target mapping

Last updated: 2026-12-23 · commit 879f6d199

Each column of each model, where it comes from and how it is built. Back to the [mapping index](README.md).

## dim_business_unit

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `business_unit_key` | varchar | derived | md5 of the business key (business_unit_id); -1 when any part is null. | BUSINESS_UNIT_KEY | was a number; now a text hash |
| `load_timestamp` | timestamp_ntz | stg_dim_business_unit.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_dim_business_unit.is_deleted | Passed through from the latest row. |  | new |
| `business_unit_id` | varchar | stg_dim_business_unit.business_unit_id | Passed through from the latest row. | BUSINESS_UNIT_ID | type was varchar(50) |
| `business_unit_name` | varchar(255) | stg_dim_business_unit.business_unit_name | Passed through from the latest row. | BUSINESS_UNIT_NAME | same |
| `business_segment` | varchar(100) | stg_dim_business_unit.business_segment | Passed through from the latest row. | BUSINESS_SEGMENT | same |
| `parent_business_unit_id` | varchar | stg_dim_business_unit.parent_business_unit_id | Passed through from the latest row. | PARENT_BUSINESS_UNIT_ID | type was varchar(50) |
| `domain` | varchar(50) | stg_dim_business_unit.domain | Passed through from the latest row. | DOMAIN | same |
| `region` | varchar(100) | stg_dim_business_unit.region | Passed through from the latest row. | REGION | same |
| `owner_name` | varchar(100) | stg_dim_business_unit.owner_name | Passed through from the latest row. | OWNER_NAME | same |
| `owner_email` | varchar(255) | stg_dim_business_unit.owner_email | Passed through from the latest row. | OWNER_EMAIL | same |
| `start_date` | date | stg_dim_business_unit.start_date | Passed through from the latest row. | START_DATE | same |
| `end_date` | date | stg_dim_business_unit.end_date | Passed through from the latest row. | END_DATE | same |
| `is_active` | boolean | stg_dim_business_unit.is_active | Passed through from the latest row. | IS_ACTIVE | same |
| `created_by` | varchar(100) | stg_dim_business_unit.created_by | Passed through from the latest row. | CREATED_BY | same |
| `updated_by` | varchar(100) | stg_dim_business_unit.updated_by | Passed through from the latest row. | UPDATED_BY | same |
| `record_created_timestamp` | timestamp_ntz | stg_dim_business_unit.record_created_timestamp | Passed through from the latest row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_business_unit.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |
| `batch_id` | varchar | stg_dim_business_unit.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## dim_campaign

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `campaign_key` | varchar | derived | md5 of the version's row key and its valid_from. | CAMPAIGN_KEY | was a number; now a text hash |
| `campaign_durable_key` | varchar | derived | md5 of the business key (campaign_id). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. | IS_CURRENT | same |
| `effective_from_date` | date | derived | Date of valid_from. | EFFECTIVE_FROM_DATE | same |
| `effective_to_date` | date | derived | Day before valid_to; null while current. | EFFECTIVE_TO_DATE | same |
| `md5_hash` | varchar | derived | The history table's hash_diff. | MD5_HASH | type was varchar(32) |
| `owner_employee_key` | varchar | derived | Hash of feed owner_employee_id finds the `dim_employee` current version; -1 when it has not arrived. | OWNER_EMPLOYEE_KEY | was a number; now a text hash |
| `load_timestamp` | timestamp_ntz | stg_dim_campaign.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_campaign.is_deleted | Passed through from the version's history row. |  | new |
| `campaign_id` | varchar | stg_dim_campaign.campaign_id | Passed through from the version's history row. | CAMPAIGN_ID | type was varchar(100) |
| `campaign_name` | varchar(255) | stg_dim_campaign.campaign_name | Passed through from the version's history row. | CAMPAIGN_NAME | type was varchar(500) |
| `campaign_description` | string | stg_dim_campaign.campaign_description | Passed through from the version's history row. | CAMPAIGN_DESCRIPTION | type was varchar |
| `campaign_type` | varchar(50) | stg_dim_campaign.campaign_type | Passed through from the version's history row. | CAMPAIGN_TYPE | type was varchar(100) |
| `campaign_category` | varchar(50) | stg_dim_campaign.campaign_category | Passed through from the version's history row. | CAMPAIGN_CATEGORY | type was varchar(100) |
| `campaign_objective` | varchar(255) | stg_dim_campaign.campaign_objective | Passed through from the version's history row. | CAMPAIGN_OBJECTIVE | type was varchar(100) |
| `start_date` | date | stg_dim_campaign.start_date | Passed through from the version's history row. | START_DATE | same |
| `end_date` | date | stg_dim_campaign.end_date | Passed through from the version's history row. | END_DATE | same |
| `is_active` | boolean | stg_dim_campaign.is_active | Passed through from the version's history row. | IS_ACTIVE | same |
| `is_evergreen` | boolean | stg_dim_campaign.is_evergreen | Passed through from the version's history row. | IS_EVERGREEN | same |
| `total_budget` | number(18,2) | stg_dim_campaign.total_budget | Passed through from the version's history row. | TOTAL_BUDGET | same |
| `budget_currency` | varchar(3) | stg_dim_campaign.budget_currency | Passed through from the version's history row. | BUDGET_CURRENCY | same |
| `target_impressions` | number(18,0) | stg_dim_campaign.target_impressions | Passed through from the version's history row. | TARGET_IMPRESSIONS | same |
| `target_clicks` | number(18,0) | stg_dim_campaign.target_clicks | Passed through from the version's history row. | TARGET_CLICKS | same |
| `target_conversions` | number(18,0) | stg_dim_campaign.target_conversions | Passed through from the version's history row. | TARGET_CONVERSIONS | same |
| `target_revenue` | number(18,2) | stg_dim_campaign.target_revenue | Passed through from the version's history row. | TARGET_REVENUE | same |
| `utm_campaign` | varchar(255) | stg_dim_campaign.utm_campaign | Passed through from the version's history row. | UTM_CAMPAIGN | same |
| `utm_source` | varchar(255) | stg_dim_campaign.utm_source | Passed through from the version's history row. | UTM_SOURCE | same |
| `utm_medium` | varchar(255) | stg_dim_campaign.utm_medium | Passed through from the version's history row. | UTM_MEDIUM | same |
| `tracking_code` | varchar(255) | stg_dim_campaign.tracking_code | Passed through from the version's history row. | TRACKING_CODE | same |
| `target_audience` | varchar(255) | stg_dim_campaign.target_audience | Passed through from the version's history row. | TARGET_AUDIENCE | type was varchar |
| `target_geography` | varchar(255) | stg_dim_campaign.target_geography | Passed through from the version's history row. | TARGET_GEOGRAPHY | type was variant |
| `target_age_range` | varchar(50) | stg_dim_campaign.target_age_range | Passed through from the version's history row. | TARGET_AGE_RANGE | same |
| `owner_employee_id` | varchar | stg_dim_campaign.owner_employee_id | Passed through from the version's history row. |  | new |
| `department` | varchar(100) | stg_dim_campaign.department | Passed through from the version's history row. | DEPARTMENT | same |
| `business_unit` | varchar(100) | stg_dim_campaign.business_unit | Passed through from the version's history row. | BUSINESS_UNIT | same |
| `primary_platform` | varchar(100) | stg_dim_campaign.primary_platform | Passed through from the version's history row. | PRIMARY_PLATFORM | type was varchar(50) |
| `platforms` | variant | stg_dim_campaign.platforms | Passed through from the version's history row. | PLATFORMS | same |
| `is_high_priority` | boolean | stg_dim_campaign.is_high_priority | Passed through from the version's history row. | IS_HIGH_PRIORITY | same |
| `campaign_tags` | variant | stg_dim_campaign.campaign_tags | Passed through from the version's history row. | CAMPAIGN_TAGS | same |
| `record_created_timestamp` | timestamp_ntz | stg_dim_campaign.record_created_timestamp | Passed through from the version's history row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_campaign.record_updated_timestamp | Passed through from the version's history row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(100) | stg_dim_campaign.source_system | Passed through from the version's history row. | SOURCE_SYSTEM | type was varchar(50) |
| `batch_id` | varchar | stg_dim_campaign.batch_id | Passed through from the version's history row. | BATCH_ID | type was number(38,0) |

## dim_channel

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `channel_key` | varchar | derived | md5 of the business key (channel_code); -1 when any part is null. | CHANNEL_KEY | was a number; now a text hash |
| `load_timestamp` | timestamp_ntz | stg_dim_channel.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_dim_channel.is_deleted | Passed through from the latest row. |  | new |
| `channel_code` | varchar(30) | stg_dim_channel.channel_code | Passed through from the latest row. | CHANNEL_CODE | same |
| `channel_name` | varchar(100) | stg_dim_channel.channel_name | Passed through from the latest row. | CHANNEL_NAME | same |
| `channel_group` | varchar(100) | stg_dim_channel.channel_group | Passed through from the latest row. | CHANNEL_GROUP | same |
| `description` | string | stg_dim_channel.description | Passed through from the latest row. | DESCRIPTION | same |
| `is_active` | boolean | stg_dim_channel.is_active | Passed through from the latest row. | IS_ACTIVE | same |
| `created_source_system` | varchar(50) | stg_dim_channel.created_source_system | Passed through from the latest row. | CREATED_SOURCE_SYSTEM | same |
| `record_created_timestamp` | timestamp_ntz | stg_dim_channel.record_created_timestamp | Passed through from the latest row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_channel.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |
| `created_by` | varchar(100) | stg_dim_channel.created_by | Passed through from the latest row. | CREATED_BY | same |
| `updated_by` | varchar(100) | stg_dim_channel.updated_by | Passed through from the latest row. | UPDATED_BY | same |
| `source_system` | varchar(50) | stg_dim_channel.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_dim_channel.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## dim_currency

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `currency_key` | varchar | derived | md5 of the version's row key and its valid_from. | CURRENCY_KEY | was a number; now a text hash |
| `currency_durable_key` | varchar | derived | md5 of the business key (currency_code). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. | IS_CURRENT | same |
| `effective_from_date` | date | derived | Date of valid_from. | EFFECTIVE_FROM_DATE | same |
| `effective_to_date` | date | derived | Day before valid_to; null while current. | EFFECTIVE_TO_DATE | same |
| `md5_hash` | varchar | derived | The history table's hash_diff. | MD5_HASH | type was varchar(32) |
| `load_timestamp` | timestamp_ntz | stg_dim_currency.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_currency.is_deleted | Passed through from the version's history row. |  | new |
| `currency_code` | varchar(3) | stg_dim_currency.currency_code | Passed through from the version's history row. | CURRENCY_CODE | same |
| `currency_name` | varchar(100) | stg_dim_currency.currency_name | Passed through from the version's history row. | CURRENCY_NAME | same |
| `currency_symbol` | varchar(10) | stg_dim_currency.currency_symbol | Passed through from the version's history row. | CURRENCY_SYMBOL | same |
| `decimal_places` | number(1,0) | stg_dim_currency.decimal_places | Passed through from the version's history row. | DECIMAL_PLACES | same |
| `minor_unit_name` | varchar(50) | stg_dim_currency.minor_unit_name | Passed through from the version's history row. | MINOR_UNIT_NAME | same |
| `exchange_rate_to_usd` | number(18,10) | stg_dim_currency.exchange_rate_to_usd | Passed through from the version's history row. | EXCHANGE_RATE_TO_USD | same |
| `exchange_rate_from_usd` | number(18,10) | stg_dim_currency.exchange_rate_from_usd | Passed through from the version's history row. | EXCHANGE_RATE_FROM_USD | same |
| `exchange_rate_source` | varchar(100) | stg_dim_currency.exchange_rate_source | Passed through from the version's history row. | EXCHANGE_RATE_SOURCE | same |
| `exchange_rate_date` | date | stg_dim_currency.exchange_rate_date | Passed through from the version's history row. | EXCHANGE_RATE_DATE | same |
| `primary_country_code` | varchar(3) | stg_dim_currency.primary_country_code | Passed through from the version's history row. | PRIMARY_COUNTRY_CODE | same |
| `primary_country_name` | varchar(100) | stg_dim_currency.primary_country_name | Passed through from the version's history row. | PRIMARY_COUNTRY_NAME | same |
| `region` | varchar(100) | stg_dim_currency.region | Passed through from the version's history row. | REGION | type was varchar(50) |
| `countries_used` | variant | stg_dim_currency.countries_used | Passed through from the version's history row. | COUNTRIES_USED | same |
| `is_active` | boolean | stg_dim_currency.is_active | Passed through from the version's history row. | IS_ACTIVE | same |
| `is_base_currency` | boolean | stg_dim_currency.is_base_currency | Passed through from the version's history row. | IS_BASE_CURRENCY | same |
| `is_cryptocurrency` | boolean | stg_dim_currency.is_cryptocurrency | Passed through from the version's history row. | IS_CRYPTOCURRENCY | same |
| `is_freely_convertible` | boolean | stg_dim_currency.is_freely_convertible | Passed through from the version's history row. | IS_FREELY_CONVERTIBLE | same |
| `is_pegged` | boolean | stg_dim_currency.is_pegged | Passed through from the version's history row. | IS_PEGGED | same |
| `pegged_to_currency_code` | varchar(3) | stg_dim_currency.pegged_to_currency_code | Passed through from the version's history row. | PEGGED_TO_CURRENCY_CODE | same |
| `symbol_position` | varchar(10) | stg_dim_currency.symbol_position | Passed through from the version's history row. | SYMBOL_POSITION | type was varchar(20) |
| `thousands_separator` | varchar(5) | stg_dim_currency.thousands_separator | Passed through from the version's history row. | THOUSANDS_SEPARATOR | same |
| `decimal_separator` | varchar(5) | stg_dim_currency.decimal_separator | Passed through from the version's history row. | DECIMAL_SEPARATOR | same |
| `record_created_timestamp` | timestamp_ntz | stg_dim_currency.record_created_timestamp | Passed through from the version's history row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_currency.record_updated_timestamp | Passed through from the version's history row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(100) | stg_dim_currency.source_system | Passed through from the version's history row. | SOURCE_SYSTEM | type was varchar(50) |
| `batch_id` | varchar | stg_dim_currency.batch_id | Passed through from the version's history row. | BATCH_ID | type was number(38,0) |

## dim_date

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `date_key` | number(8,0) | model SQL | See the model SQL. | DATE_KEY | same |
| `day_of_month` | number(2,0) | model SQL | See the model SQL. | DAY_OF_MONTH | same |
| `day_of_week` | number(1,0) | model SQL | See the model SQL. | DAY_OF_WEEK | same |
| `day_name` | varchar(10) | model SQL | See the model SQL. | DAY_NAME | same |
| `day_name_short` | varchar(3) | model SQL | See the model SQL. | DAY_NAME_SHORT | same |
| `day_of_year` | number(3,0) | model SQL | See the model SQL. | DAY_OF_YEAR | same |
| `week_of_year` | integer | model SQL | See the model SQL. | WEEK_OF_YEAR | type was number(2,0) |
| `week_start_date` | date | model SQL | See the model SQL. | WEEK_START_DATE | same |
| `week_end_date` | date | model SQL | See the model SQL. | WEEK_END_DATE | same |
| `month_number` | number(2,0) | model SQL | See the model SQL. | MONTH_NUMBER | same |
| `month_name` | varchar(10) | model SQL | See the model SQL. | MONTH_NAME | same |
| `month_name_short` | varchar(3) | model SQL | See the model SQL. | MONTH_NAME_SHORT | same |
| `month_start_date` | date | model SQL | See the model SQL. | MONTH_START_DATE | same |
| `month_end_date` | date | model SQL | See the model SQL. | MONTH_END_DATE | same |
| `days_in_month` | integer | model SQL | See the model SQL. | DAYS_IN_MONTH | type was number(2,0) |
| `quarter_number` | integer | model SQL | See the model SQL. | QUARTER_NUMBER | type was number(1,0) |
| `quarter_name` | varchar | model SQL | See the model SQL. | QUARTER_NAME | type was varchar(2) |
| `quarter_start_date` | date | model SQL | See the model SQL. | QUARTER_START_DATE | same |
| `quarter_end_date` | date | model SQL | See the model SQL. | QUARTER_END_DATE | same |
| `year` | number(4,0) | model SQL | See the model SQL. | YEAR | same |
| `year_month` | number(6,0) | model SQL | See the model SQL. | YEAR_MONTH | same |
| `year_quarter` | varchar | model SQL | See the model SQL. | YEAR_QUARTER | type was varchar(7) |
| `fiscal_quarter` | integer | model SQL | See the model SQL. | FISCAL_QUARTER | type was number(1,0) |
| `fiscal_month` | integer | model SQL | See the model SQL. | FISCAL_MONTH | type was number(2,0) |
| `fiscal_week` | integer | model SQL | See the model SQL. | FISCAL_WEEK | type was number(2,0) |
| `retail_quarter` | integer | model SQL | See the model SQL. |  | new |
| `retail_period` |  | model SQL | See the model SQL. |  | new |
| `retail_year_start_date` |  | model SQL | See the model SQL. |  | new |
| `is_weekend` | boolean | model SQL | See the model SQL. | IS_WEEKEND | same |
| `is_weekday` | boolean | model SQL | See the model SQL. | IS_WEEKDAY | same |
| `is_holiday` | boolean | model SQL | See the model SQL. | IS_HOLIDAY | same |
| `is_business_day` | boolean | model SQL | See the model SQL. | IS_BUSINESS_DAY | same |
| `is_current_day` | boolean | model SQL | See the model SQL. | IS_CURRENT_DAY | same |
| `is_current_week` | date | model SQL | See the model SQL. | IS_CURRENT_WEEK | type was boolean |
| `is_current_month` | date | model SQL | See the model SQL. | IS_CURRENT_MONTH | type was boolean |
| `is_current_quarter` | date | model SQL | See the model SQL. | IS_CURRENT_QUARTER | type was boolean |
| `is_current_year` | integer | model SQL | See the model SQL. | IS_CURRENT_YEAR | type was boolean |
| `season` | varchar(10) | model SQL | See the model SQL. | SEASON | same |

## dim_device

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `device_key` | varchar | derived | md5 of the business key (device_id); -1 when any part is null. | DEVICE_KEY | was a number; now a text hash |
| `load_timestamp` | timestamp_ntz | stg_dim_device.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_dim_device.is_deleted | Passed through from the latest row. |  | new |
| `device_id` | varchar | stg_dim_device.device_id | Passed through from the latest row. | DEVICE_ID | type was varchar(50) |
| `device_type` | varchar(50) | stg_dim_device.device_type | Passed through from the latest row. | DEVICE_TYPE | same |
| `platform` | varchar(50) | stg_dim_device.platform | Passed through from the latest row. | PLATFORM | same |
| `browser` | varchar(100) | stg_dim_device.browser | Passed through from the latest row. | BROWSER | type was varchar(50) |
| `app_version` | varchar(50) | stg_dim_device.app_version | Passed through from the latest row. | APP_VERSION | same |
| `os_version` | varchar(100) | stg_dim_device.os_version | Passed through from the latest row. | OS_VERSION | type was varchar(50) |
| `is_shared` | boolean | stg_dim_device.is_shared | Passed through from the latest row. | IS_SHARED | same |
| `first_seen_timestamp` | timestamp_ntz | stg_dim_device.first_seen_timestamp | Passed through from the latest row. | FIRST_SEEN_TIMESTAMP | same |
| `last_seen_timestamp` | timestamp_ntz | stg_dim_device.last_seen_timestamp | Passed through from the latest row. | LAST_SEEN_TIMESTAMP | same |
| `created_by` | varchar(100) | stg_dim_device.created_by | Passed through from the latest row. | CREATED_BY | same |
| `updated_by` | varchar(100) | stg_dim_device.updated_by | Passed through from the latest row. | UPDATED_BY | same |
| `record_created_timestamp` | timestamp_ntz | stg_dim_device.record_created_timestamp | Passed through from the latest row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_device.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(100) | stg_dim_device.source_system | Passed through from the latest row. | SOURCE_SYSTEM | type was varchar(50) |
| `batch_id` | varchar | stg_dim_device.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## dim_employee

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `employee_key` | varchar | derived | md5 of the version's row key and its valid_from. | EMPLOYEE_KEY | was a number; now a text hash |
| `employee_durable_key` | varchar | derived | md5 of the business key (employee_id). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. | IS_CURRENT | same |
| `effective_from_date` | date | derived | Date of valid_from. | EFFECTIVE_FROM_DATE | same |
| `effective_to_date` | date | derived | Day before valid_to; null while current. | EFFECTIVE_TO_DATE | same |
| `md5_hash` | varchar | derived | The history table's hash_diff. | MD5_HASH | type was varchar(32) |
| `org_unit_key` | varchar | derived | Hash of feed org_unit_id finds the `dim_org_unit` current version; -1 when it has not arrived. |  | new |
| `location_key` | varchar | derived | Hash of feed location_id finds the `dim_location` current version; -1 when it has not arrived. | LOCATION_KEY | was a number; now a text hash |
| `manager_employee_key` | varchar | derived | Hash of feed manager_employee_id gives the parent's durable key. | MANAGER_EMPLOYEE_KEY | was a number; now a text hash |
| `load_timestamp` | timestamp_ntz | stg_dim_employee.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_employee.is_deleted | Passed through from the version's history row. |  | new |
| `employee_id` | varchar | stg_dim_employee.employee_id | Passed through from the version's history row. | EMPLOYEE_ID | type was varchar(50) |
| `first_name` | varchar(100) | stg_dim_employee.first_name | Passed through from the version's history row. | FIRST_NAME | same |
| `last_name` | varchar(100) | stg_dim_employee.last_name | Passed through from the version's history row. | LAST_NAME | same |
| `full_name` | varchar(300) | stg_dim_employee.full_name | Passed through from the version's history row. | FULL_NAME | type was varchar(200) |
| `email_address` | varchar(255) | stg_dim_employee.email_address | Passed through from the version's history row. | EMAIL_ADDRESS | same |
| `phone_number` | varchar(30) | stg_dim_employee.phone_number | Passed through from the version's history row. | PHONE_NUMBER | same |
| `hire_date` | date | stg_dim_employee.hire_date | Passed through from the version's history row. | HIRE_DATE | same |
| `termination_date` | date | stg_dim_employee.termination_date | Passed through from the version's history row. | TERMINATION_DATE | same |
| `employment_status` | varchar(50) | stg_dim_employee.employment_status | Passed through from the version's history row. | EMPLOYMENT_STATUS | type was varchar(20) |
| `employee_type` | varchar(50) | stg_dim_employee.employee_type | Passed through from the version's history row. | EMPLOYEE_TYPE | type was varchar(20) |
| `job_title` | varchar(200) | stg_dim_employee.job_title | Passed through from the version's history row. | JOB_TITLE | type was varchar(100) |
| `job_family` | varchar(100) | stg_dim_employee.job_family | Passed through from the version's history row. | JOB_FAMILY | same |
| `department` | varchar(100) | stg_dim_employee.department | Passed through from the version's history row. | DEPARTMENT | same |
| `location_id` | varchar | stg_dim_employee.location_id | Passed through from the version's history row. |  | new |
| `manager_employee_id` | varchar | stg_dim_employee.manager_employee_id | Passed through from the version's history row. | MANAGER_EMPLOYEE_ID | type was varchar(50) |
| `org_unit_id` | varchar | stg_dim_employee.org_unit_id | Passed through from the version's history row. |  | new |
| `hourly_rate` | number(10,2) | stg_dim_employee.hourly_rate | Passed through from the version's history row. | HOURLY_RATE | same |
| `annual_salary` | number(12,2) | stg_dim_employee.annual_salary | Passed through from the version's history row. | ANNUAL_SALARY | same |
| `is_union_member` | boolean | stg_dim_employee.is_union_member | Passed through from the version's history row. | IS_UNION_MEMBER | same |
| `certifications` | variant | stg_dim_employee.certifications | Passed through from the version's history row. | CERTIFICATIONS | type was string |
| `shift_preference` | varchar(50) | stg_dim_employee.shift_preference | Passed through from the version's history row. | SHIFT_PREFERENCE | same |
| `gender` | varchar(20) | stg_dim_employee.gender | Passed through from the version's history row. | GENDER | same |
| `record_created_timestamp` | timestamp_ntz | stg_dim_employee.record_created_timestamp | Passed through from the version's history row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_employee.record_updated_timestamp | Passed through from the version's history row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(100) | stg_dim_employee.source_system | Passed through from the version's history row. | SOURCE_SYSTEM | type was varchar(50) |
| `batch_id` | varchar | stg_dim_employee.batch_id | Passed through from the version's history row. | BATCH_ID | type was number(38,0) |

## dim_legal_entity

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `legal_entity_key` | varchar | derived | md5 of the version's row key and its valid_from. |  | new |
| `legal_entity_durable_key` | varchar | derived | md5 of the business key (legal_entity_id). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. |  | new |
| `effective_from_date` | date | derived | Date of valid_from. |  | new |
| `effective_to_date` | date | derived | Day before valid_to; null while current. |  | new |
| `md5_hash` | varchar | derived | The history table's hash_diff. |  | new |
| `functional_currency_key` | varchar | derived | Hash of feed functional_currency_code finds the `dim_currency` current version; -1 when it has not arrived. |  | new |
| `parent_legal_entity_key` | varchar | derived | Hash of feed parent_legal_entity_id gives the parent's durable key. |  | new |
| `load_timestamp` | timestamp_ntz | stg_dim_legal_entity.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_legal_entity.is_deleted | Passed through from the version's history row. |  | new |
| `legal_entity_id` | varchar | stg_dim_legal_entity.legal_entity_id | Passed through from the version's history row. |  | new |
| `legal_entity_code` | varchar(50) | stg_dim_legal_entity.legal_entity_code | Passed through from the version's history row. |  | new |
| `legal_entity_name` | varchar(255) | stg_dim_legal_entity.legal_entity_name | Passed through from the version's history row. |  | new |
| `registered_name` | varchar(255) | stg_dim_legal_entity.registered_name | Passed through from the version's history row. |  | new |
| `entity_type` | varchar(50) | stg_dim_legal_entity.entity_type | Passed through from the version's history row. |  | new |
| `parent_legal_entity_id` | varchar | stg_dim_legal_entity.parent_legal_entity_id | Passed through from the version's history row. |  | new |
| `country_code` | varchar(2) | stg_dim_legal_entity.country_code | Passed through from the version's history row. |  | new |
| `functional_currency_code` | varchar(3) | stg_dim_legal_entity.functional_currency_code | Passed through from the version's history row. |  | new |
| `consolidation_method` | varchar(50) | stg_dim_legal_entity.consolidation_method | Passed through from the version's history row. |  | new |
| `ownership_pct` | number(7,4) | stg_dim_legal_entity.ownership_pct | Passed through from the version's history row. |  | new |
| `is_elimination_entity` | boolean | stg_dim_legal_entity.is_elimination_entity | Passed through from the version's history row. |  | new |
| `fiscal_year_start_month` | number(2,0) | stg_dim_legal_entity.fiscal_year_start_month | Passed through from the version's history row. |  | new |
| `tax_registration_number` | varchar(100) | stg_dim_legal_entity.tax_registration_number | Passed through from the version's history row. |  | new |
| `company_registration_number` | varchar(100) | stg_dim_legal_entity.company_registration_number | Passed through from the version's history row. |  | new |
| `is_active` | boolean | stg_dim_legal_entity.is_active | Passed through from the version's history row. |  | new |
| `start_date` | date | stg_dim_legal_entity.start_date | Passed through from the version's history row. |  | new |
| `end_date` | date | stg_dim_legal_entity.end_date | Passed through from the version's history row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_dim_legal_entity.record_created_timestamp | Passed through from the version's history row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_legal_entity.record_updated_timestamp | Passed through from the version's history row. |  | staging only |
| `source_system` | varchar(100) | stg_dim_legal_entity.source_system | Passed through from the version's history row. |  | staging only |
| `batch_id` | varchar | stg_dim_legal_entity.batch_id | Passed through from the version's history row. |  | staging only |

## dim_location

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `location_key` | varchar | derived | md5 of the version's row key and its valid_from. | LOCATION_KEY | was a number; now a text hash |
| `location_durable_key` | varchar | derived | md5 of the business key (location_id). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. | IS_CURRENT | same |
| `effective_from_date` | date | derived | Date of valid_from. | EFFECTIVE_FROM_DATE | same |
| `effective_to_date` | date | derived | Day before valid_to; null while current. | EFFECTIVE_TO_DATE | same |
| `md5_hash` | varchar | derived | The history table's hash_diff. | MD5_HASH | type was varchar(32) |
| `legal_entity_key` | varchar | derived | Hash of feed legal_entity_id finds the `dim_legal_entity` current version; -1 when it has not arrived. |  | new |
| `load_timestamp` | timestamp_ntz | stg_dim_location.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_location.is_deleted | Passed through from the version's history row. |  | new |
| `location_id` | varchar | stg_dim_location.location_id | Passed through from the version's history row. | LOCATION_ID | type was varchar(50) |
| `location_name` | varchar(255) | stg_dim_location.location_name | Passed through from the version's history row. | LOCATION_NAME | same |
| `location_type` | varchar(50) | stg_dim_location.location_type | Passed through from the version's history row. | LOCATION_TYPE | same |
| `capacity` | number(18,2) | stg_dim_location.capacity | Passed through from the version's history row. |  | new |
| `capacity_unit` | varchar(30) | stg_dim_location.capacity_unit | Passed through from the version's history row. |  | new |
| `legal_entity_id` | varchar | stg_dim_location.legal_entity_id | Passed through from the version's history row. |  | new |
| `cost_center_id` | varchar | stg_dim_location.cost_center_id | Passed through from the version's history row. |  | new |
| `brand` | varchar(100) | stg_dim_location.brand | Passed through from the version's history row. | BRAND | same |
| `address_line_1` | varchar(255) | stg_dim_location.address_line_1 | Passed through from the version's history row. | ADDRESS_LINE_1 | same |
| `city` | varchar(100) | stg_dim_location.city | Passed through from the version's history row. | CITY | same |
| `state_province` | varchar(100) | stg_dim_location.state_province | Passed through from the version's history row. | STATE_PROVINCE | same |
| `postal_code` | varchar(20) | stg_dim_location.postal_code | Passed through from the version's history row. | POSTAL_CODE | same |
| `country_code` | varchar(3) | stg_dim_location.country_code | Passed through from the version's history row. | COUNTRY_CODE | same |
| `latitude` | number(10,7) | stg_dim_location.latitude | Passed through from the version's history row. | LATITUDE | same |
| `longitude` | number(10,7) | stg_dim_location.longitude | Passed through from the version's history row. | LONGITUDE | same |
| `region` | varchar(100) | stg_dim_location.region | Passed through from the version's history row. | REGION | same |
| `district` | varchar(100) | stg_dim_location.district | Passed through from the version's history row. | DISTRICT | same |
| `market` | varchar(100) | stg_dim_location.market | Passed through from the version's history row. | MARKET | same |
| `site_manager` | varchar(200) | stg_dim_location.site_manager | Passed through from the version's history row. |  | new |
| `opening_date` | date | stg_dim_location.opening_date | Passed through from the version's history row. | OPENING_DATE | same |
| `closing_date` | date | stg_dim_location.closing_date | Passed through from the version's history row. | CLOSING_DATE | same |
| `is_active` | boolean | stg_dim_location.is_active | Passed through from the version's history row. | IS_ACTIVE | same |
| `square_footage` | number(8,0) | stg_dim_location.square_footage | Passed through from the version's history row. | SQUARE_FOOTAGE | same |
| `weekday_open_time` | time | stg_dim_location.weekday_open_time | Passed through from the version's history row. | WEEKDAY_OPEN_TIME | same |
| `weekday_close_time` | time | stg_dim_location.weekday_close_time | Passed through from the version's history row. | WEEKDAY_CLOSE_TIME | same |
| `weekend_open_time` | time | stg_dim_location.weekend_open_time | Passed through from the version's history row. | WEEKEND_OPEN_TIME | same |
| `weekend_close_time` | time | stg_dim_location.weekend_close_time | Passed through from the version's history row. | WEEKEND_CLOSE_TIME | same |
| `location_tier` | varchar(50) | stg_dim_location.location_tier | Passed through from the version's history row. |  | new |
| `annual_revenue_target` | number(15,2) | stg_dim_location.annual_revenue_target | Passed through from the version's history row. | ANNUAL_REVENUE_TARGET | same |
| `record_created_timestamp` | timestamp_ntz | stg_dim_location.record_created_timestamp | Passed through from the version's history row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_location.record_updated_timestamp | Passed through from the version's history row. | RECORD_UPDATED_TIMESTAMP | same |
| `attributes` | variant | stg_dim_location.attributes | Passed through from the version's history row. |  | new |
| `source_system` | varchar(100) | stg_dim_location.source_system | Passed through from the version's history row. | SOURCE_SYSTEM | type was varchar(50) |
| `batch_id` | varchar | stg_dim_location.batch_id | Passed through from the version's history row. | BATCH_ID | type was number(38,0) |

## dim_org_unit

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `org_unit_key` | varchar | derived | md5 of the version's row key and its valid_from. |  | new |
| `org_unit_durable_key` | varchar | derived | md5 of the business key (org_unit_id). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. |  | new |
| `effective_from_date` | date | derived | Date of valid_from. |  | new |
| `effective_to_date` | date | derived | Day before valid_to; null while current. |  | new |
| `md5_hash` | varchar | derived | The history table's hash_diff. |  | new |
| `business_unit_key` | varchar | derived | Hash of feed business_unit_id matches `dim_business_unit.business_unit_key`; -1 when it has not arrived. |  | new |
| `parent_org_unit_key` | varchar | derived | Hash of feed parent_org_unit_id gives the parent's durable key. |  | new |
| `load_timestamp` | timestamp_ntz | stg_dim_org_unit.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_org_unit.is_deleted | Passed through from the version's history row. |  | new |
| `org_unit_id` | varchar | stg_dim_org_unit.org_unit_id | Passed through from the version's history row. |  | new |
| `parent_org_unit_id` | varchar | stg_dim_org_unit.parent_org_unit_id | Passed through from the version's history row. |  | new |
| `business_unit_id` | varchar | stg_dim_org_unit.business_unit_id | Passed through from the version's history row. |  | new |
| `org_unit_code` | varchar(50) | stg_dim_org_unit.org_unit_code | Passed through from the version's history row. |  | new |
| `org_unit_name` | varchar(255) | stg_dim_org_unit.org_unit_name | Passed through from the version's history row. |  | new |
| `org_unit_type` | varchar(50) | stg_dim_org_unit.org_unit_type | Passed through from the version's history row. |  | new |
| `cost_center_id` | varchar | stg_dim_org_unit.cost_center_id | Passed through from the version's history row. |  | new |
| `manager_employee_id` | varchar | stg_dim_org_unit.manager_employee_id | Passed through from the version's history row. |  | new |
| `is_active` | boolean | stg_dim_org_unit.is_active | Passed through from the version's history row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_dim_org_unit.record_created_timestamp | Passed through from the version's history row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_org_unit.record_updated_timestamp | Passed through from the version's history row. |  | staging only |
| `source_system` | varchar(50) | stg_dim_org_unit.source_system | Passed through from the version's history row. |  | staging only |
| `batch_id` | varchar | stg_dim_org_unit.batch_id | Passed through from the version's history row. |  | staging only |

## dim_payment_method

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `payment_method_key` | varchar | derived | md5 of the business key (payment_method_id); -1 when any part is null. | PAYMENT_METHOD_KEY | was a number; now a text hash |
| `load_timestamp` | timestamp_ntz | stg_dim_payment_method.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_dim_payment_method.is_deleted | Passed through from the latest row. |  | new |
| `payment_method_id` | varchar | stg_dim_payment_method.payment_method_id | Passed through from the latest row. | PAYMENT_METHOD_ID | type was varchar(50) |
| `payment_method_name` | varchar(100) | stg_dim_payment_method.payment_method_name | Passed through from the latest row. | PAYMENT_METHOD_NAME | type was varchar(255) |
| `payment_type` | varchar(50) | stg_dim_payment_method.payment_type | Passed through from the latest row. | PAYMENT_TYPE | same |
| `payment_category` | varchar(50) | stg_dim_payment_method.payment_category | Passed through from the latest row. | PAYMENT_CATEGORY | same |
| `payment_sub_type` | varchar(100) | stg_dim_payment_method.payment_sub_type | Passed through from the latest row. | PAYMENT_SUB_TYPE | same |
| `card_network` | varchar(50) | stg_dim_payment_method.card_network | Passed through from the latest row. | CARD_NETWORK | same |
| `card_type` | varchar(50) | stg_dim_payment_method.card_type | Passed through from the latest row. | CARD_TYPE | type was varchar(20) |
| `card_issuer_type` | varchar(50) | stg_dim_payment_method.card_issuer_type | Passed through from the latest row. | CARD_ISSUER_TYPE | same |
| `wallet_provider` | varchar(100) | stg_dim_payment_method.wallet_provider | Passed through from the latest row. | WALLET_PROVIDER | type was varchar(50) |
| `wallet_type` | varchar(50) | stg_dim_payment_method.wallet_type | Passed through from the latest row. | WALLET_TYPE | same |
| `is_digital` | boolean | stg_dim_payment_method.is_digital | Passed through from the latest row. | IS_DIGITAL | same |
| `is_contactless` | boolean | stg_dim_payment_method.is_contactless | Passed through from the latest row. | IS_CONTACTLESS | same |
| `is_card_present` | boolean | stg_dim_payment_method.is_card_present | Passed through from the latest row. | IS_CARD_PRESENT | same |
| `requires_3d_secure` | boolean | stg_dim_payment_method.requires_3d_secure | Passed through from the latest row. | REQUIRES_3D_SECURE | same |
| `is_instant` | boolean | stg_dim_payment_method.is_instant | Passed through from the latest row. | IS_INSTANT | same |
| `typical_settlement_days` | number(3,0) | stg_dim_payment_method.typical_settlement_days | Passed through from the latest row. | TYPICAL_SETTLEMENT_DAYS | same |
| `supports_refunds` | boolean | stg_dim_payment_method.supports_refunds | Passed through from the latest row. | SUPPORTS_REFUNDS | same |
| `supports_recurring` | boolean | stg_dim_payment_method.supports_recurring | Passed through from the latest row. | SUPPORTS_RECURRING | same |
| `supports_partial_payments` | boolean | stg_dim_payment_method.supports_partial_payments | Passed through from the latest row. | SUPPORTS_PARTIAL_PAYMENTS | same |
| `typical_merchant_fee_pct` | number(5,2) | stg_dim_payment_method.typical_merchant_fee_pct | Passed through from the latest row. | TYPICAL_MERCHANT_FEE_PCT | same |
| `typical_fixed_fee_usd` | number(10,2) | stg_dim_payment_method.typical_fixed_fee_usd | Passed through from the latest row. | TYPICAL_FIXED_FEE_USD | same |
| `interchange_rate_pct` | number(5,2) | stg_dim_payment_method.interchange_rate_pct | Passed through from the latest row. | INTERCHANGE_RATE_PCT | same |
| `fraud_risk_level` | varchar(20) | stg_dim_payment_method.fraud_risk_level | Passed through from the latest row. | FRAUD_RISK_LEVEL | same |
| `chargeback_risk_level` | varchar(20) | stg_dim_payment_method.chargeback_risk_level | Passed through from the latest row. | CHARGEBACK_RISK_LEVEL | same |
| `requires_cvv` | boolean | stg_dim_payment_method.requires_cvv | Passed through from the latest row. | REQUIRES_CVV | same |
| `requires_avs` | boolean | stg_dim_payment_method.requires_avs | Passed through from the latest row. | REQUIRES_AVS | same |
| `supported_regions` | variant | stg_dim_payment_method.supported_regions | Passed through from the latest row. | SUPPORTED_REGIONS | same |
| `primary_region` | varchar(100) | stg_dim_payment_method.primary_region | Passed through from the latest row. | PRIMARY_REGION | type was varchar(50) |
| `is_global` | boolean | stg_dim_payment_method.is_global | Passed through from the latest row. | IS_GLOBAL | same |
| `is_active` | boolean | stg_dim_payment_method.is_active | Passed through from the latest row. | IS_ACTIVE | same |
| `is_preferred` | boolean | stg_dim_payment_method.is_preferred | Passed through from the latest row. | IS_PREFERRED | same |
| `activation_date` | date | stg_dim_payment_method.activation_date | Passed through from the latest row. | ACTIVATION_DATE | same |
| `deactivation_date` | date | stg_dim_payment_method.deactivation_date | Passed through from the latest row. | DEACTIVATION_DATE | same |
| `gateway_provider` | varchar(100) | stg_dim_payment_method.gateway_provider | Passed through from the latest row. | GATEWAY_PROVIDER | same |
| `gateway_method_code` | varchar(100) | stg_dim_payment_method.gateway_method_code | Passed through from the latest row. | GATEWAY_METHOD_CODE | type was varchar(50) |
| `record_created_timestamp` | timestamp_ntz | stg_dim_payment_method.record_created_timestamp | Passed through from the latest row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_payment_method.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(100) | stg_dim_payment_method.source_system | Passed through from the latest row. | SOURCE_SYSTEM | type was varchar(50) |
| `batch_id` | varchar | stg_dim_payment_method.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## dim_promotion

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `promotion_key` | varchar | derived | md5 of the version's row key and its valid_from. | PROMOTION_KEY | was a number; now a text hash |
| `promotion_durable_key` | varchar | derived | md5 of the business key (promotion_id). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. | IS_CURRENT | same |
| `effective_from_date` | date | derived | Date of valid_from. | EFFECTIVE_FROM_DATE | same |
| `effective_to_date` | date | derived | Day before valid_to; null while current. | EFFECTIVE_TO_DATE | same |
| `md5_hash` | varchar | derived | The history table's hash_diff. | MD5_HASH | type was varchar(32) |
| `channel_key` | varchar | derived | Hash of feed channel_id matches `dim_channel.channel_key`; -1 when it has not arrived. | CHANNEL_KEY | was a number; now a text hash |
| `load_timestamp` | timestamp_ntz | stg_dim_promotion.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_promotion.is_deleted | Passed through from the version's history row. |  | new |
| `promotion_id` | varchar | stg_dim_promotion.promotion_id | Passed through from the version's history row. | PROMOTION_ID | type was varchar(50) |
| `promotion_name` | varchar(255) | stg_dim_promotion.promotion_name | Passed through from the version's history row. | PROMOTION_NAME | same |
| `promotion_description` | string | stg_dim_promotion.promotion_description | Passed through from the version's history row. | PROMOTION_DESCRIPTION | same |
| `promotion_type` | varchar(50) | stg_dim_promotion.promotion_type | Passed through from the version's history row. | PROMOTION_TYPE | same |
| `promotion_category` | varchar(50) | stg_dim_promotion.promotion_category | Passed through from the version's history row. | PROMOTION_CATEGORY | same |
| `promotion_subtype` | varchar(50) | stg_dim_promotion.promotion_subtype | Passed through from the version's history row. | PROMOTION_SUBTYPE | same |
| `start_date` | date | stg_dim_promotion.start_date | Passed through from the version's history row. | START_DATE | same |
| `end_date` | date | stg_dim_promotion.end_date | Passed through from the version's history row. | END_DATE | same |
| `promotion_status` | varchar(20) | stg_dim_promotion.promotion_status | Passed through from the version's history row. | PROMOTION_STATUS | same |
| `stacking_allowed` | boolean | stg_dim_promotion.stacking_allowed | Passed through from the version's history row. | STACKING_ALLOWED | same |
| `max_uses_per_customer` | number(5,0) | stg_dim_promotion.max_uses_per_customer | Passed through from the version's history row. | MAX_USES_PER_CUSTOMER | same |
| `max_global_uses` | number(12,0) | stg_dim_promotion.max_global_uses | Passed through from the version's history row. | MAX_GLOBAL_USES | same |
| `minimum_order_amount` | number(12,2) | stg_dim_promotion.minimum_order_amount | Passed through from the version's history row. | MINIMUM_ORDER_AMOUNT | same |
| `channel_id` | varchar | stg_dim_promotion.channel_id | Passed through from the version's history row. |  | new |
| `data_quality_score` | number(5,2) | stg_dim_promotion.data_quality_score | Passed through from the version's history row. | DATA_QUALITY_SCORE | same |
| `created_by` | varchar(100) | stg_dim_promotion.created_by | Passed through from the version's history row. | CREATED_BY | same |
| `updated_by` | varchar(100) | stg_dim_promotion.updated_by | Passed through from the version's history row. | UPDATED_BY | same |
| `record_created_timestamp` | timestamp_ntz | stg_dim_promotion.record_created_timestamp | Passed through from the version's history row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_promotion.record_updated_timestamp | Passed through from the version's history row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(50) | stg_dim_promotion.source_system | Passed through from the version's history row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_dim_promotion.batch_id | Passed through from the version's history row. | BATCH_ID | type was number(38,0) |

## dim_source_id

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `source_id_key` | varchar | derived | md5 of the business key (entity, source_system, source_id_type, source_id); -1 when any part is null. |  | new |
| `load_timestamp` | timestamp_ntz | stg_dim_source_id.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_dim_source_id.is_deleted | Passed through from the latest row. |  | new |
| `entity` | varchar(100) | stg_dim_source_id.entity | Passed through from the latest row. |  | new |
| `source_system` | varchar(100) | stg_dim_source_id.source_system | Passed through from the latest row. |  | new |
| `source_id_type` | varchar(100) | stg_dim_source_id.source_id_type | Passed through from the latest row. |  | new |
| `source_id` | varchar | stg_dim_source_id.source_id | Passed through from the latest row. |  | new |
| `entity_id` | varchar | stg_dim_source_id.entity_id | Passed through from the latest row. |  | new |
| `is_primary` | boolean | stg_dim_source_id.is_primary | Passed through from the latest row. |  | new |
| `first_seen_timestamp` | timestamp_ntz | stg_dim_source_id.first_seen_timestamp | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_dim_source_id.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_source_id.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_dim_source_id.batch_id | Passed through from the latest row. |  | staging only |

## dim_time

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `time_key` | number(6,0) | model SQL | See the model SQL. | TIME_KEY | same |
| `full_time` | time | model SQL | See the model SQL. | FULL_TIME | same |
| `hour_24` | number(2,0) | model SQL | See the model SQL. | HOUR_24 | same |
| `hour_12` | number(2,0) | model SQL | See the model SQL. | HOUR_12 | same |
| `minute` | number(2,0) | model SQL | See the model SQL. | MINUTE | same |
| `second` | number(2,0) | model SQL | See the model SQL. | SECOND | same |
| `am_pm` | varchar(2) | model SQL | See the model SQL. | AM_PM | same |
| `daypart` | varchar(20) | model SQL | See the model SQL. | DAYPART | same |
| `hour_description` | varchar | model SQL | See the model SQL. | HOUR_DESCRIPTION | type was varchar(50) |
| `is_peak_hour` | boolean | model SQL | See the model SQL. | IS_PEAK_HOUR | same |
| `is_breakfast_hours` | boolean | model SQL | See the model SQL. | IS_BREAKFAST_HOURS | same |
| `is_lunch_hours` | boolean | model SQL | See the model SQL. | IS_LUNCH_HOURS | same |
| `is_dinner_hours` | boolean | model SQL | See the model SQL. | IS_DINNER_HOURS | same |
| `shift` | varchar(20) | model SQL | See the model SQL. | SHIFT | same |

## dim_vendor

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `vendor_key` | varchar | derived | md5 of the version's row key and its valid_from. | VENDOR_KEY | was a number; now a text hash |
| `vendor_durable_key` | varchar | derived | md5 of the business key (vendor_id). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. | IS_CURRENT | same |
| `effective_from_date` | date | derived | Date of valid_from. | EFFECTIVE_FROM_DATE | same |
| `effective_to_date` | date | derived | Day before valid_to; null while current. | EFFECTIVE_TO_DATE | same |
| `md5_hash` | varchar | derived | The history table's hash_diff. | MD5_HASH | type was varchar(32) |
| `load_timestamp` | timestamp_ntz | stg_dim_vendor.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_vendor.is_deleted | Passed through from the version's history row. |  | new |
| `vendor_id` | varchar | stg_dim_vendor.vendor_id | Passed through from the version's history row. | VENDOR_ID | type was varchar(50) |
| `vendor_name` | varchar(255) | stg_dim_vendor.vendor_name | Passed through from the version's history row. | VENDOR_NAME | same |
| `vendor_type` | varchar(50) | stg_dim_vendor.vendor_type | Passed through from the version's history row. | VENDOR_TYPE | same |
| `status` | varchar(30) | stg_dim_vendor.status | Passed through from the version's history row. | STATUS | type was varchar(20) |
| `tax_id` | varchar | stg_dim_vendor.tax_id | Passed through from the version's history row. | TAX_ID | type was varchar(50) |
| `contact_name` | varchar(200) | stg_dim_vendor.contact_name | Passed through from the version's history row. | CONTACT_NAME | type was varchar(100) |
| `contact_email` | varchar(255) | stg_dim_vendor.contact_email | Passed through from the version's history row. | CONTACT_EMAIL | same |
| `contact_phone` | varchar(30) | stg_dim_vendor.contact_phone | Passed through from the version's history row. | CONTACT_PHONE | same |
| `address_line_1` | varchar(255) | stg_dim_vendor.address_line_1 | Passed through from the version's history row. | ADDRESS_LINE_1 | same |
| `address_line_2` | varchar(255) | stg_dim_vendor.address_line_2 | Passed through from the version's history row. | ADDRESS_LINE_2 | same |
| `city` | varchar(100) | stg_dim_vendor.city | Passed through from the version's history row. | CITY | same |
| `state_province` | varchar(100) | stg_dim_vendor.state_province | Passed through from the version's history row. | STATE_PROVINCE | same |
| `postal_code` | varchar(20) | stg_dim_vendor.postal_code | Passed through from the version's history row. | POSTAL_CODE | same |
| `country_code` | varchar(3) | stg_dim_vendor.country_code | Passed through from the version's history row. | COUNTRY_CODE | same |
| `payment_terms` | varchar(50) | stg_dim_vendor.payment_terms | Passed through from the version's history row. | PAYMENT_TERMS | same |
| `lead_time_days` | number(4,0) | stg_dim_vendor.lead_time_days | Passed through from the version's history row. | LEAD_TIME_DAYS | same |
| `min_order_amount` | number(12,2) | stg_dim_vendor.min_order_amount | Passed through from the version's history row. | MIN_ORDER_AMOUNT | same |
| `certifications` | variant | stg_dim_vendor.certifications | Passed through from the version's history row. | CERTIFICATIONS | type was string |
| `preferred_vendor_flag` | boolean | stg_dim_vendor.preferred_vendor_flag | Passed through from the version's history row. | PREFERRED_VENDOR_FLAG | same |
| `risk_rating` | varchar(20) | stg_dim_vendor.risk_rating | Passed through from the version's history row. | RISK_RATING | type was number(3,0) |
| `vendor_rating` | number(3,2) | stg_dim_vendor.vendor_rating | Passed through from the version's history row. | VENDOR_RATING | same |
| `spend_category` | varchar(100) | stg_dim_vendor.spend_category | Passed through from the version's history row. | SPEND_CATEGORY | same |
| `record_created_timestamp` | timestamp_ntz | stg_dim_vendor.record_created_timestamp | Passed through from the version's history row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_vendor.record_updated_timestamp | Passed through from the version's history row. | RECORD_UPDATED_TIMESTAMP | same |
| `attributes` | variant | stg_dim_vendor.attributes | Passed through from the version's history row. |  | new |
| `source_system` | varchar(100) | stg_dim_vendor.source_system | Passed through from the version's history row. | SOURCE_SYSTEM | type was varchar(50) |
| `batch_id` | varchar | stg_dim_vendor.batch_id | Passed through from the version's history row. | BATCH_ID | type was number(38,0) |

## dim_weather

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `weather_key` | varchar | derived | md5 of the business key (weather_date, location_id); -1 when any part is null. | WEATHER_KEY | was a number; now a text hash |
| `location_key` | varchar | derived | Hash of feed location_id finds the `dim_location` current version; -1 when it has not arrived. | LOCATION_KEY | was a number; now a text hash |
| `load_timestamp` | timestamp_ntz | stg_dim_weather.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_dim_weather.is_deleted | Passed through from the latest row. |  | new |
| `weather_date` | date | stg_dim_weather.weather_date | Passed through from the latest row. | WEATHER_DATE | same |
| `location_id` | varchar | stg_dim_weather.location_id | Passed through from the latest row. |  | new |
| `weather_station_id` | varchar | stg_dim_weather.weather_station_id | Passed through from the latest row. | WEATHER_STATION_ID | type was varchar(50) |
| `weather_source` | varchar(100) | stg_dim_weather.weather_source | Passed through from the latest row. | WEATHER_SOURCE | type was varchar(50) |
| `temperature_high_f` | number(5,1) | stg_dim_weather.temperature_high_f | Passed through from the latest row. | TEMPERATURE_HIGH_F | same |
| `temperature_low_f` | number(5,1) | stg_dim_weather.temperature_low_f | Passed through from the latest row. | TEMPERATURE_LOW_F | same |
| `precipitation_in` | number(5,2) | stg_dim_weather.precipitation_in | Passed through from the latest row. | PRECIPITATION_IN | same |
| `snowfall_in` | number(5,2) | stg_dim_weather.snowfall_in | Passed through from the latest row. | SNOWFALL_IN | same |
| `humidity_avg_pct` | number(5,2) | stg_dim_weather.humidity_avg_pct | Passed through from the latest row. | HUMIDITY_AVG_PCT | same |
| `wind_speed_avg_mph` | number(5,2) | stg_dim_weather.wind_speed_avg_mph | Passed through from the latest row. | WIND_SPEED_AVG_MPH | same |
| `weather_condition` | varchar(100) | stg_dim_weather.weather_condition | Passed through from the latest row. | WEATHER_CONDITION | same |
| `weather_alert_flag` | boolean | stg_dim_weather.weather_alert_flag | Passed through from the latest row. | WEATHER_ALERT_FLAG | same |
| `alert_description` | varchar(500) | stg_dim_weather.alert_description | Passed through from the latest row. | ALERT_DESCRIPTION | type was string |
| `record_created_timestamp` | timestamp_ntz | stg_dim_weather.record_created_timestamp | Passed through from the latest row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_weather.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(100) | stg_dim_weather.source_system | Passed through from the latest row. | SOURCE_SYSTEM | type was varchar(50) |
| `batch_id` | varchar | stg_dim_weather.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_exchange_rate

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `exchange_rate_key` | varchar | derived | md5 of the grain (rate_date, from_currency_code, to_currency_code, rate_type); empty parts allowed. |  | new |
| `from_currency_key` | varchar | derived | Hash of feed from_currency_code finds the `dim_currency` version in force at the event time; -1 when it has not arrived. |  | new |
| `to_currency_key` | varchar | derived | Hash of feed to_currency_code finds the `dim_currency` version in force at the event time; -1 when it has not arrived. |  | new |
| `rate_date_key` | integer | derived | YYYYMMDD of feed rate_date. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_exchange_rate.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_exchange_rate.is_deleted | Passed through from the latest row. |  | new |
| `rate_date` | date | stg_fact_exchange_rate.rate_date | Passed through from the latest row. |  | new |
| `from_currency_code` | varchar(3) | stg_fact_exchange_rate.from_currency_code | Passed through from the latest row. |  | new |
| `to_currency_code` | varchar(3) | stg_fact_exchange_rate.to_currency_code | Passed through from the latest row. |  | new |
| `rate_type` | varchar(50) | stg_fact_exchange_rate.rate_type | Passed through from the latest row. |  | new |
| `exchange_rate` | number(18,10) | stg_fact_exchange_rate.exchange_rate | Passed through from the latest row. |  | new |
| `rate_source` | varchar(100) | stg_fact_exchange_rate.rate_source | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_exchange_rate.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_exchange_rate.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(100) | stg_fact_exchange_rate.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_exchange_rate.batch_id | Passed through from the latest row. |  | staging only |

## fact_fx_rate_daily

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |

## fact_target

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `target_key` | varchar | derived | md5 of the grain (target_id); empty parts allowed. |  | new |
| `org_unit_key` | varchar | derived | Hash of feed org_unit_id finds the `dim_org_unit` version in force at the event time; -1 when it has not arrived. |  | new |
| `currency_key` | varchar | derived | Hash of feed currency_id finds the `dim_currency` version in force at the event time; -1 when it has not arrived. |  | new |
| `period_start_date_key` | integer | derived | YYYYMMDD of feed period_start_date. |  | new |
| `period_end_date_key` | integer | derived | YYYYMMDD of feed period_end_date. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_target.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_target.is_deleted | Passed through from the latest row. |  | new |
| `target_id` | varchar | stg_fact_target.target_id | Passed through from the latest row. |  | new |
| `measure_name` | varchar(255) | stg_fact_target.measure_name | Passed through from the latest row. |  | new |
| `measure_category` | varchar(100) | stg_fact_target.measure_category | Passed through from the latest row. |  | new |
| `org_unit_id` | varchar | stg_fact_target.org_unit_id | Passed through from the latest row. |  | new |
| `currency_id` | varchar | stg_fact_target.currency_id | Passed through from the latest row. |  | new |
| `period_type` | varchar(50) | stg_fact_target.period_type | Passed through from the latest row. |  | new |
| `period_start_date` | date | stg_fact_target.period_start_date | Passed through from the latest row. |  | new |
| `period_end_date` | date | stg_fact_target.period_end_date | Passed through from the latest row. |  | new |
| `target_value` | number(18,4) | stg_fact_target.target_value | Passed through from the latest row. |  | new |
| `unit_of_measure` | varchar(50) | stg_fact_target.unit_of_measure | Passed through from the latest row. |  | new |
| `target_direction` | varchar(50) | stg_fact_target.target_direction | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_target.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_target.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(50) | stg_fact_target.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_target.batch_id | Passed through from the latest row. |  | staging only |
