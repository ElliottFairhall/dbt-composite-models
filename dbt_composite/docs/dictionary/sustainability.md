# Sustainability data dictionary

Last updated: 2026-12-23 · commit 879f6d199

Each column with its type, meaning and rules. Back to the [dictionary index](README.md).

## fact_emission

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `emission_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `location_key` | varchar | link | FK to DIM_LOCATION; -1 when unknown. |  |
| `legal_entity_key` | varchar | link | FK to DIM_LEGAL_ENTITY; -1 when unknown. |  |
| `period_start_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `period_end_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `has_unresolved_link` | boolean | flag | True while a linked record has not arrived; the row is read again until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `emission_record_id` | varchar | business key | Business identifier; part of the key of the emission. | must be filled |
| `location_id` | varchar | link source | Business identifier of the location; used to find `location_key`. |  |
| `legal_entity_id` | varchar | link source | Business identifier of the legal entity; used to find `legal_entity_key`. |  |
| `period_start_date` | date | attribute | TODO: describe |  |
| `period_end_date` | date | attribute | TODO: describe |  |
| `emission_scope` | varchar(50) | attribute | TODO: describe |  |
| `source_category` | varchar(100) | attribute | TODO: describe |  |
| `activity_quantity` | number(18,4) | attribute | TODO: describe |  |
| `activity_unit` | varchar(50) | attribute | TODO: describe |  |
| `energy_kwh` | number(18,4) | attribute | TODO: describe |  |
| `emissions_tco2e` | number(18,4) | attribute | Tonnes of carbon dioxide equivalent. |  |
| `is_estimated` | boolean | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |
