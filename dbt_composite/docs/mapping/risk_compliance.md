# Risk compliance source-to-target mapping

Last updated: 2026-12-23 · commit 879f6d199

Each column of each model, where it comes from and how it is built. Back to the [mapping index](README.md).

## dim_risk

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `risk_key` | varchar | derived | md5 of the version's row key and its valid_from. |  | new |
| `risk_durable_key` | varchar | derived | md5 of the business key (risk_id). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. |  | new |
| `effective_from_date` | date | derived | Date of valid_from. |  | new |
| `effective_to_date` | date | derived | Day before valid_to; null while current. |  | new |
| `md5_hash` | varchar | derived | The history table's hash_diff. |  | new |
| `owner_key` | varchar | derived | Hash of feed owner_employee_id finds the `dim_employee` current version; -1 when it has not arrived. |  | new |
| `load_timestamp` | timestamp_ntz | stg_dim_risk.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_risk.is_deleted | Passed through from the version's history row. |  | new |
| `risk_id` | varchar | stg_dim_risk.risk_id | Passed through from the version's history row. |  | new |
| `risk_title` | varchar(255) | stg_dim_risk.risk_title | Passed through from the version's history row. |  | new |
| `risk_category` | varchar(100) | stg_dim_risk.risk_category | Passed through from the version's history row. |  | new |
| `owner_employee_id` | varchar | stg_dim_risk.owner_employee_id | Passed through from the version's history row. |  | new |
| `likelihood_score` | number(3,0) | stg_dim_risk.likelihood_score | Passed through from the version's history row. |  | new |
| `impact_score` | number(3,0) | stg_dim_risk.impact_score | Passed through from the version's history row. |  | new |
| `residual_score` | number(5,0) | stg_dim_risk.residual_score | Passed through from the version's history row. |  | new |
| `risk_status` | varchar(50) | stg_dim_risk.risk_status | Passed through from the version's history row. |  | new |
| `next_review_date` | date | stg_dim_risk.next_review_date | Passed through from the version's history row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_dim_risk.record_created_timestamp | Passed through from the version's history row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_risk.record_updated_timestamp | Passed through from the version's history row. |  | staging only |
| `source_system` | varchar(50) | stg_dim_risk.source_system | Passed through from the version's history row. |  | staging only |
| `batch_id` | varchar | stg_dim_risk.batch_id | Passed through from the version's history row. |  | staging only |

## fact_control_test

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `control_test_key` | varchar | derived | md5 of the grain (control_test_id); empty parts allowed. |  | new |
| `risk_key` | varchar | derived | Hash of feed risk_id finds the `dim_risk` version in force at the event time; -1 when it has not arrived. |  | new |
| `tester_key` | varchar | derived | Hash of feed tester_employee_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. |  | new |
| `test_date_key` | integer | derived | YYYYMMDD of feed test_date. |  | new |
| `remediation_due_date_key` | integer | derived | YYYYMMDD of feed remediation_due_date. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_control_test.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_control_test.is_deleted | Passed through from the latest row. |  | new |
| `control_test_id` | varchar | stg_fact_control_test.control_test_id | Passed through from the latest row. |  | new |
| `control_name` | varchar(255) | stg_fact_control_test.control_name | Passed through from the latest row. |  | new |
| `risk_id` | varchar | stg_fact_control_test.risk_id | Passed through from the latest row. |  | new |
| `tester_employee_id` | varchar | stg_fact_control_test.tester_employee_id | Passed through from the latest row. |  | new |
| `test_date` | date | stg_fact_control_test.test_date | Passed through from the latest row. |  | new |
| `test_result` | varchar(50) | stg_fact_control_test.test_result | Passed through from the latest row. |  | new |
| `remediation_due_date` | date | stg_fact_control_test.remediation_due_date | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_control_test.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_control_test.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(50) | stg_fact_control_test.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_control_test.batch_id | Passed through from the latest row. |  | staging only |

## fact_data_request

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `data_request_key` | varchar | derived | md5 of the grain (data_request_id); empty parts allowed. |  | new |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` version in force at the event time; -1 when it has not arrived. |  | new |
| `received_date_key` | integer | derived | YYYYMMDD of feed received_date. |  | new |
| `due_date_key` | integer | derived | YYYYMMDD of feed due_date. |  | new |
| `completed_date_key` | integer | derived | YYYYMMDD of feed completed_date. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_data_request.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_data_request.is_deleted | Passed through from the latest row. |  | new |
| `data_request_id` | varchar | stg_fact_data_request.data_request_id | Passed through from the latest row. |  | new |
| `customer_id` | varchar | stg_fact_data_request.customer_id | Passed through from the latest row. |  | new |
| `request_type` | varchar(50) | stg_fact_data_request.request_type | Passed through from the latest row. |  | new |
| `received_date` | date | stg_fact_data_request.received_date | Passed through from the latest row. |  | new |
| `due_date` | date | stg_fact_data_request.due_date | Passed through from the latest row. |  | new |
| `completed_date` | date | stg_fact_data_request.completed_date | Passed through from the latest row. |  | new |
| `request_status` | varchar(50) | stg_fact_data_request.request_status | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_data_request.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_data_request.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(50) | stg_fact_data_request.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_data_request.batch_id | Passed through from the latest row. |  | staging only |
