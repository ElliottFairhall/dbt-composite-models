# Locations data dictionary

Last updated: 2026-12-23 · commit 879f6d199

Each column with its type, meaning and rules. Back to the [dictionary index](README.md).

## fact_location_target

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `location_target_key` | varchar | key | Surrogate key for target record Text hash in the composite models; -1 when unknown. | must be filled |
| `location_key` | varchar | link | FK to DIM_LOCATION Text hash in the composite models; -1 when unknown. |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `location_id` | varchar | business key | Business identifier; part of the key of the location target. | must be filled |
| `date_key` | number(8,0) | business key | Date surrogate key representing target period start | must be filled |
| `target_type` | varchar(50) | business key | Target type (Sales, Labour Hours, COGS, NPS) | must be filled |
| `target_subtype` | varchar(50) | attribute | Subtype (Daily, Weekly, Monthly) |  |
| `target_value` | number(15,2) | attribute | Target metric value |  |
| `target_currency_code` | varchar(3) | attribute | Currency for monetary targets |  |
| `threshold_lower` | number(15,2) | attribute | Lower acceptable threshold |  |
| `threshold_upper` | number(15,2) | attribute | Upper acceptable threshold |  |
| `target_source` | varchar(50) | attribute | Source system or planning tool |  |
| `effective_start_date` | date | business key | Date target becomes effective | must be filled; not after effective_end_date |
| `effective_end_date` | date | attribute | Date target expires (NULL open ended) | not before effective_start_date |
| `created_by` | varchar(100) | attribute | Creating user/process |  |
| `updated_by` | varchar(100) | attribute | Updating user/process |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Record last update timestamp |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_weather

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `weather_fact_key` | varchar | key | Surrogate key for weather measurement Text hash in the composite models; -1 when unknown. | must be filled |
| `weather_key` | varchar | link | FK to DIM_WEATHER Text hash in the composite models; -1 when unknown. |  |
| `location_key` | varchar | link | FK to DIM_LOCATION Text hash in the composite models; -1 when unknown. |  |
| `date_key` | integer | date key | FK to DIM_DATE | must be filled |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `weather_date` | date | business key | Business identifier; part of the key of the weather. | must be filled |
| `date_key` | number(8,0) | business key | FK to DIM_DATE | must be filled |
| `time_key` | number(6,0) | business key | FK to DIM_TIME | must be filled |
| `location_id` | varchar | business key | Business identifier; part of the key of the weather. | must be filled |
| `temperature_f` | number(5,1) | attribute | Observed temperature in Fahrenheit |  |
| `precipitation_in` | number(5,2) | attribute | Observed precipitation in inches |  |
| `wind_speed_mph` | number(5,2) | attribute | Wind speed in mph |  |
| `weather_condition_code` | varchar(50) | attribute | Condition code (Clear, Rain, Snow, Storm) |  |
| `is_severe_alert` | boolean | attribute | Flag indicating severe weather alert during interval |  |
| `alert_level` | varchar(20) | attribute | Alert level (Watch, Warning, Advisory) |  |
| `source_system` | varchar(50) | load metadata | Weather provider source system |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Record update timestamp |  |
