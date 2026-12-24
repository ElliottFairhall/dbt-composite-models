# Risk compliance models

Last updated: 2026-12-23 · commit 28d0a157d

5 models. Back to the [index](index.md).

### dim_risk

Risk dimension: one row per version of each risk, with an unknown member.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.RISK_COMPLIANCE.stg_dim_risk` |
| Key | `risk_key`, a hash of the business key |
| Business key | `risk_id` |
| History table | `ods_risk` |
| Durable key | `risk_durable_key`, the same for every version |
| Joined from | `fact_control_test` |
| Joins to | `dim_employee` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `owner_key` | `dim_employee` | owner_employee_id | version in force at event time; domain `reference_data` |

Quality rules (warnings, from `meta.dq`): must be filled: `risk_key`, `risk_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `risk_key` | derived | added by the model |
| `owner_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `risk_id` | varchar | business key |
| `risk_title` | varchar(255) |  |
| `risk_category` | varchar(100) |  |
| `owner_employee_id` | varchar |  |
| `likelihood_score` | number(3,0) |  |
| `impact_score` | number(3,0) |  |
| `residual_score` | number(5,0) |  |
| `risk_status` | varchar(50) |  |
| `next_review_date` | date |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_control_test

One row per test of a control.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.RISK_COMPLIANCE.stg_fact_control_test` |
| Key | `control_test_key`, a hash of the grain |
| Grain | `control_test_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_risk_register` |
| Joins to | `dim_employee`, `dim_risk` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `risk_key` | `dim_risk` | risk_id | version in force at event time; domain `risk_compliance` |
| `tester_key` | `dim_employee` | tester_employee_id | version in force at event time; domain `reference_data` |

Derived columns: `test_date_key`, `remediation_due_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `control_test_key`, `control_test_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `control_test_key` | derived | added by the model |
| `risk_key` | derived | added by the model |
| `tester_key` | derived | added by the model |
| `test_date_key` | derived | added by the model |
| `remediation_due_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `control_test_id` | varchar | business key |
| `control_name` | varchar(255) |  |
| `risk_id` | varchar |  |
| `tester_employee_id` | varchar |  |
| `test_date` | date |  |
| `test_result` | varchar(50) |  |
| `remediation_due_date` | date |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_data_request

One row per data subject request, with its deadline and when it was met.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.RISK_COMPLIANCE.stg_fact_data_request` |
| Key | `data_request_key`, a hash of the grain |
| Grain | `data_request_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_data_request_monthly` |
| Joins to | `dim_customer` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |

Derived columns: `received_date_key`, `due_date_key`, `completed_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `data_request_key`, `data_request_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `data_request_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `received_date_key` | derived | added by the model |
| `due_date_key` | derived | added by the model |
| `completed_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `data_request_id` | varchar | business key |
| `customer_id` | varchar |  |
| `request_type` | varchar(50) |  |
| `received_date` | date |  |
| `due_date` | date |  |
| `completed_date` | date |  |
| `request_status` | varchar(50) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### ods_risk

History of the risk: every version of each record, kept by the SCD2 materialisation.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_risk` |

### stg_risk

Cleaned feed of the risk, with the key and change hash the history table needs.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.RISK_COMPLIANCE.stg_dim_risk` |
| Business key | `risk_id` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `risk_id` | varchar | business key |
| `risk_title` | varchar(255) |  |
| `risk_category` | varchar(100) |  |
| `owner_employee_id` | varchar |  |
| `likelihood_score` | number(3,0) |  |
| `impact_score` | number(3,0) |  |
| `residual_score` | number(5,0) |  |
| `risk_status` | varchar(50) |  |
| `next_review_date` | date |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>
