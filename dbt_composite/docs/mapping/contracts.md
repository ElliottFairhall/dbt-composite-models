# Contracts source-to-target mapping

Last updated: 2026-12-23 · commit 879f6d199

Each column of each model, where it comes from and how it is built. Back to the [mapping index](README.md).

## dim_contract

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `contract_key` | varchar | derived | md5 of the business key (contract_id); -1 when any part is null. |  | new |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` current version; -1 when it has not arrived. |  | new |
| `vendor_key` | varchar | derived | Hash of feed vendor_id finds the `dim_vendor` current version; -1 when it has not arrived. |  | new |
| `owner_employee_key` | varchar | derived | Hash of feed owner_employee_id finds the `dim_employee` current version; -1 when it has not arrived. |  | new |
| `legal_entity_key` | varchar | derived | Hash of feed legal_entity_id finds the `dim_legal_entity` current version; -1 when it has not arrived. |  | new |
| `is_open_ended` | expression | derived | See the model SQL. |  | new |
| `term_months` | expression | derived | See the model SQL. |  | new |
| `is_auto_renew` | expression | derived | See the model SQL. |  | new |
| `load_timestamp` | timestamp_ntz | stg_dim_contract.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_dim_contract.is_deleted | Passed through from the latest row. |  | new |
| `contract_id` | varchar | stg_dim_contract.contract_id | Passed through from the latest row. |  | new |
| `contract_number` | varchar(100) | stg_dim_contract.contract_number | Passed through from the latest row. |  | new |
| `contract_name` | varchar(255) | stg_dim_contract.contract_name | Passed through from the latest row. |  | new |
| `contract_type` | varchar(100) | stg_dim_contract.contract_type | Passed through from the latest row. |  | new |
| `status` | varchar(50) | stg_dim_contract.status | Passed through from the latest row. |  | new |
| `customer_id` | varchar | stg_dim_contract.customer_id | Passed through from the latest row. |  | new |
| `vendor_id` | varchar | stg_dim_contract.vendor_id | Passed through from the latest row. |  | new |
| `counterparty_name` | varchar(255) | stg_dim_contract.counterparty_name | Passed through from the latest row. |  | new |
| `owner_employee_id` | varchar | stg_dim_contract.owner_employee_id | Passed through from the latest row. |  | new |
| `legal_entity_id` | varchar | stg_dim_contract.legal_entity_id | Passed through from the latest row. |  | new |
| `parent_contract_id` | varchar | stg_dim_contract.parent_contract_id | Passed through from the latest row. |  | new |
| `signed_date` | date | stg_dim_contract.signed_date | Passed through from the latest row. |  | new |
| `start_date` | date | stg_dim_contract.start_date | Passed through from the latest row. |  | new |
| `end_date` | date | stg_dim_contract.end_date | Passed through from the latest row. |  | new |
| `termination_date` | date | stg_dim_contract.termination_date | Passed through from the latest row. |  | new |
| `termination_reason` | varchar(255) | stg_dim_contract.termination_reason | Passed through from the latest row. |  | new |
| `renewal_type` | varchar(50) | stg_dim_contract.renewal_type | Passed through from the latest row. |  | new |
| `renewal_term_months` | number(5,0) | stg_dim_contract.renewal_term_months | Passed through from the latest row. |  | new |
| `notice_period_days` | number(5,0) | stg_dim_contract.notice_period_days | Passed through from the latest row. |  | new |
| `total_value` | number(18,2) | stg_dim_contract.total_value | Passed through from the latest row. |  | new |
| `annual_value` | number(18,2) | stg_dim_contract.annual_value | Passed through from the latest row. |  | new |
| `currency_code` | varchar(3) | stg_dim_contract.currency_code | Passed through from the latest row. |  | new |
| `billing_frequency` | varchar(30) | stg_dim_contract.billing_frequency | Passed through from the latest row. |  | new |
| `payment_terms` | varchar(100) | stg_dim_contract.payment_terms | Passed through from the latest row. |  | new |
| `governing_law` | varchar(100) | stg_dim_contract.governing_law | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_dim_contract.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_contract.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(100) | stg_dim_contract.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_dim_contract.batch_id | Passed through from the latest row. |  | staging only |

## fact_contract_event

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `contract_event_key` | varchar | derived | md5 of the grain (contract_event_id); empty parts allowed. |  | new |
| `contract_key` | varchar | derived | Hash of feed contract_id matches `dim_contract.contract_key`; -1 when it has not arrived. |  | new |
| `event_date_key` | integer | derived | YYYYMMDD of feed event_date. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_contract_event.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_contract_event.is_deleted | Passed through from the latest row. |  | new |
| `contract_event_id` | varchar | stg_fact_contract_event.contract_event_id | Passed through from the latest row. |  | new |
| `contract_id` | varchar | stg_fact_contract_event.contract_id | Passed through from the latest row. |  | new |
| `event_type` | varchar(50) | stg_fact_contract_event.event_type | Passed through from the latest row. |  | new |
| `event_date` | date | stg_fact_contract_event.event_date | Passed through from the latest row. |  | new |
| `value_change` | number(18,2) | stg_fact_contract_event.value_change | Passed through from the latest row. |  | new |
| `new_end_date` | date | stg_fact_contract_event.new_end_date | Passed through from the latest row. |  | new |
| `currency_code` | varchar(3) | stg_fact_contract_event.currency_code | Passed through from the latest row. |  | new |
| `notes` | varchar(1000) | stg_fact_contract_event.notes | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_contract_event.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_contract_event.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(100) | stg_fact_contract_event.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_contract_event.batch_id | Passed through from the latest row. |  | staging only |

## fact_contract_obligation

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `obligation_key` | varchar | derived | md5 of the grain (obligation_id); empty parts allowed. |  | new |
| `contract_key` | varchar | derived | Hash of feed contract_id matches `dim_contract.contract_key`; -1 when it has not arrived. |  | new |
| `responsible_employee_key` | varchar | derived | Hash of feed responsible_employee_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. |  | new |
| `due_date_key` | integer | derived | YYYYMMDD of feed due_date. |  | new |
| `days_late` | expression | derived | See the model SQL. |  | new |
| `is_open` | expression | derived | See the model SQL. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_contract_obligation.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_contract_obligation.is_deleted | Passed through from the latest row. |  | new |
| `obligation_id` | varchar | stg_fact_contract_obligation.obligation_id | Passed through from the latest row. |  | new |
| `contract_id` | varchar | stg_fact_contract_obligation.contract_id | Passed through from the latest row. |  | new |
| `obligation_type` | varchar(50) | stg_fact_contract_obligation.obligation_type | Passed through from the latest row. |  | new |
| `description` | varchar(1000) | stg_fact_contract_obligation.description | Passed through from the latest row. |  | new |
| `responsible_employee_id` | varchar | stg_fact_contract_obligation.responsible_employee_id | Passed through from the latest row. |  | new |
| `due_date` | date | stg_fact_contract_obligation.due_date | Passed through from the latest row. |  | new |
| `completed_date` | date | stg_fact_contract_obligation.completed_date | Passed through from the latest row. |  | new |
| `status` | varchar(50) | stg_fact_contract_obligation.status | Passed through from the latest row. |  | new |
| `amount` | number(18,2) | stg_fact_contract_obligation.amount | Passed through from the latest row. |  | new |
| `penalty_amount` | number(18,2) | stg_fact_contract_obligation.penalty_amount | Passed through from the latest row. |  | new |
| `currency_code` | varchar(3) | stg_fact_contract_obligation.currency_code | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_contract_obligation.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_contract_obligation.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(100) | stg_fact_contract_obligation.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_contract_obligation.batch_id | Passed through from the latest row. |  | staging only |
