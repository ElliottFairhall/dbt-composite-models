# Sustainability source-to-target mapping

Last updated: 2026-12-23 · commit 879f6d199

Each column of each model, where it comes from and how it is built. Back to the [mapping index](README.md).

## fact_emission

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `emission_key` | varchar | derived | md5 of the grain (emission_record_id); empty parts allowed. |  | new |
| `location_key` | varchar | derived | Hash of feed location_id finds the `dim_location` version in force at the event time; -1 when it has not arrived. |  | new |
| `legal_entity_key` | varchar | derived | Hash of feed legal_entity_id finds the `dim_legal_entity` version in force at the event time; -1 when it has not arrived. |  | new |
| `period_start_date_key` | integer | derived | YYYYMMDD of feed period_start_date. |  | new |
| `period_end_date_key` | integer | derived | YYYYMMDD of feed period_end_date. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_emission.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_emission.is_deleted | Passed through from the latest row. |  | new |
| `emission_record_id` | varchar | stg_fact_emission.emission_record_id | Passed through from the latest row. |  | new |
| `location_id` | varchar | stg_fact_emission.location_id | Passed through from the latest row. |  | new |
| `legal_entity_id` | varchar | stg_fact_emission.legal_entity_id | Passed through from the latest row. |  | new |
| `period_start_date` | date | stg_fact_emission.period_start_date | Passed through from the latest row. |  | new |
| `period_end_date` | date | stg_fact_emission.period_end_date | Passed through from the latest row. |  | new |
| `emission_scope` | varchar(50) | stg_fact_emission.emission_scope | Passed through from the latest row. |  | new |
| `source_category` | varchar(100) | stg_fact_emission.source_category | Passed through from the latest row. |  | new |
| `activity_quantity` | number(18,4) | stg_fact_emission.activity_quantity | Passed through from the latest row. |  | new |
| `activity_unit` | varchar(50) | stg_fact_emission.activity_unit | Passed through from the latest row. |  | new |
| `energy_kwh` | number(18,4) | stg_fact_emission.energy_kwh | Passed through from the latest row. |  | new |
| `emissions_tco2e` | number(18,4) | stg_fact_emission.emissions_tco2e | Passed through from the latest row. |  | new |
| `is_estimated` | boolean | stg_fact_emission.is_estimated | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_emission.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_emission.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(50) | stg_fact_emission.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_emission.batch_id | Passed through from the latest row. |  | staging only |
