# Sustainability models

Last updated: 2026-12-23 · commit 879f6d199

1 models. Back to the [index](index.md).

### fact_emission

One row per measured or estimated emission for a site and period.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.SUSTAINABILITY.stg_fact_emission` |
| Key | `emission_key`, a hash of the grain |
| Grain | `emission_record_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_emissions_monthly` |
| Joins to | `dim_legal_entity`, `dim_location` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `location_key` | `dim_location` | location_id | version in force at event time; domain `reference_data` |
| `legal_entity_key` | `dim_legal_entity` | legal_entity_id | version in force at event time; domain `reference_data` |

Derived columns: `period_start_date_key`, `period_end_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `emission_key`, `emission_record_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `emission_key` | derived | added by the model |
| `location_key` | derived | added by the model |
| `legal_entity_key` | derived | added by the model |
| `period_start_date_key` | derived | added by the model |
| `period_end_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `emission_record_id` | varchar | business key |
| `location_id` | varchar |  |
| `legal_entity_id` | varchar |  |
| `period_start_date` | date |  |
| `period_end_date` | date |  |
| `emission_scope` | varchar(50) |  |
| `source_category` | varchar(100) |  |
| `activity_quantity` | number(18,4) |  |
| `activity_unit` | varchar(50) |  |
| `energy_kwh` | number(18,4) |  |
| `emissions_tco2e` | number(18,4) |  |
| `is_estimated` | boolean |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>
