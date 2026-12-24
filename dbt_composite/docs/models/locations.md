# Locations models

Last updated: 2026-12-23 · commit 879f6d199

2 models. Back to the [index](index.md).

### fact_location_target

Targets and goals for each location and metric, enabling variance analysis against actuals. dbt composite model: Fact; key location_target_key is a hash of the grain (location_id, date_key, target_type, effective_start_date); feed INTEGRATED_DB.LOCATIONS.stg_fact_location_target.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.LOCATIONS.stg_fact_location_target` |
| Key | `location_target_key`, a hash of the grain |
| Grain | `location_id`, `date_key`, `target_type`, `effective_start_date` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_location_performance`, `dt_location_targets_monthly` |
| Joins to | `dim_location` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `location_key` | `dim_location` | location_id | version in force at event time; domain `reference_data` |

Quality rules (warnings, from `meta.dq`): must be filled: `location_target_key`, `location_id`, `date_key`, `target_type`, `effective_start_date`; `effective_start_date` not after `effective_end_date`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `location_target_key` | derived | added by the model |
| `location_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `location_id` | varchar | business key |
| `date_key` | number(8,0) | business key |
| `target_type` | varchar(50) | business key |
| `target_subtype` | varchar(50) |  |
| `target_value` | number(15,2) |  |
| `target_currency_code` | varchar(3) |  |
| `threshold_lower` | number(15,2) |  |
| `threshold_upper` | number(15,2) |  |
| `target_source` | varchar(50) |  |
| `effective_start_date` | date | business key |
| `effective_end_date` | date |  |
| `created_by` | varchar(100) |  |
| `updated_by` | varchar(100) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `batch_id` | varchar |  |

</details>

### fact_weather

Fine-grained weather fact table for correlating demand and staffing decisions to weather conditions. dbt composite model: Fact; key weather_fact_key is a hash of the grain (weather_date, location_id, date_key, time_key); feed INTEGRATED_DB.LOCATIONS.stg_fact_weather.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.LOCATIONS.stg_fact_weather` |
| Key | `weather_fact_key`, a hash of the grain |
| Grain | `weather_date`, `location_id`, `date_key`, `time_key` |
| Freshness column | `load_timestamp` |
| Joins to | `dim_location`, `dim_weather` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `weather_key` | `dim_weather` | weather_date, location_id | domain `reference_data` |
| `location_key` | `dim_location` | location_id | version in force at event time; domain `reference_data` |

Derived columns: `date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `weather_fact_key`, `weather_date`, `location_id`, `date_key`, `time_key`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `weather_fact_key` | derived | added by the model |
| `weather_key` | derived | added by the model |
| `location_key` | derived | added by the model |
| `date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `weather_date` | date | business key |
| `date_key` | number(8,0) | business key |
| `time_key` | number(6,0) | business key |
| `location_id` | varchar | business key |
| `temperature_f` | number(5,1) |  |
| `precipitation_in` | number(5,2) |  |
| `wind_speed_mph` | number(5,2) |  |
| `weather_condition_code` | varchar(50) |  |
| `is_severe_alert` | boolean |  |
| `alert_level` | varchar(20) |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |

</details>
