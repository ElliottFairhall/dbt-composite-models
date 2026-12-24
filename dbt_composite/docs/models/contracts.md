# Contracts models

Last updated: 2026-12-23 · commit 28d0a157d

3 models. Back to the [index](index.md).

### dim_contract

Contract or agreement with a customer, supplier or partner: parties, owner, term, renewal rules, notice period, value and payment terms. One row per contract, latest values; send amendments to the event feed. Built when the sectors var is unset or lists contracts. dbt composite model: Type 1 dimension; key contract_key is a hash of the business key (contract_id); feed INTEGRATED_DB.FINANCE.stg_dim_contract.

| | |
| --- | --- |
| Kind | Type 1 dimension (one current row per record, overwritten when the record changes) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.FINANCE.stg_dim_contract` |
| Key | `contract_key`, a hash of the business key |
| Business key | `contract_id` |
| Joined from | `fact_contract_event`, `fact_contract_obligation` |
| Joins to | `dim_customer`, `dim_employee`, `dim_legal_entity`, `dim_vendor` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |
| `vendor_key` | `dim_vendor` | vendor_id | version in force at event time; domain `reference_data` |
| `owner_employee_key` | `dim_employee` | owner_employee_id | version in force at event time; domain `reference_data` |
| `legal_entity_key` | `dim_legal_entity` | legal_entity_id | version in force at event time; domain `reference_data` |

Derived columns: `is_open_ended`, `term_months`, `is_auto_renew`.

Quality rules (warnings, from `meta.dq`): must be filled: `contract_key`, `contract_id`; zero or more: `total_value`, `annual_value`, `notice_period_days`, `renewal_term_months`; `start_date` not after `end_date`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `contract_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `vendor_key` | derived | added by the model |
| `owner_employee_key` | derived | added by the model |
| `legal_entity_key` | derived | added by the model |
| `is_open_ended` | derived | added by the model |
| `term_months` | derived | added by the model |
| `is_auto_renew` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `contract_id` | varchar | business key |
| `contract_number` | varchar(100) |  |
| `contract_name` | varchar(255) |  |
| `contract_type` | varchar(100) |  |
| `status` | varchar(50) |  |
| `customer_id` | varchar |  |
| `vendor_id` | varchar |  |
| `counterparty_name` | varchar(255) |  |
| `owner_employee_id` | varchar |  |
| `legal_entity_id` | varchar |  |
| `parent_contract_id` | varchar |  |
| `signed_date` | date |  |
| `start_date` | date |  |
| `end_date` | date |  |
| `termination_date` | date |  |
| `termination_reason` | varchar(255) |  |
| `renewal_type` | varchar(50) |  |
| `renewal_term_months` | number(5,0) |  |
| `notice_period_days` | number(5,0) |  |
| `total_value` | number(18,2) |  |
| `annual_value` | number(18,2) |  |
| `currency_code` | varchar(3) |  |
| `billing_frequency` | varchar(30) |  |
| `payment_terms` | varchar(100) |  |
| `governing_law` | varchar(100) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### fact_contract_event

Contract event fact at event grain: signature, amendments, renewals, termination and expiry, with the change in value and the new end date. Built when the sectors var is unset or lists contracts. dbt composite model: Fact; key contract_event_key is a hash of the grain (contract_event_id); feed INTEGRATED_DB.FINANCE.stg_fact_contract_event.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.FINANCE.stg_fact_contract_event` |
| Key | `contract_event_key`, a hash of the grain |
| Grain | `contract_event_id` |
| Freshness column | `load_timestamp` |
| Joins to | `dim_contract` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `contract_key` | `dim_contract` | contract_id | domain `finance` |

Derived columns: `event_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `contract_event_key`, `contract_event_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `contract_event_key` | derived | added by the model |
| `contract_key` | derived | added by the model |
| `event_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `contract_event_id` | varchar | business key |
| `contract_id` | varchar |  |
| `event_type` | varchar(50) |  |
| `event_date` | date |  |
| `value_change` | number(18,2) |  |
| `new_end_date` | date |  |
| `currency_code` | varchar(3) |  |
| `notes` | varchar(1000) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### fact_contract_obligation

Contract obligation fact at obligation grain: deliverables, payments, service levels and key dates with due and completed dates, days late, amounts and penalties. Built when the sectors var is unset or lists contracts. dbt composite model: Fact; key obligation_key is a hash of the grain (obligation_id); feed INTEGRATED_DB.FINANCE.stg_fact_contract_obligation.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.FINANCE.stg_fact_contract_obligation` |
| Key | `obligation_key`, a hash of the grain |
| Grain | `obligation_id` |
| Freshness column | `load_timestamp` |
| Joins to | `dim_contract`, `dim_employee` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `contract_key` | `dim_contract` | contract_id | domain `finance` |
| `responsible_employee_key` | `dim_employee` | responsible_employee_id | version in force at event time; domain `reference_data` |

Derived columns: `due_date_key`, `days_late`, `is_open`.

Quality rules (warnings, from `meta.dq`): must be filled: `obligation_key`, `obligation_id`; zero or more: `amount`, `penalty_amount`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `obligation_key` | derived | added by the model |
| `contract_key` | derived | added by the model |
| `responsible_employee_key` | derived | added by the model |
| `due_date_key` | derived | added by the model |
| `days_late` | derived | added by the model |
| `is_open` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `obligation_id` | varchar | business key |
| `contract_id` | varchar |  |
| `obligation_type` | varchar(50) |  |
| `description` | varchar(1000) |  |
| `responsible_employee_id` | varchar |  |
| `due_date` | date |  |
| `completed_date` | date |  |
| `status` | varchar(50) |  |
| `amount` | number(18,2) |  |
| `penalty_amount` | number(18,2) |  |
| `currency_code` | varchar(3) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>
