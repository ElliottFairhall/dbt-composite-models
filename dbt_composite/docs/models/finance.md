# Finance models

Last updated: 2026-12-23 · commit 28d0a157d

36 models. Back to the [index](index.md).

### dim_accounting_period

Accounting periods of each legal entity with their dates and close status (open, closed, locked), for period-close tracking and postings after close. dbt composite model: Type 1 dimension; key accounting_period_key is a hash of the business key (legal_entity_id, fiscal_year, fiscal_period); feed INTEGRATED_DB.FINANCE.stg_dim_accounting_period.

| | |
| --- | --- |
| Kind | Type 1 dimension (one current row per record, overwritten when the record changes) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.FINANCE.stg_dim_accounting_period` |
| Key | `accounting_period_key`, a hash of the business key |
| Business key | `legal_entity_id`, `fiscal_year`, `fiscal_period` |
| Reports reading it | `dt_journal_entry_testing`, `dt_period_close_status`, `dt_working_capital_monthly`, `vw_finance_forecast_period` |
| Joined from | `fact_asset_depreciation`, `fact_gl_period_balance` |
| Joins to | `dim_employee`, `dim_legal_entity` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `legal_entity_key` | `dim_legal_entity` | legal_entity_id | version in force at event time; domain `reference_data` |
| `closed_by_employee_key` | `dim_employee` | closed_by_id | version in force at event time; domain `reference_data` |

Quality rules (warnings, from `meta.dq`): must be filled: `accounting_period_key`, `legal_entity_id`, `fiscal_year`, `fiscal_period`; zero or more: `reopen_count`; `period_start_date` not after `period_end_date`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `accounting_period_key` | derived | added by the model |
| `legal_entity_key` | derived | added by the model |
| `closed_by_employee_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `legal_entity_id` | varchar | business key |
| `fiscal_year` | number(4,0) | business key |
| `fiscal_period` | number(2,0) | business key |
| `period_name` | varchar(50) |  |
| `period_start_date` | date |  |
| `period_end_date` | date |  |
| `fiscal_quarter` | number(1,0) |  |
| `is_adjustment_period` | boolean |  |
| `period_status` | varchar(50) |  |
| `opened_timestamp` | timestamp_ntz |  |
| `close_started_timestamp` | timestamp_ntz |  |
| `closed_timestamp` | timestamp_ntz |  |
| `closed_by_id` | varchar |  |
| `reopen_count` | number(5,0) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### dim_bank_account

Bank account dimension: one row per version of each bank account, with an unknown member.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.FINANCE.stg_dim_bank_account` |
| Key | `bank_account_key`, a hash of the business key |
| Business key | `bank_account_id` |
| History table | `ods_bank_account` |
| Durable key | `bank_account_durable_key`, the same for every version |
| Reports reading it | `dt_bank_reconciliation_monthly` |
| Joined from | `fact_bank_transaction` |
| Joins to | `dim_gl_account`, `dim_legal_entity` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `legal_entity_key` | `dim_legal_entity` | legal_entity_id | version in force at event time; domain `reference_data` |
| `gl_account_key` | `dim_gl_account` | gl_account_id | version in force at event time; domain `finance` |

Quality rules (warnings, from `meta.dq`): must be filled: `bank_account_key`, `bank_account_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `bank_account_key` | derived | added by the model |
| `legal_entity_key` | derived | added by the model |
| `gl_account_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `bank_account_id` | varchar | business key |
| `legal_entity_id` | varchar |  |
| `gl_account_id` | varchar |  |
| `account_name` | varchar(255) |  |
| `bank_name` | varchar(255) |  |
| `account_number_last4` | varchar(4) |  |
| `account_type` | varchar(50) |  |
| `currency_code` | varchar(3) |  |
| `is_active` | boolean |  |
| `opened_date` | date |  |
| `closed_date` | date |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### dim_cost_center

Cost centres (departments, teams, sites or budget holders) that costs and revenue are charged to, with their hierarchy, function and owner. dbt composite model: Type 2 dimension; key cost_center_key is a hash of the business key (cost_center_id); feed INTEGRATED_DB.FINANCE.stg_dim_cost_center.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.FINANCE.stg_dim_cost_center` |
| Key | `cost_center_key`, a hash of the business key |
| Business key | `cost_center_id` |
| History table | `ods_cost_center` |
| Durable key | `cost_center_durable_key`, the same for every version |
| Reports reading it | `dt_gl_budget_variance_monthly`, `vw_finance_forecast_period` |
| Joined from | `dim_fixed_asset`, `fact_ap_bill`, `fact_general_ledger`, `fact_gl_period_balance` |
| Joins to | `dim_business_unit`, `dim_employee`, `dim_legal_entity`, `dim_location` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `legal_entity_key` | `dim_legal_entity` | legal_entity_id | version in force at event time; domain `reference_data` |
| `business_unit_key` | `dim_business_unit` | business_unit_id | domain `reference_data` |
| `location_key` | `dim_location` | location_id | version in force at event time; domain `reference_data` |
| `manager_employee_key` | `dim_employee` | manager_employee_id | version in force at event time; domain `reference_data` |
| `parent_cost_center_key` | `dim_cost_center` (durable key) | parent_cost_center_id | parent or manager |

Quality rules (warnings, from `meta.dq`): must be filled: `cost_center_key`, `cost_center_id`; `start_date` not after `end_date`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `cost_center_key` | derived | added by the model |
| `legal_entity_key` | derived | added by the model |
| `business_unit_key` | derived | added by the model |
| `location_key` | derived | added by the model |
| `manager_employee_key` | derived | added by the model |
| `parent_cost_center_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `cost_center_id` | varchar | business key |
| `cost_center_code` | varchar(50) |  |
| `cost_center_name` | varchar(255) |  |
| `cost_center_type` | varchar(50) |  |
| `function_name` | varchar(100) |  |
| `department_name` | varchar(255) |  |
| `parent_cost_center_id` | varchar |  |
| `legal_entity_id` | varchar |  |
| `business_unit_id` | varchar |  |
| `location_id` | varchar |  |
| `manager_employee_id` | varchar |  |
| `is_active` | boolean |  |
| `start_date` | date |  |
| `end_date` | date |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### dim_fixed_asset

Fixed asset register: each asset's class, cost, life, depreciation method, accounts, owner, site and status. dbt composite model: Type 2 dimension; key fixed_asset_key is a hash of the business key (asset_id); feed INTEGRATED_DB.FINANCE.stg_dim_fixed_asset.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.FINANCE.stg_dim_fixed_asset` |
| Key | `fixed_asset_key`, a hash of the business key |
| Business key | `asset_id` |
| History table | `ods_fixed_asset` |
| Durable key | `fixed_asset_durable_key`, the same for every version |
| Reports reading it | `dt_fixed_asset_rollforward` |
| Joined from | `fact_asset_depreciation` |
| Joins to | `dim_cost_center`, `dim_employee`, `dim_gl_account`, `dim_legal_entity`, `dim_location`, `dim_vendor` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `legal_entity_key` | `dim_legal_entity` | legal_entity_id | version in force at event time; domain `reference_data` |
| `cost_center_key` | `dim_cost_center` | cost_center_id | version in force at event time; domain `finance` |
| `location_key` | `dim_location` | location_id | version in force at event time; domain `reference_data` |
| `vendor_key` | `dim_vendor` | vendor_id | version in force at event time; domain `reference_data` |
| `custodian_employee_key` | `dim_employee` | custodian_employee_id | version in force at event time; domain `reference_data` |
| `asset_gl_account_key` | `dim_gl_account` | asset_gl_account_id | version in force at event time; domain `finance` |
| `accumulated_depreciation_gl_account_key` | `dim_gl_account` | accumulated_depreciation_gl_account_id | version in force at event time; domain `finance` |
| `depreciation_expense_gl_account_key` | `dim_gl_account` | depreciation_expense_gl_account_id | version in force at event time; domain `finance` |

Quality rules (warnings, from `meta.dq`): must be filled: `fixed_asset_key`, `asset_id`; zero or more: `acquisition_cost`, `salvage_value`, `useful_life_months`; `acquisition_date` not after `disposal_date`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `fixed_asset_key` | derived | added by the model |
| `legal_entity_key` | derived | added by the model |
| `cost_center_key` | derived | added by the model |
| `location_key` | derived | added by the model |
| `vendor_key` | derived | added by the model |
| `custodian_employee_key` | derived | added by the model |
| `asset_gl_account_key` | derived | added by the model |
| `accumulated_depreciation_gl_account_key` | derived | added by the model |
| `depreciation_expense_gl_account_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `asset_id` | varchar | business key |
| `asset_tag` | varchar(100) |  |
| `asset_name` | varchar(255) |  |
| `asset_class` | varchar(100) |  |
| `asset_category` | varchar(100) |  |
| `legal_entity_id` | varchar |  |
| `cost_center_id` | varchar |  |
| `location_id` | varchar |  |
| `vendor_id` | varchar |  |
| `custodian_employee_id` | varchar |  |
| `asset_gl_account_id` | varchar |  |
| `accumulated_depreciation_gl_account_id` | varchar |  |
| `depreciation_expense_gl_account_id` | varchar |  |
| `acquisition_date` | date |  |
| `in_service_date` | date |  |
| `acquisition_cost` | number(18,2) |  |
| `salvage_value` | number(18,2) |  |
| `useful_life_months` | number(5,0) |  |
| `depreciation_method` | varchar(50) |  |
| `asset_status` | varchar(50) |  |
| `disposal_date` | date |  |
| `disposal_proceeds` | number(18,2) |  |
| `serial_number` | varchar(100) |  |
| `is_leased` | boolean |  |
| `purchase_order_id` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### dim_gl_account

General Ledger chart of accounts dimension with hierarchical structure. Defines account types, classifications, and financial statement mapping for GL transaction analysis. Integrates with the accounting system. dbt composite model: Type 2 dimension; key gl_account_key is a hash of the business key (account_number); feed INTEGRATED_DB.FINANCE.stg_dim_gl_account.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.FINANCE.stg_dim_gl_account` |
| Key | `gl_account_key`, a hash of the business key |
| Business key | `account_number` |
| History table | `ods_gl_account` |
| Durable key | `gl_account_durable_key`, the same for every version |
| Reports reading it | `dt_ap_ar_aging`, `dt_finance_pl_monthly`, `dt_finance_pnl_monthly`, `dt_gl_trial_balance` |
| Joined from | `dim_bank_account`, `dim_fixed_asset`, `fact_ap_bill`, `fact_ap_payment`, `fact_ar_invoice`, `fact_ar_receipt`, `fact_corporate_spend`, `fact_general_ledger`, `fact_gl_period_balance`, `fact_inventory_transaction`, `fact_revenue_schedule` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `parent_account_key` | `dim_gl_account` (durable key) | parent_account_id | parent or manager |

Quality rules (warnings, from `meta.dq`): must be filled: `gl_account_key`, `account_number`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `gl_account_key` | derived | added by the model |
| `parent_account_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `account_number` | varchar(50) | business key |
| `account_name` | varchar(500) |  |
| `account_type` | varchar(50) |  |
| `account_sub_type` | varchar(100) |  |
| `account_category` | varchar(100) |  |
| `financial_statement` | varchar(50) |  |
| `financial_statement_section` | varchar(100) |  |
| `parent_account_id` | varchar |  |
| `account_level` | number(2,0) |  |
| `account_path` | varchar(1000) |  |
| `is_summary_account` | boolean |  |
| `is_detail_account` | boolean |  |
| `normal_balance` | varchar(20) |  |
| `is_active` | boolean |  |
| `is_bank_account` | boolean |  |
| `is_reconcilable` | boolean |  |
| `tax_line_id` | varchar |  |
| `is_tax_related` | boolean |  |
| `allow_manual_journal` | boolean |  |
| `currency_code` | varchar(3) |  |
| `current_balance` | number(18,2) |  |
| `opening_balance` | number(18,2) |  |
| `description` | varchar |  |
| `account_code_alternative` | varchar(50) |  |
| `sub_account_code` | varchar(50) |  |
| `account_class` | varchar(50) |  |
| `cash_flow_category` | varchar(50) |  |
| `group_account_number` | varchar(50) |  |
| `is_intercompany` | boolean |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `attributes` | variant |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### dim_lease

Lease dimension: one row per version of each lease, with an unknown member.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.FINANCE.stg_dim_lease` |
| Key | `lease_key`, a hash of the business key |
| Business key | `lease_id` |
| History table | `ods_lease` |
| Durable key | `lease_durable_key`, the same for every version |
| Joined from | `fact_lease_schedule` |
| Joins to | `dim_legal_entity`, `dim_vendor` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `vendor_key` | `dim_vendor` | vendor_id | version in force at event time; domain `reference_data` |
| `legal_entity_key` | `dim_legal_entity` | legal_entity_id | version in force at event time; domain `reference_data` |

Quality rules (warnings, from `meta.dq`): must be filled: `lease_key`, `lease_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `lease_key` | derived | added by the model |
| `vendor_key` | derived | added by the model |
| `legal_entity_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `lease_id` | varchar | business key |
| `vendor_id` | varchar |  |
| `legal_entity_id` | varchar |  |
| `asset_description` | varchar(255) |  |
| `lease_type` | varchar(50) |  |
| `currency_code` | varchar(3) |  |
| `start_date` | date |  |
| `end_date` | date |  |
| `payment_frequency` | varchar(50) |  |
| `lease_status` | varchar(50) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### dim_loan

Loan dimension: one row per version of each loan, with an unknown member.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.FINANCE.stg_dim_loan` |
| Key | `loan_key`, a hash of the business key |
| Business key | `loan_id` |
| History table | `ods_loan` |
| Durable key | `loan_durable_key`, the same for every version |
| Joined from | `fact_loan_schedule` |
| Joins to | `dim_legal_entity` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `legal_entity_key` | `dim_legal_entity` | legal_entity_id | version in force at event time; domain `reference_data` |

Quality rules (warnings, from `meta.dq`): must be filled: `loan_key`, `loan_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `loan_key` | derived | added by the model |
| `legal_entity_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `loan_id` | varchar | business key |
| `legal_entity_id` | varchar |  |
| `lender_name` | varchar(255) |  |
| `loan_type` | varchar(50) |  |
| `currency_code` | varchar(3) |  |
| `principal_amount` | number(18,2) |  |
| `interest_rate` | number(9,6) |  |
| `start_date` | date |  |
| `maturity_date` | date |  |
| `loan_status` | varchar(50) |  |
| `covenant_description` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### dim_tax_code

Tax code dimension: one row per version of each tax code, with an unknown member.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.FINANCE.stg_dim_tax_code` |
| Key | `tax_code_key`, a hash of the business key |
| Business key | `tax_code_id` |
| History table | `ods_tax_code` |
| Durable key | `tax_code_durable_key`, the same for every version |
| Reports reading it | `dt_tax_return_summary` |
| Joined from | `fact_tax_transaction` |

Quality rules (warnings, from `meta.dq`): must be filled: `tax_code_key`, `tax_code_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `tax_code_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `tax_code_id` | varchar | business key |
| `tax_code` | varchar(50) |  |
| `tax_code_name` | varchar(255) |  |
| `tax_type` | varchar(50) |  |
| `jurisdiction` | varchar(100) |  |
| `tax_rate` | number(9,6) |  |
| `is_recoverable` | boolean |  |
| `is_active` | boolean |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_ap_bill

Accounts Payable bill/vendor invoice fact at line item grain from the accounting system. Links to SUPPLY_CHAIN.FACT_PURCHASE_ORDER via PURCHASE_ORDER_ID for procurement tracking. Tracks payment status, aging, early payment discounts, and approval workflow for cash flow management and vendor relationship optimisation. dbt composite model: Fact; key ap_bill_key is a hash of the grain (bill_id, line_number); feed INTEGRATED_DB.FINANCE.stg_fact_ap_bill.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.FINANCE.stg_fact_ap_bill` |
| Key | `ap_bill_key`, a hash of the grain |
| Grain | `bill_id`, `line_number` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_ap_aging_summary`, `dt_ap_payments_monthly`, `vw_cash_forecast` |
| Joins to | `dim_cost_center`, `dim_currency`, `dim_employee`, `dim_gl_account`, `dim_legal_entity`, `dim_location`, `dim_vendor` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `vendor_key` | `dim_vendor` | vendor_id | version in force at event time; domain `reference_data` |
| `gl_account_key` | `dim_gl_account` | gl_account_id | version in force at event time; domain `finance` |
| `location_key` | `dim_location` | location_id | version in force at event time; domain `reference_data` |
| `employee_key` | `dim_employee` | employee_id | version in force at event time; domain `reference_data` |
| `currency_key` | `dim_currency` | currency_id | version in force at event time; domain `reference_data` |
| `approved_by_key` | `dim_employee` | approved_by_id | version in force at event time; domain `reference_data` |
| `legal_entity_key` | `dim_legal_entity` | legal_entity_id | version in force at event time; domain `reference_data` |
| `cost_center_key` | `dim_cost_center` | cost_center_id | version in force at event time; domain `finance` |

Derived columns: `bill_date_key`, `due_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `ap_bill_key`, `bill_id`, `line_number`; zero or more: `quantity`, `discount_days`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `ap_bill_key` | derived | added by the model |
| `vendor_key` | derived | added by the model |
| `gl_account_key` | derived | added by the model |
| `location_key` | derived | added by the model |
| `employee_key` | derived | added by the model |
| `currency_key` | derived | added by the model |
| `approved_by_key` | derived | added by the model |
| `legal_entity_key` | derived | added by the model |
| `cost_center_key` | derived | added by the model |
| `bill_date_key` | derived | added by the model |
| `due_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `bill_id` | varchar | business key |
| `bill_number` | varchar(100) |  |
| `line_number` | number(5,0) | business key |
| `bill_date` | date |  |
| `due_date` | date |  |
| `vendor_id` | varchar |  |
| `gl_account_id` | varchar |  |
| `location_id` | varchar |  |
| `legal_entity_id` | varchar |  |
| `cost_center_id` | varchar |  |
| `employee_id` | varchar |  |
| `item_description` | varchar |  |
| `quantity` | number(18,4) |  |
| `unit_cost` | number(18,4) |  |
| `line_amount` | number(18,2) |  |
| `tax_amount` | number(18,2) |  |
| `line_total` | number(18,2) |  |
| `bill_subtotal` | number(18,2) |  |
| `bill_tax_total` | number(18,2) |  |
| `bill_total` | number(18,2) |  |
| `currency_code` | varchar(3) |  |
| `currency_id` | varchar |  |
| `amount_paid` | number(18,2) |  |
| `amount_due` | number(18,2) |  |
| `payment_status` | varchar(50) |  |
| `is_paid` | boolean |  |
| `paid_date` | date |  |
| `days_outstanding` | number(10,0) |  |
| `days_until_due` | number(10,0) |  |
| `is_overdue` | boolean |  |
| `aging_bucket` | varchar(20) |  |
| `purchase_order_id` | varchar |  |
| `purchase_order_line_number` | number(5,0) |  |
| `is_from_po` | boolean |  |
| `bill_type` | varchar(50) |  |
| `is_credit_note` | boolean |  |
| `original_bill_id` | varchar |  |
| `is_recurring` | boolean |  |
| `payment_terms` | varchar(100) |  |
| `discount_percentage` | number(5,2) |  |
| `discount_days` | number(5,0) |  |
| `discount_available` | number(18,2) |  |
| `is_approved` | boolean |  |
| `approved_by_id` | varchar |  |
| `approved_date` | date |  |
| `approval_level` | number(2,0) |  |
| `is_1099_eligible` | boolean |  |
| `tax_id` | varchar |  |
| `department_name` | varchar(255) |  |
| `project_id` | varchar |  |
| `class_name` | varchar(255) |  |
| `loaded_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `source_record_id` | varchar |  |
| `batch_id` | varchar |  |

</details>

### fact_ap_payment

Payments made to suppliers and the bills each paid, with early-payment discounts offered and taken. Feeds days-payable, discount capture and procure-to-pay reports. dbt composite model: Fact; key ap_payment_key is a hash of the grain (payment_id, application_line_number); feed INTEGRATED_DB.FINANCE.stg_fact_ap_payment.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.FINANCE.stg_fact_ap_payment` |
| Key | `ap_payment_key`, a hash of the grain |
| Grain | `payment_id`, `application_line_number` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_ap_payments_monthly` |
| Joins to | `dim_currency`, `dim_employee`, `dim_gl_account`, `dim_legal_entity`, `dim_vendor` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `vendor_key` | `dim_vendor` | vendor_id | version in force at event time; domain `reference_data` |
| `legal_entity_key` | `dim_legal_entity` | legal_entity_id | version in force at event time; domain `reference_data` |
| `bank_gl_account_key` | `dim_gl_account` | bank_gl_account_id | version in force at event time; domain `finance` |
| `currency_key` | `dim_currency` | currency_code | version in force at event time; domain `reference_data` |
| `approved_by_key` | `dim_employee` | approved_by_id | version in force at event time; domain `reference_data` |
| `created_by_key` | `dim_employee` | created_by_id | version in force at event time; domain `reference_data` |

Derived columns: `payment_date_key`, `bill_date_key`, `bill_due_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `ap_payment_key`, `payment_id`, `application_line_number`; zero or more: `discount_available_amount`, `discount_taken_amount`; not in the future: `payment_date`; `bill_date` not after `payment_date`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `ap_payment_key` | derived | added by the model |
| `vendor_key` | derived | added by the model |
| `legal_entity_key` | derived | added by the model |
| `bank_gl_account_key` | derived | added by the model |
| `currency_key` | derived | added by the model |
| `approved_by_key` | derived | added by the model |
| `created_by_key` | derived | added by the model |
| `payment_date_key` | derived | added by the model |
| `bill_date_key` | derived | added by the model |
| `bill_due_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `payment_id` | varchar | business key |
| `application_line_number` | number(5,0) | business key |
| `payment_number` | varchar(100) |  |
| `payment_date` | date |  |
| `cleared_date` | date |  |
| `vendor_id` | varchar |  |
| `legal_entity_id` | varchar |  |
| `bill_id` | varchar |  |
| `bill_date` | date |  |
| `bill_due_date` | date |  |
| `discount_due_date` | date |  |
| `payment_method` | varchar(50) |  |
| `bank_gl_account_id` | varchar |  |
| `currency_code` | varchar(3) |  |
| `exchange_rate` | number(18,10) |  |
| `payment_amount` | number(18,2) |  |
| `discount_available_amount` | number(18,2) |  |
| `discount_taken_amount` | number(18,2) |  |
| `functional_amount` | number(18,2) |  |
| `realised_fx_gain_loss` | number(18,2) |  |
| `payment_status` | varchar(50) |  |
| `is_void` | boolean |  |
| `approved_by_id` | varchar |  |
| `created_by_id` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### fact_ar_invoice

Accounts Receivable invoice fact at line item grain from the accounting system. Links to ORDERS facts via ORDER_ID for revenue recognition and to REFERENCE_DATA.DIM_CUSTOMER for AR aging analytics. Tracks payment status, aging, and collection metrics for cash flow forecasting. dbt composite model: Fact; key ar_invoice_key is a hash of the grain (invoice_id, line_number); feed INTEGRATED_DB.FINANCE.stg_fact_ar_invoice.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.FINANCE.stg_fact_ar_invoice` |
| Key | `ar_invoice_key`, a hash of the grain |
| Grain | `invoice_id`, `line_number` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_ar_aging_summary`, `dt_ar_collections_monthly`, `vw_cash_forecast` |
| Joins to | `dim_currency`, `dim_customer`, `dim_gl_account`, `dim_legal_entity`, `dim_location`, `dim_product` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |
| `gl_account_key` | `dim_gl_account` | gl_account_id | version in force at event time; domain `finance` |
| `product_key` | `dim_product` | product_id | version in force at event time; domain `products` |
| `location_key` | `dim_location` | location_id | version in force at event time; domain `reference_data` |
| `currency_key` | `dim_currency` | currency_id | version in force at event time; domain `reference_data` |
| `legal_entity_key` | `dim_legal_entity` | legal_entity_id | version in force at event time; domain `reference_data` |

Derived columns: `invoice_date_key`, `due_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `ar_invoice_key`, `invoice_id`, `line_number`; zero or more: `quantity`, `discount_days`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `ar_invoice_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `gl_account_key` | derived | added by the model |
| `product_key` | derived | added by the model |
| `location_key` | derived | added by the model |
| `currency_key` | derived | added by the model |
| `legal_entity_key` | derived | added by the model |
| `invoice_date_key` | derived | added by the model |
| `due_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `invoice_id` | varchar | business key |
| `invoice_number` | varchar(100) |  |
| `line_number` | number(5,0) | business key |
| `invoice_date` | date |  |
| `due_date` | date |  |
| `customer_id` | varchar |  |
| `gl_account_id` | varchar |  |
| `product_id` | varchar |  |
| `location_id` | varchar |  |
| `legal_entity_id` | varchar |  |
| `item_description` | varchar |  |
| `quantity` | number(18,4) |  |
| `unit_price` | number(18,4) |  |
| `line_amount` | number(18,2) |  |
| `discount_amount` | number(18,2) |  |
| `tax_amount` | number(18,2) |  |
| `line_total` | number(18,2) |  |
| `invoice_subtotal` | number(18,2) |  |
| `invoice_tax_total` | number(18,2) |  |
| `invoice_total` | number(18,2) |  |
| `currency_code` | varchar(3) |  |
| `currency_id` | varchar |  |
| `amount_paid` | number(18,2) |  |
| `amount_due` | number(18,2) |  |
| `payment_status` | varchar(50) |  |
| `is_paid` | boolean |  |
| `paid_date` | date |  |
| `days_outstanding` | number(10,0) |  |
| `days_overdue` | number(10,0) |  |
| `is_overdue` | boolean |  |
| `aging_bucket` | varchar(20) |  |
| `order_id` | varchar |  |
| `is_from_order` | boolean |  |
| `invoice_type` | varchar(50) |  |
| `is_credit_memo` | boolean |  |
| `original_invoice_id` | varchar |  |
| `payment_terms` | varchar(100) |  |
| `discount_percentage` | number(5,2) |  |
| `discount_days` | number(5,0) |  |
| `is_written_off` | boolean |  |
| `write_off_date` | date |  |
| `write_off_amount` | number(18,2) |  |
| `loaded_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `source_record_id` | varchar |  |
| `batch_id` | varchar |  |

</details>

### fact_ar_receipt

Customer payments received and how each was applied to invoices (cash application), with discounts, write-offs and reversals. Feeds collections, days-to-pay and cash reports. dbt composite model: Fact; key ar_receipt_key is a hash of the grain (receipt_id, application_line_number); feed INTEGRATED_DB.FINANCE.stg_fact_ar_receipt.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.FINANCE.stg_fact_ar_receipt` |
| Key | `ar_receipt_key`, a hash of the grain |
| Grain | `receipt_id`, `application_line_number` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_ar_collections_monthly` |
| Joins to | `dim_currency`, `dim_customer`, `dim_gl_account`, `dim_legal_entity` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |
| `legal_entity_key` | `dim_legal_entity` | legal_entity_id | version in force at event time; domain `reference_data` |
| `bank_gl_account_key` | `dim_gl_account` | bank_gl_account_id | version in force at event time; domain `finance` |
| `currency_key` | `dim_currency` | currency_code | version in force at event time; domain `reference_data` |

Derived columns: `receipt_date_key`, `invoice_date_key`, `invoice_due_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `ar_receipt_key`, `receipt_id`, `application_line_number`; zero or more: `discount_taken_amount`, `write_off_amount`; not in the future: `receipt_date`; `invoice_date` not after `receipt_date`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `ar_receipt_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `legal_entity_key` | derived | added by the model |
| `bank_gl_account_key` | derived | added by the model |
| `currency_key` | derived | added by the model |
| `receipt_date_key` | derived | added by the model |
| `invoice_date_key` | derived | added by the model |
| `invoice_due_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `receipt_id` | varchar | business key |
| `application_line_number` | number(5,0) | business key |
| `receipt_number` | varchar(100) |  |
| `receipt_date` | date |  |
| `value_date` | date |  |
| `customer_id` | varchar |  |
| `legal_entity_id` | varchar |  |
| `invoice_id` | varchar |  |
| `invoice_date` | date |  |
| `invoice_due_date` | date |  |
| `payment_method` | varchar(50) |  |
| `bank_gl_account_id` | varchar |  |
| `currency_code` | varchar(3) |  |
| `exchange_rate` | number(18,10) |  |
| `receipt_amount` | number(18,2) |  |
| `applied_amount` | number(18,2) |  |
| `unapplied_amount` | number(18,2) |  |
| `discount_taken_amount` | number(18,2) |  |
| `write_off_amount` | number(18,2) |  |
| `functional_amount` | number(18,2) |  |
| `realised_fx_gain_loss` | number(18,2) |  |
| `receipt_status` | varchar(50) |  |
| `is_reversed` | boolean |  |
| `reversal_reason` | varchar(255) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### fact_asset_depreciation

Depreciation of each fixed asset by period and depreciation book: charge, accumulated depreciation, impairment and net book value. dbt composite model: Fact; key asset_depreciation_key is a hash of the grain (asset_id, depreciation_book, fiscal_year, fiscal_period); feed INTEGRATED_DB.FINANCE.stg_fact_asset_depreciation.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.FINANCE.stg_fact_asset_depreciation` |
| Key | `asset_depreciation_key`, a hash of the grain |
| Grain | `asset_id`, `depreciation_book`, `fiscal_year`, `fiscal_period` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_fixed_asset_rollforward` |
| Joins to | `dim_accounting_period`, `dim_currency`, `dim_fixed_asset`, `dim_legal_entity` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `fixed_asset_key` | `dim_fixed_asset` | asset_id | version in force at event time; domain `finance` |
| `legal_entity_key` | `dim_legal_entity` | legal_entity_id | version in force at event time; domain `reference_data` |
| `accounting_period_key` | `dim_accounting_period` | legal_entity_id, fiscal_year, fiscal_period | domain `finance` |
| `currency_key` | `dim_currency` | currency_code | version in force at event time; domain `reference_data` |

Derived columns: `period_end_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `asset_depreciation_key`, `asset_id`, `depreciation_book`, `fiscal_year`, `fiscal_period`; zero or more: `accumulated_depreciation`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `asset_depreciation_key` | derived | added by the model |
| `fixed_asset_key` | derived | added by the model |
| `legal_entity_key` | derived | added by the model |
| `accounting_period_key` | derived | added by the model |
| `currency_key` | derived | added by the model |
| `period_end_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `asset_id` | varchar | business key |
| `depreciation_book` | varchar(50) | business key |
| `fiscal_year` | number(4,0) | business key |
| `fiscal_period` | number(2,0) | business key |
| `legal_entity_id` | varchar |  |
| `period_end_date` | date |  |
| `currency_code` | varchar(3) |  |
| `cost_basis` | number(18,2) |  |
| `depreciation_amount` | number(18,2) |  |
| `accumulated_depreciation` | number(18,2) |  |
| `impairment_amount` | number(18,2) |  |
| `revaluation_amount` | number(18,2) |  |
| `net_book_value` | number(18,2) |  |
| `disposal_gain_loss` | number(18,2) |  |
| `is_disposed_in_period` | boolean |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### fact_bank_transaction

One row per line on a bank statement, with whether it has been matched to the ledger or a payment.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.FINANCE.stg_fact_bank_transaction` |
| Key | `bank_transaction_key`, a hash of the grain |
| Grain | `bank_transaction_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_bank_reconciliation_monthly`, `dt_payout_reconciliation` |
| Joins to | `dim_bank_account`, `dim_currency`, `dim_legal_entity` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `bank_account_key` | `dim_bank_account` | bank_account_id | version in force at event time; domain `finance` |
| `legal_entity_key` | `dim_legal_entity` | legal_entity_id | version in force at event time; domain `reference_data` |
| `currency_key` | `dim_currency` | currency_id | version in force at event time; domain `reference_data` |

Derived columns: `transaction_date_key`, `value_date_key`, `reconciled_date_key`, `is_reconciled`.

Quality rules (warnings, from `meta.dq`): must be filled: `bank_transaction_key`, `bank_transaction_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `bank_transaction_key` | derived | added by the model |
| `bank_account_key` | derived | added by the model |
| `legal_entity_key` | derived | added by the model |
| `currency_key` | derived | added by the model |
| `transaction_date_key` | derived | added by the model |
| `value_date_key` | derived | added by the model |
| `reconciled_date_key` | derived | added by the model |
| `is_reconciled` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `bank_transaction_id` | varchar | business key |
| `bank_account_id` | varchar |  |
| `legal_entity_id` | varchar |  |
| `currency_id` | varchar |  |
| `transaction_date` | date |  |
| `value_date` | date |  |
| `transaction_type` | varchar(50) |  |
| `transaction_amount` | number(18,2) |  |
| `amount_reporting_currency` | number(18,2) |  |
| `exchange_rate` | number(18,10) |  |
| `counterparty_name` | varchar(255) |  |
| `bank_reference` | varchar(255) |  |
| `transaction_description` | varchar |  |
| `reconciliation_status` | varchar(50) |  |
| `reconciled_date` | date |  |
| `matched_journal_entry_id` | varchar |  |
| `matched_payment_id` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_corporate_spend

Corporate spend fact table integrating card, expense and legal spend systems. Tracks employee expenses, approvals, and GL coding. dbt composite model: Fact; key spend_key is a hash of the grain (transaction_id); feed INTEGRATED_DB.FINANCE.stg_fact_corporate_spend.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.FINANCE.stg_fact_corporate_spend` |
| Key | `spend_key`, a hash of the grain |
| Grain | `transaction_id` |
| Freshness column | `load_timestamp` |
| Joins to | `dim_currency`, `dim_employee`, `dim_gl_account`, `dim_vendor` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `vendor_key` | `dim_vendor` | vendor_id | version in force at event time; domain `reference_data` |
| `employee_key` | `dim_employee` | employee_id | version in force at event time; domain `reference_data` |
| `gl_account_key` | `dim_gl_account` | gl_account_id | version in force at event time; domain `finance` |
| `currency_key` | `dim_currency` | currency_id | version in force at event time; domain `reference_data` |
| `approved_by_employee_key` | `dim_employee` | approved_by_employee_id | version in force at event time; domain `reference_data` |

Derived columns: `transaction_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `spend_key`, `transaction_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `spend_key` | derived | added by the model |
| `vendor_key` | derived | added by the model |
| `employee_key` | derived | added by the model |
| `gl_account_key` | derived | added by the model |
| `currency_key` | derived | added by the model |
| `approved_by_employee_key` | derived | added by the model |
| `transaction_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `transaction_id` | varchar | business key |
| `vendor_id` | varchar |  |
| `employee_id` | varchar |  |
| `gl_account_id` | varchar |  |
| `currency_id` | varchar |  |
| `transaction_date` | date |  |
| `merchant_name` | varchar(255) |  |
| `expense_category` | varchar(100) |  |
| `description` | varchar |  |
| `transaction_amount` | number(18,2) |  |
| `tax_amount` | number(18,2) |  |
| `tip_amount` | number(18,2) |  |
| `amount_reporting_currency` | number(18,2) |  |
| `exchange_rate` | number(18,10) |  |
| `approval_status` | varchar(50) |  |
| `approved_by_employee_id` | varchar |  |
| `approved_date` | timestamp_ntz |  |
| `receipt_url` | varchar(500) |  |
| `has_receipt` | boolean |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_general_ledger

General Ledger fact table at journal entry line grain from the accounting system. Captures all GL transactions with debit/credit amounts, dimensional attributes (customer, vendor, department, class), and source document references. Enables financial reporting, balance sheet/P and L analysis, and audit trail tracking. dbt composite model: Fact; key gl_transaction_key is a hash of the grain (journal_entry_id, line_number); feed INTEGRATED_DB.FINANCE.stg_fact_general_ledger.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.FINANCE.stg_fact_general_ledger` |
| Key | `gl_transaction_key`, a hash of the grain |
| Grain | `journal_entry_id`, `line_number` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_ap_ar_aging`, `dt_cash_flow_monthly`, `dt_finance_pl_monthly`, `dt_finance_pnl_monthly`, `dt_gl_trial_balance`, `dt_journal_entry_testing`, `dt_period_close_status` |
| Joins to | `dim_cost_center`, `dim_currency`, `dim_customer`, `dim_employee`, `dim_gl_account`, `dim_legal_entity`, `dim_location`, `dim_vendor` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `gl_account_key` | `dim_gl_account` | gl_account_id | version in force at event time; domain `finance` |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |
| `vendor_key` | `dim_vendor` | vendor_id | version in force at event time; domain `reference_data` |
| `employee_key` | `dim_employee` | employee_id | version in force at event time; domain `reference_data` |
| `location_key` | `dim_location` | location_id | version in force at event time; domain `reference_data` |
| `currency_key` | `dim_currency` | currency_id | version in force at event time; domain `reference_data` |
| `approved_by_key` | `dim_employee` | approved_by_id | version in force at event time; domain `reference_data` |
| `created_by_key` | `dim_employee` | created_by_id | version in force at event time; domain `reference_data` |
| `legal_entity_key` | `dim_legal_entity` | legal_entity_id | version in force at event time; domain `reference_data` |
| `cost_center_key` | `dim_cost_center` | cost_center_id | version in force at event time; domain `finance` |
| `intercompany_legal_entity_key` | `dim_legal_entity` | intercompany_legal_entity_id | version in force at event time; domain `reference_data` |

Derived columns: `transaction_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `gl_transaction_key`, `journal_entry_id`, `line_number`; zero or more: `quantity`; not in the future: `transaction_timestamp`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `gl_transaction_key` | derived | added by the model |
| `gl_account_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `vendor_key` | derived | added by the model |
| `employee_key` | derived | added by the model |
| `location_key` | derived | added by the model |
| `currency_key` | derived | added by the model |
| `approved_by_key` | derived | added by the model |
| `created_by_key` | derived | added by the model |
| `legal_entity_key` | derived | added by the model |
| `cost_center_key` | derived | added by the model |
| `intercompany_legal_entity_key` | derived | added by the model |
| `transaction_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `journal_entry_id` | varchar | business key |
| `journal_entry_number` | varchar(100) |  |
| `line_number` | number(5,0) | business key |
| `transaction_timestamp` | timestamp_ntz |  |
| `posting_date_key` | number(8,0) |  |
| `period_name` | varchar(50) |  |
| `fiscal_year` | number(4,0) |  |
| `fiscal_quarter` | number(1,0) |  |
| `fiscal_month` | number(2,0) |  |
| `gl_account_id` | varchar |  |
| `customer_id` | varchar |  |
| `vendor_id` | varchar |  |
| `employee_id` | varchar |  |
| `location_id` | varchar |  |
| `department_name` | varchar(255) |  |
| `class_name` | varchar(255) |  |
| `legal_entity_id` | varchar |  |
| `cost_center_id` | varchar |  |
| `intercompany_legal_entity_id` | varchar |  |
| `project_id` | varchar |  |
| `posted_timestamp` | timestamp_ntz |  |
| `debit_amount` | number(18,2) |  |
| `credit_amount` | number(18,2) |  |
| `net_amount` | number(18,2) |  |
| `currency_code` | varchar(3) |  |
| `currency_id` | varchar |  |
| `exchange_rate` | number(18,10) |  |
| `base_currency_debit` | number(18,2) |  |
| `base_currency_credit` | number(18,2) |  |
| `base_currency_net` | number(18,2) |  |
| `quantity` | number(18,4) |  |
| `unit_of_measure` | varchar(20) |  |
| `transaction_type` | varchar(50) |  |
| `transaction_source` | varchar(100) |  |
| `is_manual_entry` | boolean |  |
| `is_system_generated` | boolean |  |
| `is_adjustment` | boolean |  |
| `is_recurring` | boolean |  |
| `is_closing_entry` | boolean |  |
| `line_description` | varchar |  |
| `memo` | varchar |  |
| `is_reversing` | boolean |  |
| `reversal_date` | date |  |
| `original_transaction_id` | varchar |  |
| `is_posted` | boolean |  |
| `is_approved` | boolean |  |
| `approved_by_id` | varchar |  |
| `approved_date` | date |  |
| `created_by_id` | varchar |  |
| `is_reconciled` | boolean |  |
| `reconciliation_date` | date |  |
| `reconciliation_id` | varchar |  |
| `source_document_type` | varchar(100) |  |
| `source_document_id` | varchar |  |
| `source_document_number` | varchar(100) |  |
| `journal_batch_number` | varchar(50) |  |
| `loaded_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `source_record_id` | varchar |  |
| `batch_id` | varchar |  |

</details>

### fact_gl_period_balance

General ledger balances by entity, account, cost centre and period for actuals, budgets and forecasts (the trial balance an ERP exports). Feeds the balance sheet, budget variance and working capital reports. Debits positive, credits negative. dbt composite model: Fact; key gl_period_balance_key is a hash of the grain (legal_entity_id, gl_account_id, cost_center_id, fiscal_year, fiscal_period, scenario, scenario_version, intercompany_legal_entity_id); feed INTEGRATED_DB.FINANCE.stg_fact_gl_period_balance.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.FINANCE.stg_fact_gl_period_balance` |
| Key | `gl_period_balance_key`, a hash of the grain |
| Grain | `legal_entity_id`, `gl_account_id`, `cost_center_id`, `fiscal_year`, `fiscal_period`, `scenario`, `scenario_version`, `intercompany_legal_entity_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_balance_sheet_monthly`, `dt_gl_budget_variance_monthly`, `dt_intercompany_reconciliation`, `dt_working_capital_monthly`, `vw_finance_forecast_period` |
| Joins to | `dim_accounting_period`, `dim_cost_center`, `dim_currency`, `dim_gl_account`, `dim_legal_entity` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `legal_entity_key` | `dim_legal_entity` | legal_entity_id | version in force at event time; domain `reference_data` |
| `gl_account_key` | `dim_gl_account` | gl_account_id | version in force at event time; domain `finance` |
| `cost_center_key` | `dim_cost_center` | cost_center_id | version in force at event time; domain `finance` |
| `accounting_period_key` | `dim_accounting_period` | legal_entity_id, fiscal_year, fiscal_period | domain `finance` |
| `intercompany_legal_entity_key` | `dim_legal_entity` | intercompany_legal_entity_id | version in force at event time; domain `reference_data` |
| `currency_key` | `dim_currency` | functional_currency_code | version in force at event time; domain `reference_data` |

Derived columns: `period_end_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `gl_period_balance_key`, `legal_entity_id`, `gl_account_id`, `fiscal_year`, `fiscal_period`, `scenario`; zero or more: `period_debit`, `period_credit`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `gl_period_balance_key` | derived | added by the model |
| `legal_entity_key` | derived | added by the model |
| `gl_account_key` | derived | added by the model |
| `cost_center_key` | derived | added by the model |
| `accounting_period_key` | derived | added by the model |
| `intercompany_legal_entity_key` | derived | added by the model |
| `currency_key` | derived | added by the model |
| `period_end_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `legal_entity_id` | varchar | business key |
| `gl_account_id` | varchar | business key |
| `cost_center_id` | varchar | business key |
| `fiscal_year` | number(4,0) | business key |
| `fiscal_period` | number(2,0) | business key |
| `scenario` | varchar(50) | business key |
| `scenario_version` | varchar(100) | business key |
| `intercompany_legal_entity_id` | varchar | business key |
| `period_end_date` | date |  |
| `functional_currency_code` | varchar(3) |  |
| `opening_balance` | number(18,2) |  |
| `period_debit` | number(18,2) |  |
| `period_credit` | number(18,2) |  |
| `period_net` | number(18,2) |  |
| `closing_balance` | number(18,2) |  |
| `statistical_quantity` | number(18,4) |  |
| `project_id` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### fact_intercompany

One row per charge from one legal entity to another.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.FINANCE.stg_fact_intercompany` |
| Key | `intercompany_key`, a hash of the grain |
| Grain | `intercompany_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_intercompany_monthly` |
| Joins to | `dim_currency`, `dim_legal_entity` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `from_legal_entity_key` | `dim_legal_entity` | from_legal_entity_id | version in force at event time; domain `reference_data` |
| `to_legal_entity_key` | `dim_legal_entity` | to_legal_entity_id | version in force at event time; domain `reference_data` |
| `currency_key` | `dim_currency` | currency_id | version in force at event time; domain `reference_data` |

Derived columns: `transaction_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `intercompany_key`, `intercompany_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `intercompany_key` | derived | added by the model |
| `from_legal_entity_key` | derived | added by the model |
| `to_legal_entity_key` | derived | added by the model |
| `currency_key` | derived | added by the model |
| `transaction_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `intercompany_id` | varchar | business key |
| `from_legal_entity_id` | varchar |  |
| `to_legal_entity_id` | varchar |  |
| `currency_id` | varchar |  |
| `transaction_date` | date |  |
| `transaction_type` | varchar(50) |  |
| `intercompany_amount` | number(18,2) |  |
| `matched_intercompany_id` | varchar |  |
| `is_eliminated` | boolean |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_lease_schedule

One row per lease and period from the schedule the source supplies.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.FINANCE.stg_fact_lease_schedule` |
| Key | `lease_schedule_key`, a hash of the grain |
| Grain | `lease_schedule_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_lease_commitments_monthly` |
| Joins to | `dim_currency`, `dim_lease` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `lease_key` | `dim_lease` | lease_id | version in force at event time; domain `finance` |
| `currency_key` | `dim_currency` | currency_id | version in force at event time; domain `reference_data` |

Derived columns: `period_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `lease_schedule_key`, `lease_schedule_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `lease_schedule_key` | derived | added by the model |
| `lease_key` | derived | added by the model |
| `currency_key` | derived | added by the model |
| `period_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `lease_schedule_id` | varchar | business key |
| `lease_id` | varchar |  |
| `currency_id` | varchar |  |
| `period_date` | date |  |
| `payment_amount` | number(18,2) |  |
| `interest_amount` | number(18,2) |  |
| `principal_amount` | number(18,2) |  |
| `liability_balance` | number(18,2) |  |
| `right_of_use_value` | number(18,2) |  |
| `depreciation_amount` | number(18,2) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_loan_schedule

One row per loan and repayment date.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.FINANCE.stg_fact_loan_schedule` |
| Key | `loan_schedule_key`, a hash of the grain |
| Grain | `loan_schedule_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_debt_repayments_monthly` |
| Joins to | `dim_currency`, `dim_loan` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `loan_key` | `dim_loan` | loan_id | version in force at event time; domain `finance` |
| `currency_key` | `dim_currency` | currency_id | version in force at event time; domain `reference_data` |

Derived columns: `period_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `loan_schedule_key`, `loan_schedule_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `loan_schedule_key` | derived | added by the model |
| `loan_key` | derived | added by the model |
| `currency_key` | derived | added by the model |
| `period_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `loan_schedule_id` | varchar | business key |
| `loan_id` | varchar |  |
| `currency_id` | varchar |  |
| `period_date` | date |  |
| `repayment_amount` | number(18,2) |  |
| `interest_amount` | number(18,2) |  |
| `balance_outstanding` | number(18,2) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_revenue_schedule

One row per line of the revenue schedule the source system supplies: what is earned, and when.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.FINANCE.stg_fact_revenue_schedule` |
| Key | `revenue_schedule_key`, a hash of the grain |
| Grain | `revenue_schedule_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_revenue_recognition_monthly` |
| Joins to | `dim_currency`, `dim_customer`, `dim_gl_account`, `dim_legal_entity`, `dim_product` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |
| `product_key` | `dim_product` | product_id | version in force at event time; domain `products` |
| `gl_account_key` | `dim_gl_account` | gl_account_id | version in force at event time; domain `finance` |
| `legal_entity_key` | `dim_legal_entity` | legal_entity_id | version in force at event time; domain `reference_data` |
| `currency_key` | `dim_currency` | currency_id | version in force at event time; domain `reference_data` |

Derived columns: `recognition_date_key`, `service_start_date_key`, `service_end_date_key`, `recognised_date_key`, `is_recognised`.

Quality rules (warnings, from `meta.dq`): must be filled: `revenue_schedule_key`, `revenue_schedule_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `revenue_schedule_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `product_key` | derived | added by the model |
| `gl_account_key` | derived | added by the model |
| `legal_entity_key` | derived | added by the model |
| `currency_key` | derived | added by the model |
| `recognition_date_key` | derived | added by the model |
| `service_start_date_key` | derived | added by the model |
| `service_end_date_key` | derived | added by the model |
| `recognised_date_key` | derived | added by the model |
| `is_recognised` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `revenue_schedule_id` | varchar | business key |
| `invoice_id` | varchar |  |
| `invoice_line_number` | number(9,0) |  |
| `contract_id` | varchar |  |
| `customer_id` | varchar |  |
| `product_id` | varchar |  |
| `gl_account_id` | varchar |  |
| `legal_entity_id` | varchar |  |
| `currency_id` | varchar |  |
| `recognition_date` | date |  |
| `service_start_date` | date |  |
| `service_end_date` | date |  |
| `scheduled_amount` | number(18,2) |  |
| `amount_reporting_currency` | number(18,2) |  |
| `recognition_status` | varchar(50) |  |
| `recognised_date` | date |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_tax_transaction

One row per tax amount on a sale or purchase, with the return period it belongs to.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.FINANCE.stg_fact_tax_transaction` |
| Key | `tax_transaction_key`, a hash of the grain |
| Grain | `tax_transaction_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_tax_return_summary` |
| Joins to | `dim_currency`, `dim_legal_entity`, `dim_tax_code` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `tax_code_key` | `dim_tax_code` | tax_code_id | version in force at event time; domain `finance` |
| `legal_entity_key` | `dim_legal_entity` | legal_entity_id | version in force at event time; domain `reference_data` |
| `currency_key` | `dim_currency` | currency_id | version in force at event time; domain `reference_data` |

Derived columns: `tax_point_date_key`, `filed_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `tax_transaction_key`, `tax_transaction_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `tax_transaction_key` | derived | added by the model |
| `tax_code_key` | derived | added by the model |
| `legal_entity_key` | derived | added by the model |
| `currency_key` | derived | added by the model |
| `tax_point_date_key` | derived | added by the model |
| `filed_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `tax_transaction_id` | varchar | business key |
| `tax_code_id` | varchar |  |
| `legal_entity_id` | varchar |  |
| `currency_id` | varchar |  |
| `source_document_type` | varchar(50) |  |
| `source_document_id` | varchar |  |
| `tax_point_date` | date |  |
| `tax_direction` | varchar(50) |  |
| `net_amount` | number(18,2) |  |
| `tax_amount` | number(18,2) |  |
| `tax_amount_reporting_currency` | number(18,2) |  |
| `return_period` | varchar(50) |  |
| `filing_status` | varchar(50) |  |
| `filed_date` | date |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### ods_bank_account

History of the bank account: every version of each record, kept by the SCD2 materialisation.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_bank_account` |

### ods_cost_center

History of the cost centre: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_cost_center.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_cost_center` |

### ods_fixed_asset

History of the fixed asset: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_fixed_asset.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_fixed_asset` |

### ods_gl_account

History of the gl account: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_gl_account.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_gl_account` |

### ods_lease

History of the lease: every version of each record, kept by the SCD2 materialisation.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_lease` |

### ods_loan

History of the loan: every version of each record, kept by the SCD2 materialisation.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_loan` |

### ods_tax_code

History of the tax code: every version of each record, kept by the SCD2 materialisation.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_tax_code` |

### stg_bank_account

Cleaned feed of the bank account, with the key and change hash the history table needs.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.FINANCE.stg_dim_bank_account` |
| Business key | `bank_account_id` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `bank_account_id` | varchar | business key |
| `legal_entity_id` | varchar |  |
| `gl_account_id` | varchar |  |
| `account_name` | varchar(255) |  |
| `bank_name` | varchar(255) |  |
| `account_number_last4` | varchar(4) |  |
| `account_type` | varchar(50) |  |
| `currency_code` | varchar(3) |  |
| `is_active` | boolean |  |
| `opened_date` | date |  |
| `closed_date` | date |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### stg_cost_center

Staging view of cost centre: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.FINANCE.stg_dim_cost_center` |
| Business key | `cost_center_id` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `cost_center_id` | varchar | business key |
| `cost_center_code` | varchar(50) |  |
| `cost_center_name` | varchar(255) |  |
| `cost_center_type` | varchar(50) |  |
| `function_name` | varchar(100) |  |
| `department_name` | varchar(255) |  |
| `parent_cost_center_id` | varchar |  |
| `legal_entity_id` | varchar |  |
| `business_unit_id` | varchar |  |
| `location_id` | varchar |  |
| `manager_employee_id` | varchar |  |
| `is_active` | boolean |  |
| `start_date` | date |  |
| `end_date` | date |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### stg_fixed_asset

Staging view of fixed asset: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.FINANCE.stg_dim_fixed_asset` |
| Business key | `asset_id` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `asset_id` | varchar | business key |
| `asset_tag` | varchar(100) |  |
| `asset_name` | varchar(255) |  |
| `asset_class` | varchar(100) |  |
| `asset_category` | varchar(100) |  |
| `legal_entity_id` | varchar |  |
| `cost_center_id` | varchar |  |
| `location_id` | varchar |  |
| `vendor_id` | varchar |  |
| `custodian_employee_id` | varchar |  |
| `asset_gl_account_id` | varchar |  |
| `accumulated_depreciation_gl_account_id` | varchar |  |
| `depreciation_expense_gl_account_id` | varchar |  |
| `acquisition_date` | date |  |
| `in_service_date` | date |  |
| `acquisition_cost` | number(18,2) |  |
| `salvage_value` | number(18,2) |  |
| `useful_life_months` | number(5,0) |  |
| `depreciation_method` | varchar(50) |  |
| `asset_status` | varchar(50) |  |
| `disposal_date` | date |  |
| `disposal_proceeds` | number(18,2) |  |
| `serial_number` | varchar(100) |  |
| `is_leased` | boolean |  |
| `purchase_order_id` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### stg_gl_account

Staging view of gl account: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.FINANCE.stg_dim_gl_account` |
| Business key | `account_number` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `account_number` | varchar(50) | business key |
| `account_name` | varchar(500) |  |
| `account_type` | varchar(50) |  |
| `account_sub_type` | varchar(100) |  |
| `account_category` | varchar(100) |  |
| `financial_statement` | varchar(50) |  |
| `financial_statement_section` | varchar(100) |  |
| `parent_account_id` | varchar |  |
| `account_level` | number(2,0) |  |
| `account_path` | varchar(1000) |  |
| `is_summary_account` | boolean |  |
| `is_detail_account` | boolean |  |
| `normal_balance` | varchar(20) |  |
| `is_active` | boolean |  |
| `is_bank_account` | boolean |  |
| `is_reconcilable` | boolean |  |
| `tax_line_id` | varchar |  |
| `is_tax_related` | boolean |  |
| `allow_manual_journal` | boolean |  |
| `currency_code` | varchar(3) |  |
| `current_balance` | number(18,2) |  |
| `opening_balance` | number(18,2) |  |
| `description` | varchar |  |
| `account_code_alternative` | varchar(50) |  |
| `sub_account_code` | varchar(50) |  |
| `account_class` | varchar(50) |  |
| `cash_flow_category` | varchar(50) |  |
| `group_account_number` | varchar(50) |  |
| `is_intercompany` | boolean |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `attributes` | variant |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### stg_lease

Cleaned feed of the lease, with the key and change hash the history table needs.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.FINANCE.stg_dim_lease` |
| Business key | `lease_id` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `lease_id` | varchar | business key |
| `vendor_id` | varchar |  |
| `legal_entity_id` | varchar |  |
| `asset_description` | varchar(255) |  |
| `lease_type` | varchar(50) |  |
| `currency_code` | varchar(3) |  |
| `start_date` | date |  |
| `end_date` | date |  |
| `payment_frequency` | varchar(50) |  |
| `lease_status` | varchar(50) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### stg_loan

Cleaned feed of the loan, with the key and change hash the history table needs.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.FINANCE.stg_dim_loan` |
| Business key | `loan_id` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `loan_id` | varchar | business key |
| `legal_entity_id` | varchar |  |
| `lender_name` | varchar(255) |  |
| `loan_type` | varchar(50) |  |
| `currency_code` | varchar(3) |  |
| `principal_amount` | number(18,2) |  |
| `interest_rate` | number(9,6) |  |
| `start_date` | date |  |
| `maturity_date` | date |  |
| `loan_status` | varchar(50) |  |
| `covenant_description` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### stg_tax_code

Cleaned feed of the tax code, with the key and change hash the history table needs.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.FINANCE.stg_dim_tax_code` |
| Business key | `tax_code_id` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `tax_code_id` | varchar | business key |
| `tax_code` | varchar(50) |  |
| `tax_code_name` | varchar(255) |  |
| `tax_type` | varchar(50) |  |
| `jurisdiction` | varchar(100) |  |
| `tax_rate` | number(9,6) |  |
| `is_recoverable` | boolean |  |
| `is_active` | boolean |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>
