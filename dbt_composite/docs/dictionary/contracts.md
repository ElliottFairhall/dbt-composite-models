# Contracts data dictionary

Last updated: 2026-12-23 · commit 879f6d199

Each column with its type, meaning and rules. Back to the [dictionary index](README.md).

## dim_contract

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `contract_key` | varchar | key | Key of the contract: a hash, not a number. | must be filled |
| `customer_key` | varchar | link | Key of the customer this row refers to; -1 when the record has not arrived. |  |
| `vendor_key` | varchar | link | Key of the vendor this row refers to; -1 when the record has not arrived. |  |
| `owner_employee_key` | varchar | link | Key of the employee this row refers to; -1 when the record has not arrived. |  |
| `legal_entity_key` | varchar | link | Key of the legal entity this row refers to; -1 when the record has not arrived. |  |
| `is_open_ended` | expression | calculated | TODO: describe |  |
| `term_months` | expression | calculated | TODO: describe |  |
| `is_auto_renew` | expression | calculated | TODO: describe |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `contract_id` | varchar | business key | Business identifier of the contract or agreement. | must be filled |
| `contract_number` | varchar(100) | attribute | Contract reference as legal or procurement knows it. |  |
| `contract_name` | varchar(255) | attribute | Title of the contract. |  |
| `contract_type` | varchar(100) | attribute | Customer, Supplier, Partner, Employment, Lease, Licence, NDA or another kind. |  |
| `status` | varchar(50) | attribute | Draft, In Review, Active, Expired, Terminated or Renewed; other values go through the contract_status code set. |  |
| `customer_id` | varchar | link source | Customer who is party to the contract (matches customer_id in the customer feed). |  |
| `vendor_id` | varchar | link source | Supplier who is party to the contract (matches vendor_id in the vendor feed). |  |
| `counterparty_name` | varchar(255) | attribute | Name of the other party when it is neither a customer nor a vendor. |  |
| `owner_employee_id` | varchar | link source | Employee who owns the contract (matches employee_id in the employee feed). |  |
| `legal_entity_id` | varchar | link source | Entity that signed the contract (matches legal_entity_id in the legal entity feed). |  |
| `parent_contract_id` | varchar | attribute | Master agreement this contract sits under; empty for a stand-alone contract. |  |
| `signed_date` | date | attribute | Date the contract was signed. |  |
| `start_date` | date | attribute | Date the term starts. | not after end_date |
| `end_date` | date | attribute | Date the term ends; empty when open-ended. | not before start_date |
| `termination_date` | date | attribute | Date it was ended early, if it was. |  |
| `termination_reason` | varchar(255) | attribute | Why it was ended early. |  |
| `renewal_type` | varchar(50) | attribute | Auto Renew, Manual Renew or None. |  |
| `renewal_term_months` | number(5,0) | attribute | Length of each renewal in months. | zero or more |
| `notice_period_days` | number(5,0) | attribute | Days of notice needed to end or not renew it. | zero or more |
| `total_value` | number(18,2) | attribute | Total value of the contract over its term. | zero or more |
| `annual_value` | number(18,2) | attribute | Value of the contract per year. | zero or more |
| `currency_code` | varchar(3) | attribute | Currency of the values (ISO 4217 code). |  |
| `billing_frequency` | varchar(30) | attribute | Monthly, Quarterly, Annual or One-off. |  |
| `payment_terms` | varchar(100) | attribute | Payment terms, for example Net 30. |  |
| `governing_law` | varchar(100) | attribute | Jurisdiction whose law governs the contract. |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(100) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_contract_event

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `contract_event_key` | varchar | key | Key of the contract event: a hash, not a number. | must be filled |
| `contract_key` | varchar | link | Key of the contract this row refers to; -1 when the record has not arrived. |  |
| `event_date_key` | integer | date key | Joins to dim_date.date_key. |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `contract_event_id` | varchar | business key | Business identifier of the event in the life of a contract. | must be filled |
| `contract_id` | varchar | link source | Contract the event happened to (matches contract_id in the contract feed). |  |
| `event_type` | varchar(50) | attribute | Signed, Amended, Renewed, Terminated or Expired; other values go through the contract_event_type code set. |  |
| `event_date` | date | attribute | Date of the event. |  |
| `value_change` | number(18,2) | attribute | Change in total value the event made: positive for an uplift, negative for a reduction. |  |
| `new_end_date` | date | attribute | End date after the event, for renewals and amendments. |  |
| `currency_code` | varchar(3) | attribute | Currency of the value change (ISO 4217 code). |  |
| `notes` | varchar(1000) | attribute | What changed. |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(100) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_contract_obligation

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `obligation_key` | varchar | key | Key of the contract obligation: a hash, not a number. | must be filled |
| `contract_key` | varchar | link | Key of the contract this row refers to; -1 when the record has not arrived. |  |
| `responsible_employee_key` | varchar | link | Key of the employee this row refers to; -1 when the record has not arrived. |  |
| `due_date_key` | integer | date key | Joins to dim_date.date_key. |  |
| `days_late` | expression | calculated | TODO: describe |  |
| `is_open` | expression | calculated | TODO: describe |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `obligation_id` | varchar | business key | Business identifier of the obligation, deliverable or key date. | must be filled |
| `contract_id` | varchar | link source | Contract the obligation comes from (matches contract_id in the contract feed). |  |
| `obligation_type` | varchar(50) | attribute | Deliverable, Payment, Service Level, Renewal Notice, Review or Reporting. |  |
| `description` | varchar(1000) | attribute | What has to be done. |  |
| `responsible_employee_id` | varchar | link source | Employee who must do it (matches employee_id in the employee feed). |  |
| `due_date` | date | attribute | Date it is due. |  |
| `completed_date` | date | attribute | Date it was done; empty while open. |  |
| `status` | varchar(50) | attribute | Open, In Progress, Completed, Waived or Breached; other values go through the obligation_status code set. |  |
| `amount` | number(18,2) | attribute | Amount due or at stake, if it has one. | zero or more |
| `penalty_amount` | number(18,2) | attribute | Penalty or credit that applies if it is missed. | zero or more |
| `currency_code` | varchar(3) | attribute | Currency of the amounts (ISO 4217 code). |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(100) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |
