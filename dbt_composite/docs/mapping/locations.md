# Locations source-to-target mapping

Last updated: 2026-12-23 · commit 879f6d199

Each column of each model, where it comes from and how it is built. Back to the [mapping index](README.md).

## fact_location_target

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `location_target_key` | varchar | derived | md5 of the grain (location_id, date_key, target_type, effective_start_date); empty parts allowed. | LOCATION_TARGET_KEY | was a number; now a text hash |
| `location_key` | varchar | derived | Hash of feed location_id finds the `dim_location` version in force at the event time; -1 when it has not arrived. | LOCATION_KEY | was a number; now a text hash |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_location_target.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_location_target.is_deleted | Passed through from the latest row. |  | new |
| `location_id` | varchar | stg_fact_location_target.location_id | Passed through from the latest row. |  | new |
| `date_key` | number(8,0) | stg_fact_location_target.date_key | Passed through from the latest row. | DATE_KEY | same |
| `target_type` | varchar(50) | stg_fact_location_target.target_type | Passed through from the latest row. | TARGET_TYPE | same |
| `target_subtype` | varchar(50) | stg_fact_location_target.target_subtype | Passed through from the latest row. | TARGET_SUBTYPE | same |
| `target_value` | number(15,2) | stg_fact_location_target.target_value | Passed through from the latest row. | TARGET_VALUE | same |
| `target_currency_code` | varchar(3) | stg_fact_location_target.target_currency_code | Passed through from the latest row. | TARGET_CURRENCY_CODE | same |
| `threshold_lower` | number(15,2) | stg_fact_location_target.threshold_lower | Passed through from the latest row. | THRESHOLD_LOWER | same |
| `threshold_upper` | number(15,2) | stg_fact_location_target.threshold_upper | Passed through from the latest row. | THRESHOLD_UPPER | same |
| `target_source` | varchar(50) | stg_fact_location_target.target_source | Passed through from the latest row. | TARGET_SOURCE | same |
| `effective_start_date` | date | stg_fact_location_target.effective_start_date | Passed through from the latest row. | EFFECTIVE_START_DATE | same |
| `effective_end_date` | date | stg_fact_location_target.effective_end_date | Passed through from the latest row. | EFFECTIVE_END_DATE | same |
| `created_by` | varchar(100) | stg_fact_location_target.created_by | Passed through from the latest row. | CREATED_BY | same |
| `updated_by` | varchar(100) | stg_fact_location_target.updated_by | Passed through from the latest row. | UPDATED_BY | same |
| `record_created_timestamp` | timestamp_ntz | stg_fact_location_target.record_created_timestamp | Passed through from the latest row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_location_target.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |
| `batch_id` | varchar | stg_fact_location_target.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_weather

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `weather_fact_key` | varchar | derived | md5 of the grain (weather_date, location_id, date_key, time_key); empty parts allowed. | WEATHER_FACT_KEY | was a number; now a text hash |
| `weather_key` | varchar | derived | Hash of feed weather_date, location_id matches `dim_weather.weather_key`; -1 when it has not arrived. | WEATHER_KEY | was a number; now a text hash |
| `location_key` | varchar | derived | Hash of feed location_id finds the `dim_location` current version; -1 when it has not arrived. | LOCATION_KEY | was a number; now a text hash |
| `date_key` | integer | derived | YYYYMMDD of feed weather_date. | DATE_KEY | type was number(8,0) |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_weather.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_weather.is_deleted | Passed through from the latest row. |  | new |
| `weather_date` | date | stg_fact_weather.weather_date | Passed through from the latest row. |  | new |
| `date_key` | number(8,0) | stg_fact_weather.date_key | Passed through from the latest row. | DATE_KEY | same |
| `time_key` | number(6,0) | stg_fact_weather.time_key | Passed through from the latest row. | TIME_KEY | same |
| `location_id` | varchar | stg_fact_weather.location_id | Passed through from the latest row. |  | new |
| `temperature_f` | number(5,1) | stg_fact_weather.temperature_f | Passed through from the latest row. | TEMPERATURE_F | same |
| `precipitation_in` | number(5,2) | stg_fact_weather.precipitation_in | Passed through from the latest row. | PRECIPITATION_IN | same |
| `wind_speed_mph` | number(5,2) | stg_fact_weather.wind_speed_mph | Passed through from the latest row. | WIND_SPEED_MPH | same |
| `weather_condition_code` | varchar(50) | stg_fact_weather.weather_condition_code | Passed through from the latest row. | WEATHER_CONDITION_CODE | same |
| `is_severe_alert` | boolean | stg_fact_weather.is_severe_alert | Passed through from the latest row. | IS_SEVERE_ALERT | same |
| `alert_level` | varchar(20) | stg_fact_weather.alert_level | Passed through from the latest row. | ALERT_LEVEL | same |
| `source_system` | varchar(50) | stg_fact_weather.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_weather.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |
| `record_created_timestamp` | timestamp_ntz | stg_fact_weather.record_created_timestamp | Passed through from the latest row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_weather.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |
