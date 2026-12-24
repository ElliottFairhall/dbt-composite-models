# Risk compliance data dictionary

Last updated: 2026-12-23 · commit 879f6d199

Each column with its type, meaning and rules. Back to the [dictionary index](README.md).

## dim_risk

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `risk_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `risk_durable_key` | varchar | durable key | The same for every version of one risk. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True on the version in force now. |  |
| `effective_from_date` | date | version | Date the version became valid. |  |
| `effective_to_date` | date | version | Day before the version stopped being valid; null while current. |  |
| `md5_hash` | varchar | version | Change-detection hash of the version. |  |
| `owner_key` | varchar | link | FK to DIM_EMPLOYEE; -1 when unknown. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `risk_id` | varchar | business key | Business identifier; part of the key of the risk. | must be filled |
| `risk_title` | varchar(255) | attribute | TODO: describe |  |
| `risk_category` | varchar(100) | attribute | TODO: describe |  |
| `owner_employee_id` | varchar | link source | Business identifier of the employee; used to find `owner_key`. |  |
| `likelihood_score` | number(3,0) | attribute | TODO: describe |  |
| `impact_score` | number(3,0) | attribute | TODO: describe |  |
| `residual_score` | number(5,0) | attribute | TODO: describe |  |
| `risk_status` | varchar(50) | attribute | TODO: describe |  |
| `next_review_date` | date | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_control_test

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `control_test_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `risk_key` | varchar | link | FK to DIM_RISK; -1 when unknown. |  |
| `tester_key` | varchar | link | FK to DIM_EMPLOYEE; -1 when unknown. |  |
| `test_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `remediation_due_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `has_unresolved_link` | boolean | flag | True while a linked record has not arrived; the row is read again until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `control_test_id` | varchar | business key | Business identifier; part of the key of the control test. | must be filled |
| `control_name` | varchar(255) | attribute | TODO: describe |  |
| `risk_id` | varchar | link source | Business identifier of the risk; used to find `risk_key`. |  |
| `tester_employee_id` | varchar | link source | Business identifier of the employee; used to find `tester_key`. |  |
| `test_date` | date | attribute | TODO: describe |  |
| `test_result` | varchar(50) | attribute | TODO: describe |  |
| `remediation_due_date` | date | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_data_request

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `data_request_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `customer_key` | varchar | link | FK to DIM_CUSTOMER; -1 when unknown. |  |
| `received_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `due_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `completed_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `has_unresolved_link` | boolean | flag | True while a linked record has not arrived; the row is read again until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `data_request_id` | varchar | business key | Business identifier; part of the key of the data request. | must be filled |
| `customer_id` | varchar | link source | Business identifier of the customer; used to find `customer_key`. |  |
| `request_type` | varchar(50) | attribute | TODO: describe |  |
| `received_date` | date | attribute | TODO: describe |  |
| `due_date` | date | attribute | TODO: describe |  |
| `completed_date` | date | attribute | TODO: describe |  |
| `request_status` | varchar(50) | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |
