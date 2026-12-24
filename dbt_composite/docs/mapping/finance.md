# Finance source-to-target mapping

Last updated: 2026-12-23 · commit 879f6d199

Each column of each model, where it comes from and how it is built. Back to the [mapping index](README.md).

## dim_accounting_period

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `accounting_period_key` | varchar | derived | md5 of the business key (legal_entity_id, fiscal_year, fiscal_period); -1 when any part is null. |  | new |
| `legal_entity_key` | varchar | derived | Hash of feed legal_entity_id finds the `dim_legal_entity` current version; -1 when it has not arrived. |  | new |
| `closed_by_employee_key` | varchar | derived | Hash of feed closed_by_id finds the `dim_employee` current version; -1 when it has not arrived. |  | new |
| `load_timestamp` | timestamp_ntz | stg_dim_accounting_period.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_dim_accounting_period.is_deleted | Passed through from the latest row. |  | new |
| `legal_entity_id` | varchar | stg_dim_accounting_period.legal_entity_id | Passed through from the latest row. |  | new |
| `fiscal_year` | number(4,0) | stg_dim_accounting_period.fiscal_year | Passed through from the latest row. |  | new |
| `fiscal_period` | number(2,0) | stg_dim_accounting_period.fiscal_period | Passed through from the latest row. |  | new |
| `period_name` | varchar(50) | stg_dim_accounting_period.period_name | Passed through from the latest row. |  | new |
| `period_start_date` | date | stg_dim_accounting_period.period_start_date | Passed through from the latest row. |  | new |
| `period_end_date` | date | stg_dim_accounting_period.period_end_date | Passed through from the latest row. |  | new |
| `fiscal_quarter` | number(1,0) | stg_dim_accounting_period.fiscal_quarter | Passed through from the latest row. |  | new |
| `is_adjustment_period` | boolean | stg_dim_accounting_period.is_adjustment_period | Passed through from the latest row. |  | new |
| `period_status` | varchar(50) | stg_dim_accounting_period.period_status | Passed through from the latest row. |  | new |
| `opened_timestamp` | timestamp_ntz | stg_dim_accounting_period.opened_timestamp | Passed through from the latest row. |  | new |
| `close_started_timestamp` | timestamp_ntz | stg_dim_accounting_period.close_started_timestamp | Passed through from the latest row. |  | new |
| `closed_timestamp` | timestamp_ntz | stg_dim_accounting_period.closed_timestamp | Passed through from the latest row. |  | new |
| `closed_by_id` | varchar | stg_dim_accounting_period.closed_by_id | Passed through from the latest row. |  | new |
| `reopen_count` | number(5,0) | stg_dim_accounting_period.reopen_count | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_dim_accounting_period.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_accounting_period.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(100) | stg_dim_accounting_period.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_dim_accounting_period.batch_id | Passed through from the latest row. |  | staging only |

## dim_bank_account

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `bank_account_key` | varchar | derived | md5 of the version's row key and its valid_from. |  | new |
| `bank_account_durable_key` | varchar | derived | md5 of the business key (bank_account_id). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. |  | new |
| `effective_from_date` | date | derived | Date of valid_from. |  | new |
| `effective_to_date` | date | derived | Day before valid_to; null while current. |  | new |
| `md5_hash` | varchar | derived | The history table's hash_diff. |  | new |
| `legal_entity_key` | varchar | derived | Hash of feed legal_entity_id finds the `dim_legal_entity` current version; -1 when it has not arrived. |  | new |
| `gl_account_key` | varchar | derived | Hash of feed gl_account_id finds the `dim_gl_account` current version; -1 when it has not arrived. |  | new |
| `load_timestamp` | timestamp_ntz | stg_dim_bank_account.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_bank_account.is_deleted | Passed through from the version's history row. |  | new |
| `bank_account_id` | varchar | stg_dim_bank_account.bank_account_id | Passed through from the version's history row. |  | new |
| `legal_entity_id` | varchar | stg_dim_bank_account.legal_entity_id | Passed through from the version's history row. |  | new |
| `gl_account_id` | varchar | stg_dim_bank_account.gl_account_id | Passed through from the version's history row. |  | new |
| `account_name` | varchar(255) | stg_dim_bank_account.account_name | Passed through from the version's history row. |  | new |
| `bank_name` | varchar(255) | stg_dim_bank_account.bank_name | Passed through from the version's history row. |  | new |
| `account_number_last4` | varchar(4) | stg_dim_bank_account.account_number_last4 | Passed through from the version's history row. |  | new |
| `account_type` | varchar(50) | stg_dim_bank_account.account_type | Passed through from the version's history row. |  | new |
| `currency_code` | varchar(3) | stg_dim_bank_account.currency_code | Passed through from the version's history row. |  | new |
| `is_active` | boolean | stg_dim_bank_account.is_active | Passed through from the version's history row. |  | new |
| `opened_date` | date | stg_dim_bank_account.opened_date | Passed through from the version's history row. |  | new |
| `closed_date` | date | stg_dim_bank_account.closed_date | Passed through from the version's history row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_dim_bank_account.record_created_timestamp | Passed through from the version's history row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_bank_account.record_updated_timestamp | Passed through from the version's history row. |  | staging only |
| `source_system` | varchar(50) | stg_dim_bank_account.source_system | Passed through from the version's history row. |  | staging only |
| `batch_id` | varchar | stg_dim_bank_account.batch_id | Passed through from the version's history row. |  | staging only |

## dim_cost_center

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `cost_center_key` | varchar | derived | md5 of the version's row key and its valid_from. |  | new |
| `cost_center_durable_key` | varchar | derived | md5 of the business key (cost_center_id). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. |  | new |
| `effective_from_date` | date | derived | Date of valid_from. |  | new |
| `effective_to_date` | date | derived | Day before valid_to; null while current. |  | new |
| `md5_hash` | varchar | derived | The history table's hash_diff. |  | new |
| `legal_entity_key` | varchar | derived | Hash of feed legal_entity_id finds the `dim_legal_entity` current version; -1 when it has not arrived. |  | new |
| `business_unit_key` | varchar | derived | Hash of feed business_unit_id matches `dim_business_unit.business_unit_key`; -1 when it has not arrived. |  | new |
| `location_key` | varchar | derived | Hash of feed location_id finds the `dim_location` current version; -1 when it has not arrived. |  | new |
| `manager_employee_key` | varchar | derived | Hash of feed manager_employee_id finds the `dim_employee` current version; -1 when it has not arrived. |  | new |
| `parent_cost_center_key` | varchar | derived | Hash of feed parent_cost_center_id gives the parent's durable key. |  | new |
| `load_timestamp` | timestamp_ntz | stg_dim_cost_center.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_cost_center.is_deleted | Passed through from the version's history row. |  | new |
| `cost_center_id` | varchar | stg_dim_cost_center.cost_center_id | Passed through from the version's history row. |  | new |
| `cost_center_code` | varchar(50) | stg_dim_cost_center.cost_center_code | Passed through from the version's history row. |  | new |
| `cost_center_name` | varchar(255) | stg_dim_cost_center.cost_center_name | Passed through from the version's history row. |  | new |
| `cost_center_type` | varchar(50) | stg_dim_cost_center.cost_center_type | Passed through from the version's history row. |  | new |
| `function_name` | varchar(100) | stg_dim_cost_center.function_name | Passed through from the version's history row. |  | new |
| `department_name` | varchar(255) | stg_dim_cost_center.department_name | Passed through from the version's history row. |  | new |
| `parent_cost_center_id` | varchar | stg_dim_cost_center.parent_cost_center_id | Passed through from the version's history row. |  | new |
| `legal_entity_id` | varchar | stg_dim_cost_center.legal_entity_id | Passed through from the version's history row. |  | new |
| `business_unit_id` | varchar | stg_dim_cost_center.business_unit_id | Passed through from the version's history row. |  | new |
| `location_id` | varchar | stg_dim_cost_center.location_id | Passed through from the version's history row. |  | new |
| `manager_employee_id` | varchar | stg_dim_cost_center.manager_employee_id | Passed through from the version's history row. |  | new |
| `is_active` | boolean | stg_dim_cost_center.is_active | Passed through from the version's history row. |  | new |
| `start_date` | date | stg_dim_cost_center.start_date | Passed through from the version's history row. |  | new |
| `end_date` | date | stg_dim_cost_center.end_date | Passed through from the version's history row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_dim_cost_center.record_created_timestamp | Passed through from the version's history row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_cost_center.record_updated_timestamp | Passed through from the version's history row. |  | staging only |
| `source_system` | varchar(100) | stg_dim_cost_center.source_system | Passed through from the version's history row. |  | staging only |
| `batch_id` | varchar | stg_dim_cost_center.batch_id | Passed through from the version's history row. |  | staging only |

## dim_fixed_asset

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `fixed_asset_key` | varchar | derived | md5 of the version's row key and its valid_from. |  | new |
| `fixed_asset_durable_key` | varchar | derived | md5 of the business key (asset_id). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. |  | new |
| `effective_from_date` | date | derived | Date of valid_from. |  | new |
| `effective_to_date` | date | derived | Day before valid_to; null while current. |  | new |
| `md5_hash` | varchar | derived | The history table's hash_diff. |  | new |
| `legal_entity_key` | varchar | derived | Hash of feed legal_entity_id finds the `dim_legal_entity` current version; -1 when it has not arrived. |  | new |
| `cost_center_key` | varchar | derived | Hash of feed cost_center_id finds the `dim_cost_center` current version; -1 when it has not arrived. |  | new |
| `location_key` | varchar | derived | Hash of feed location_id finds the `dim_location` current version; -1 when it has not arrived. |  | new |
| `vendor_key` | varchar | derived | Hash of feed vendor_id finds the `dim_vendor` current version; -1 when it has not arrived. |  | new |
| `custodian_employee_key` | varchar | derived | Hash of feed custodian_employee_id finds the `dim_employee` current version; -1 when it has not arrived. |  | new |
| `asset_gl_account_key` | varchar | derived | Hash of feed asset_gl_account_id finds the `dim_gl_account` current version; -1 when it has not arrived. |  | new |
| `accumulated_depreciation_gl_account_key` | varchar | derived | Hash of feed accumulated_depreciation_gl_account_id finds the `dim_gl_account` current version; -1 when it has not arrived. |  | new |
| `depreciation_expense_gl_account_key` | varchar | derived | Hash of feed depreciation_expense_gl_account_id finds the `dim_gl_account` current version; -1 when it has not arrived. |  | new |
| `load_timestamp` | timestamp_ntz | stg_dim_fixed_asset.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_fixed_asset.is_deleted | Passed through from the version's history row. |  | new |
| `asset_id` | varchar | stg_dim_fixed_asset.asset_id | Passed through from the version's history row. |  | new |
| `asset_tag` | varchar(100) | stg_dim_fixed_asset.asset_tag | Passed through from the version's history row. |  | new |
| `asset_name` | varchar(255) | stg_dim_fixed_asset.asset_name | Passed through from the version's history row. |  | new |
| `asset_class` | varchar(100) | stg_dim_fixed_asset.asset_class | Passed through from the version's history row. |  | new |
| `asset_category` | varchar(100) | stg_dim_fixed_asset.asset_category | Passed through from the version's history row. |  | new |
| `legal_entity_id` | varchar | stg_dim_fixed_asset.legal_entity_id | Passed through from the version's history row. |  | new |
| `cost_center_id` | varchar | stg_dim_fixed_asset.cost_center_id | Passed through from the version's history row. |  | new |
| `location_id` | varchar | stg_dim_fixed_asset.location_id | Passed through from the version's history row. |  | new |
| `vendor_id` | varchar | stg_dim_fixed_asset.vendor_id | Passed through from the version's history row. |  | new |
| `custodian_employee_id` | varchar | stg_dim_fixed_asset.custodian_employee_id | Passed through from the version's history row. |  | new |
| `asset_gl_account_id` | varchar | stg_dim_fixed_asset.asset_gl_account_id | Passed through from the version's history row. |  | new |
| `accumulated_depreciation_gl_account_id` | varchar | stg_dim_fixed_asset.accumulated_depreciation_gl_account_id | Passed through from the version's history row. |  | new |
| `depreciation_expense_gl_account_id` | varchar | stg_dim_fixed_asset.depreciation_expense_gl_account_id | Passed through from the version's history row. |  | new |
| `acquisition_date` | date | stg_dim_fixed_asset.acquisition_date | Passed through from the version's history row. |  | new |
| `in_service_date` | date | stg_dim_fixed_asset.in_service_date | Passed through from the version's history row. |  | new |
| `acquisition_cost` | number(18,2) | stg_dim_fixed_asset.acquisition_cost | Passed through from the version's history row. |  | new |
| `salvage_value` | number(18,2) | stg_dim_fixed_asset.salvage_value | Passed through from the version's history row. |  | new |
| `useful_life_months` | number(5,0) | stg_dim_fixed_asset.useful_life_months | Passed through from the version's history row. |  | new |
| `depreciation_method` | varchar(50) | stg_dim_fixed_asset.depreciation_method | Passed through from the version's history row. |  | new |
| `asset_status` | varchar(50) | stg_dim_fixed_asset.asset_status | Passed through from the version's history row. |  | new |
| `disposal_date` | date | stg_dim_fixed_asset.disposal_date | Passed through from the version's history row. |  | new |
| `disposal_proceeds` | number(18,2) | stg_dim_fixed_asset.disposal_proceeds | Passed through from the version's history row. |  | new |
| `serial_number` | varchar(100) | stg_dim_fixed_asset.serial_number | Passed through from the version's history row. |  | new |
| `is_leased` | boolean | stg_dim_fixed_asset.is_leased | Passed through from the version's history row. |  | new |
| `purchase_order_id` | varchar | stg_dim_fixed_asset.purchase_order_id | Passed through from the version's history row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_dim_fixed_asset.record_created_timestamp | Passed through from the version's history row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_fixed_asset.record_updated_timestamp | Passed through from the version's history row. |  | staging only |
| `source_system` | varchar(100) | stg_dim_fixed_asset.source_system | Passed through from the version's history row. |  | staging only |
| `batch_id` | varchar | stg_dim_fixed_asset.batch_id | Passed through from the version's history row. |  | staging only |

## dim_gl_account

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `gl_account_key` | varchar | derived | md5 of the version's row key and its valid_from. | GL_ACCOUNT_KEY | was a number; now a text hash |
| `gl_account_durable_key` | varchar | derived | md5 of the business key (account_number). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. | IS_CURRENT | same |
| `effective_from_date` | date | derived | Date of valid_from. | EFFECTIVE_FROM_DATE | same |
| `effective_to_date` | date | derived | Day before valid_to; null while current. | EFFECTIVE_TO_DATE | same |
| `md5_hash` | varchar | derived | The history table's hash_diff. | MD5_HASH | type was varchar(32) |
| `parent_account_key` | varchar | derived | Hash of feed parent_account_id gives the parent's durable key. | PARENT_ACCOUNT_KEY | was a number; now a text hash |
| `load_timestamp` | timestamp_ntz | stg_dim_gl_account.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_gl_account.is_deleted | Passed through from the version's history row. |  | new |
| `account_number` | varchar(50) | stg_dim_gl_account.account_number | Passed through from the version's history row. | ACCOUNT_NUMBER | same |
| `account_name` | varchar(500) | stg_dim_gl_account.account_name | Passed through from the version's history row. | ACCOUNT_NAME | same |
| `account_type` | varchar(50) | stg_dim_gl_account.account_type | Passed through from the version's history row. | ACCOUNT_TYPE | same |
| `account_sub_type` | varchar(100) | stg_dim_gl_account.account_sub_type | Passed through from the version's history row. | ACCOUNT_SUB_TYPE | same |
| `account_category` | varchar(100) | stg_dim_gl_account.account_category | Passed through from the version's history row. | ACCOUNT_CATEGORY | same |
| `financial_statement` | varchar(50) | stg_dim_gl_account.financial_statement | Passed through from the version's history row. | FINANCIAL_STATEMENT | same |
| `financial_statement_section` | varchar(100) | stg_dim_gl_account.financial_statement_section | Passed through from the version's history row. | FINANCIAL_STATEMENT_SECTION | same |
| `parent_account_id` | varchar | stg_dim_gl_account.parent_account_id | Passed through from the version's history row. |  | new |
| `account_level` | number(2,0) | stg_dim_gl_account.account_level | Passed through from the version's history row. | ACCOUNT_LEVEL | same |
| `account_path` | varchar(1000) | stg_dim_gl_account.account_path | Passed through from the version's history row. | ACCOUNT_PATH | same |
| `is_summary_account` | boolean | stg_dim_gl_account.is_summary_account | Passed through from the version's history row. | IS_SUMMARY_ACCOUNT | same |
| `is_detail_account` | boolean | stg_dim_gl_account.is_detail_account | Passed through from the version's history row. | IS_DETAIL_ACCOUNT | same |
| `normal_balance` | varchar(20) | stg_dim_gl_account.normal_balance | Passed through from the version's history row. | NORMAL_BALANCE | same |
| `is_active` | boolean | stg_dim_gl_account.is_active | Passed through from the version's history row. | IS_ACTIVE | same |
| `is_bank_account` | boolean | stg_dim_gl_account.is_bank_account | Passed through from the version's history row. | IS_BANK_ACCOUNT | same |
| `is_reconcilable` | boolean | stg_dim_gl_account.is_reconcilable | Passed through from the version's history row. | IS_RECONCILABLE | same |
| `tax_line_id` | varchar | stg_dim_gl_account.tax_line_id | Passed through from the version's history row. | TAX_LINE_ID | type was varchar(100) |
| `is_tax_related` | boolean | stg_dim_gl_account.is_tax_related | Passed through from the version's history row. | IS_TAX_RELATED | same |
| `allow_manual_journal` | boolean | stg_dim_gl_account.allow_manual_journal | Passed through from the version's history row. | ALLOW_MANUAL_JOURNAL | same |
| `currency_code` | varchar(3) | stg_dim_gl_account.currency_code | Passed through from the version's history row. | CURRENCY_CODE | same |
| `current_balance` | number(18,2) | stg_dim_gl_account.current_balance | Passed through from the version's history row. | CURRENT_BALANCE | same |
| `opening_balance` | number(18,2) | stg_dim_gl_account.opening_balance | Passed through from the version's history row. | OPENING_BALANCE | same |
| `description` | varchar | stg_dim_gl_account.description | Passed through from the version's history row. | DESCRIPTION | same |
| `account_code_alternative` | varchar(50) | stg_dim_gl_account.account_code_alternative | Passed through from the version's history row. | ACCOUNT_CODE_ALTERNATIVE | same |
| `sub_account_code` | varchar(50) | stg_dim_gl_account.sub_account_code | Passed through from the version's history row. |  | new |
| `account_class` | varchar(50) | stg_dim_gl_account.account_class | Passed through from the version's history row. | ACCOUNT_CLASS | same |
| `cash_flow_category` | varchar(50) | stg_dim_gl_account.cash_flow_category | Passed through from the version's history row. |  | new |
| `group_account_number` | varchar(50) | stg_dim_gl_account.group_account_number | Passed through from the version's history row. |  | new |
| `is_intercompany` | boolean | stg_dim_gl_account.is_intercompany | Passed through from the version's history row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_dim_gl_account.record_created_timestamp | Passed through from the version's history row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_gl_account.record_updated_timestamp | Passed through from the version's history row. | RECORD_UPDATED_TIMESTAMP | same |
| `attributes` | variant | stg_dim_gl_account.attributes | Passed through from the version's history row. |  | new |
| `source_system` | varchar(50) | stg_dim_gl_account.source_system | Passed through from the version's history row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_dim_gl_account.batch_id | Passed through from the version's history row. | BATCH_ID | type was number(38,0) |

## dim_lease

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `lease_key` | varchar | derived | md5 of the version's row key and its valid_from. |  | new |
| `lease_durable_key` | varchar | derived | md5 of the business key (lease_id). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. |  | new |
| `effective_from_date` | date | derived | Date of valid_from. |  | new |
| `effective_to_date` | date | derived | Day before valid_to; null while current. |  | new |
| `md5_hash` | varchar | derived | The history table's hash_diff. |  | new |
| `vendor_key` | varchar | derived | Hash of feed vendor_id finds the `dim_vendor` current version; -1 when it has not arrived. |  | new |
| `legal_entity_key` | varchar | derived | Hash of feed legal_entity_id finds the `dim_legal_entity` current version; -1 when it has not arrived. |  | new |
| `load_timestamp` | timestamp_ntz | stg_dim_lease.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_lease.is_deleted | Passed through from the version's history row. |  | new |
| `lease_id` | varchar | stg_dim_lease.lease_id | Passed through from the version's history row. |  | new |
| `vendor_id` | varchar | stg_dim_lease.vendor_id | Passed through from the version's history row. |  | new |
| `legal_entity_id` | varchar | stg_dim_lease.legal_entity_id | Passed through from the version's history row. |  | new |
| `asset_description` | varchar(255) | stg_dim_lease.asset_description | Passed through from the version's history row. |  | new |
| `lease_type` | varchar(50) | stg_dim_lease.lease_type | Passed through from the version's history row. |  | new |
| `currency_code` | varchar(3) | stg_dim_lease.currency_code | Passed through from the version's history row. |  | new |
| `start_date` | date | stg_dim_lease.start_date | Passed through from the version's history row. |  | new |
| `end_date` | date | stg_dim_lease.end_date | Passed through from the version's history row. |  | new |
| `payment_frequency` | varchar(50) | stg_dim_lease.payment_frequency | Passed through from the version's history row. |  | new |
| `lease_status` | varchar(50) | stg_dim_lease.lease_status | Passed through from the version's history row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_dim_lease.record_created_timestamp | Passed through from the version's history row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_lease.record_updated_timestamp | Passed through from the version's history row. |  | staging only |
| `source_system` | varchar(50) | stg_dim_lease.source_system | Passed through from the version's history row. |  | staging only |
| `batch_id` | varchar | stg_dim_lease.batch_id | Passed through from the version's history row. |  | staging only |

## dim_loan

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `loan_key` | varchar | derived | md5 of the version's row key and its valid_from. |  | new |
| `loan_durable_key` | varchar | derived | md5 of the business key (loan_id). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. |  | new |
| `effective_from_date` | date | derived | Date of valid_from. |  | new |
| `effective_to_date` | date | derived | Day before valid_to; null while current. |  | new |
| `md5_hash` | varchar | derived | The history table's hash_diff. |  | new |
| `legal_entity_key` | varchar | derived | Hash of feed legal_entity_id finds the `dim_legal_entity` current version; -1 when it has not arrived. |  | new |
| `load_timestamp` | timestamp_ntz | stg_dim_loan.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_loan.is_deleted | Passed through from the version's history row. |  | new |
| `loan_id` | varchar | stg_dim_loan.loan_id | Passed through from the version's history row. |  | new |
| `legal_entity_id` | varchar | stg_dim_loan.legal_entity_id | Passed through from the version's history row. |  | new |
| `lender_name` | varchar(255) | stg_dim_loan.lender_name | Passed through from the version's history row. |  | new |
| `loan_type` | varchar(50) | stg_dim_loan.loan_type | Passed through from the version's history row. |  | new |
| `currency_code` | varchar(3) | stg_dim_loan.currency_code | Passed through from the version's history row. |  | new |
| `principal_amount` | number(18,2) | stg_dim_loan.principal_amount | Passed through from the version's history row. |  | new |
| `interest_rate` | number(9,6) | stg_dim_loan.interest_rate | Passed through from the version's history row. |  | new |
| `start_date` | date | stg_dim_loan.start_date | Passed through from the version's history row. |  | new |
| `maturity_date` | date | stg_dim_loan.maturity_date | Passed through from the version's history row. |  | new |
| `loan_status` | varchar(50) | stg_dim_loan.loan_status | Passed through from the version's history row. |  | new |
| `covenant_description` | varchar | stg_dim_loan.covenant_description | Passed through from the version's history row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_dim_loan.record_created_timestamp | Passed through from the version's history row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_loan.record_updated_timestamp | Passed through from the version's history row. |  | staging only |
| `source_system` | varchar(50) | stg_dim_loan.source_system | Passed through from the version's history row. |  | staging only |
| `batch_id` | varchar | stg_dim_loan.batch_id | Passed through from the version's history row. |  | staging only |

## dim_tax_code

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `tax_code_key` | varchar | derived | md5 of the version's row key and its valid_from. |  | new |
| `tax_code_durable_key` | varchar | derived | md5 of the business key (tax_code_id). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. |  | new |
| `effective_from_date` | date | derived | Date of valid_from. |  | new |
| `effective_to_date` | date | derived | Day before valid_to; null while current. |  | new |
| `md5_hash` | varchar | derived | The history table's hash_diff. |  | new |
| `load_timestamp` | timestamp_ntz | stg_dim_tax_code.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_tax_code.is_deleted | Passed through from the version's history row. |  | new |
| `tax_code_id` | varchar | stg_dim_tax_code.tax_code_id | Passed through from the version's history row. |  | new |
| `tax_code` | varchar(50) | stg_dim_tax_code.tax_code | Passed through from the version's history row. |  | new |
| `tax_code_name` | varchar(255) | stg_dim_tax_code.tax_code_name | Passed through from the version's history row. |  | new |
| `tax_type` | varchar(50) | stg_dim_tax_code.tax_type | Passed through from the version's history row. |  | new |
| `jurisdiction` | varchar(100) | stg_dim_tax_code.jurisdiction | Passed through from the version's history row. |  | new |
| `tax_rate` | number(9,6) | stg_dim_tax_code.tax_rate | Passed through from the version's history row. |  | new |
| `is_recoverable` | boolean | stg_dim_tax_code.is_recoverable | Passed through from the version's history row. |  | new |
| `is_active` | boolean | stg_dim_tax_code.is_active | Passed through from the version's history row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_dim_tax_code.record_created_timestamp | Passed through from the version's history row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_tax_code.record_updated_timestamp | Passed through from the version's history row. |  | staging only |
| `source_system` | varchar(50) | stg_dim_tax_code.source_system | Passed through from the version's history row. |  | staging only |
| `batch_id` | varchar | stg_dim_tax_code.batch_id | Passed through from the version's history row. |  | staging only |

## fact_ap_bill

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `ap_bill_key` | varchar | derived | md5 of the grain (bill_id, line_number); empty parts allowed. | AP_BILL_KEY | was a number; now a text hash |
| `vendor_key` | varchar | derived | Hash of feed vendor_id finds the `dim_vendor` version in force at the event time; -1 when it has not arrived. | VENDOR_KEY | was a number; now a text hash |
| `gl_account_key` | varchar | derived | Hash of feed gl_account_id finds the `dim_gl_account` version in force at the event time; -1 when it has not arrived. | GL_ACCOUNT_KEY | was a number; now a text hash |
| `location_key` | varchar | derived | Hash of feed location_id finds the `dim_location` version in force at the event time; -1 when it has not arrived. | LOCATION_KEY | was a number; now a text hash |
| `employee_key` | varchar | derived | Hash of feed employee_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. | EMPLOYEE_KEY | was a number; now a text hash |
| `currency_key` | varchar | derived | Hash of feed currency_id finds the `dim_currency` version in force at the event time; -1 when it has not arrived. | CURRENCY_KEY | was a number; now a text hash |
| `approved_by_key` | varchar | derived | Hash of feed approved_by_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. | APPROVED_BY_KEY | was a number; now a text hash |
| `legal_entity_key` | varchar | derived | Hash of feed legal_entity_id finds the `dim_legal_entity` version in force at the event time; -1 when it has not arrived. |  | new |
| `cost_center_key` | varchar | derived | Hash of feed cost_center_id finds the `dim_cost_center` version in force at the event time; -1 when it has not arrived. |  | new |
| `bill_date_key` | integer | derived | YYYYMMDD of feed bill_date. | BILL_DATE_KEY | type was number(8,0) |
| `due_date_key` | integer | derived | YYYYMMDD of feed due_date. | DUE_DATE_KEY | type was number(8,0) |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_ap_bill.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_ap_bill.is_deleted | Passed through from the latest row. |  | new |
| `bill_id` | varchar | stg_fact_ap_bill.bill_id | Passed through from the latest row. | BILL_ID | type was varchar(255) |
| `bill_number` | varchar(100) | stg_fact_ap_bill.bill_number | Passed through from the latest row. | BILL_NUMBER | same |
| `line_number` | number(5,0) | stg_fact_ap_bill.line_number | Passed through from the latest row. | LINE_NUMBER | same |
| `bill_date` | date | stg_fact_ap_bill.bill_date | Passed through from the latest row. | BILL_DATE | same |
| `due_date` | date | stg_fact_ap_bill.due_date | Passed through from the latest row. | DUE_DATE | same |
| `vendor_id` | varchar | stg_fact_ap_bill.vendor_id | Passed through from the latest row. |  | new |
| `gl_account_id` | varchar | stg_fact_ap_bill.gl_account_id | Passed through from the latest row. |  | new |
| `location_id` | varchar | stg_fact_ap_bill.location_id | Passed through from the latest row. |  | new |
| `legal_entity_id` | varchar | stg_fact_ap_bill.legal_entity_id | Passed through from the latest row. |  | new |
| `cost_center_id` | varchar | stg_fact_ap_bill.cost_center_id | Passed through from the latest row. |  | new |
| `employee_id` | varchar | stg_fact_ap_bill.employee_id | Passed through from the latest row. |  | new |
| `item_description` | varchar | stg_fact_ap_bill.item_description | Passed through from the latest row. | ITEM_DESCRIPTION | same |
| `quantity` | number(18,4) | stg_fact_ap_bill.quantity | Passed through from the latest row. | QUANTITY | same |
| `unit_cost` | number(18,4) | stg_fact_ap_bill.unit_cost | Passed through from the latest row. | UNIT_COST | same |
| `line_amount` | number(18,2) | stg_fact_ap_bill.line_amount | Passed through from the latest row. | LINE_AMOUNT | same |
| `tax_amount` | number(18,2) | stg_fact_ap_bill.tax_amount | Passed through from the latest row. | TAX_AMOUNT | same |
| `line_total` | number(18,2) | stg_fact_ap_bill.line_total | Passed through from the latest row. | LINE_TOTAL | same |
| `bill_subtotal` | number(18,2) | stg_fact_ap_bill.bill_subtotal | Passed through from the latest row. | BILL_SUBTOTAL | same |
| `bill_tax_total` | number(18,2) | stg_fact_ap_bill.bill_tax_total | Passed through from the latest row. | BILL_TAX_TOTAL | same |
| `bill_total` | number(18,2) | stg_fact_ap_bill.bill_total | Passed through from the latest row. | BILL_TOTAL | same |
| `currency_code` | varchar(3) | stg_fact_ap_bill.currency_code | Passed through from the latest row. | CURRENCY_CODE | same |
| `currency_id` | varchar | stg_fact_ap_bill.currency_id | Passed through from the latest row. |  | new |
| `amount_paid` | number(18,2) | stg_fact_ap_bill.amount_paid | Passed through from the latest row. | AMOUNT_PAID | same |
| `amount_due` | number(18,2) | stg_fact_ap_bill.amount_due | Passed through from the latest row. | AMOUNT_DUE | same |
| `payment_status` | varchar(50) | stg_fact_ap_bill.payment_status | Passed through from the latest row. | PAYMENT_STATUS | same |
| `is_paid` | boolean | stg_fact_ap_bill.is_paid | Passed through from the latest row. | IS_PAID | same |
| `paid_date` | date | stg_fact_ap_bill.paid_date | Passed through from the latest row. | PAID_DATE | same |
| `days_outstanding` | number(10,0) | stg_fact_ap_bill.days_outstanding | Passed through from the latest row. | DAYS_OUTSTANDING | same |
| `days_until_due` | number(10,0) | stg_fact_ap_bill.days_until_due | Passed through from the latest row. | DAYS_UNTIL_DUE | same |
| `is_overdue` | boolean | stg_fact_ap_bill.is_overdue | Passed through from the latest row. | IS_OVERDUE | same |
| `aging_bucket` | varchar(20) | stg_fact_ap_bill.aging_bucket | Passed through from the latest row. | AGING_BUCKET | same |
| `purchase_order_id` | varchar | stg_fact_ap_bill.purchase_order_id | Passed through from the latest row. | PURCHASE_ORDER_ID | type was varchar(255) |
| `purchase_order_line_number` | number(5,0) | stg_fact_ap_bill.purchase_order_line_number | Passed through from the latest row. |  | new |
| `is_from_po` | boolean | stg_fact_ap_bill.is_from_po | Passed through from the latest row. | IS_FROM_PO | same |
| `bill_type` | varchar(50) | stg_fact_ap_bill.bill_type | Passed through from the latest row. | BILL_TYPE | same |
| `is_credit_note` | boolean | stg_fact_ap_bill.is_credit_note | Passed through from the latest row. | IS_CREDIT_NOTE | same |
| `original_bill_id` | varchar | stg_fact_ap_bill.original_bill_id | Passed through from the latest row. | ORIGINAL_BILL_ID | type was varchar(255) |
| `is_recurring` | boolean | stg_fact_ap_bill.is_recurring | Passed through from the latest row. | IS_RECURRING | same |
| `payment_terms` | varchar(100) | stg_fact_ap_bill.payment_terms | Passed through from the latest row. | PAYMENT_TERMS | same |
| `discount_percentage` | number(5,2) | stg_fact_ap_bill.discount_percentage | Passed through from the latest row. | DISCOUNT_PERCENTAGE | same |
| `discount_days` | number(5,0) | stg_fact_ap_bill.discount_days | Passed through from the latest row. | DISCOUNT_DAYS | same |
| `discount_available` | number(18,2) | stg_fact_ap_bill.discount_available | Passed through from the latest row. | DISCOUNT_AVAILABLE | same |
| `is_approved` | boolean | stg_fact_ap_bill.is_approved | Passed through from the latest row. | IS_APPROVED | same |
| `approved_by_id` | varchar | stg_fact_ap_bill.approved_by_id | Passed through from the latest row. |  | new |
| `approved_date` | date | stg_fact_ap_bill.approved_date | Passed through from the latest row. | APPROVED_DATE | same |
| `approval_level` | number(2,0) | stg_fact_ap_bill.approval_level | Passed through from the latest row. | APPROVAL_LEVEL | same |
| `is_1099_eligible` | boolean | stg_fact_ap_bill.is_1099_eligible | Passed through from the latest row. | IS_1099_ELIGIBLE | same |
| `tax_id` | varchar | stg_fact_ap_bill.tax_id | Passed through from the latest row. | TAX_ID | type was varchar(50) |
| `department_name` | varchar(255) | stg_fact_ap_bill.department_name | Passed through from the latest row. | DEPARTMENT_NAME | same |
| `project_id` | varchar | stg_fact_ap_bill.project_id | Passed through from the latest row. | PROJECT_ID | type was varchar(255) |
| `class_name` | varchar(255) | stg_fact_ap_bill.class_name | Passed through from the latest row. | CLASS_NAME | same |
| `loaded_timestamp` | timestamp_ntz | stg_fact_ap_bill.loaded_timestamp | Passed through from the latest row. | LOADED_TIMESTAMP | same |
| `source_system` | varchar(50) | stg_fact_ap_bill.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `source_record_id` | varchar | stg_fact_ap_bill.source_record_id | Passed through from the latest row. |  | new |
| `batch_id` | varchar | stg_fact_ap_bill.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_ap_payment

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `ap_payment_key` | varchar | derived | md5 of the grain (payment_id, application_line_number); empty parts allowed. |  | new |
| `vendor_key` | varchar | derived | Hash of feed vendor_id finds the `dim_vendor` version in force at the event time; -1 when it has not arrived. |  | new |
| `legal_entity_key` | varchar | derived | Hash of feed legal_entity_id finds the `dim_legal_entity` version in force at the event time; -1 when it has not arrived. |  | new |
| `bank_gl_account_key` | varchar | derived | Hash of feed bank_gl_account_id finds the `dim_gl_account` version in force at the event time; -1 when it has not arrived. |  | new |
| `currency_key` | varchar | derived | Hash of feed currency_code finds the `dim_currency` version in force at the event time; -1 when it has not arrived. |  | new |
| `approved_by_key` | varchar | derived | Hash of feed approved_by_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. |  | new |
| `created_by_key` | varchar | derived | Hash of feed created_by_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. |  | new |
| `payment_date_key` | integer | derived | YYYYMMDD of feed payment_date. |  | new |
| `bill_date_key` | integer | derived | YYYYMMDD of feed bill_date. |  | new |
| `bill_due_date_key` | integer | derived | YYYYMMDD of feed bill_due_date. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_ap_payment.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_ap_payment.is_deleted | Passed through from the latest row. |  | new |
| `payment_id` | varchar | stg_fact_ap_payment.payment_id | Passed through from the latest row. |  | new |
| `application_line_number` | number(5,0) | stg_fact_ap_payment.application_line_number | Passed through from the latest row. |  | new |
| `payment_number` | varchar(100) | stg_fact_ap_payment.payment_number | Passed through from the latest row. |  | new |
| `payment_date` | date | stg_fact_ap_payment.payment_date | Passed through from the latest row. |  | new |
| `cleared_date` | date | stg_fact_ap_payment.cleared_date | Passed through from the latest row. |  | new |
| `vendor_id` | varchar | stg_fact_ap_payment.vendor_id | Passed through from the latest row. |  | new |
| `legal_entity_id` | varchar | stg_fact_ap_payment.legal_entity_id | Passed through from the latest row. |  | new |
| `bill_id` | varchar | stg_fact_ap_payment.bill_id | Passed through from the latest row. |  | new |
| `bill_date` | date | stg_fact_ap_payment.bill_date | Passed through from the latest row. |  | new |
| `bill_due_date` | date | stg_fact_ap_payment.bill_due_date | Passed through from the latest row. |  | new |
| `discount_due_date` | date | stg_fact_ap_payment.discount_due_date | Passed through from the latest row. |  | new |
| `payment_method` | varchar(50) | stg_fact_ap_payment.payment_method | Passed through from the latest row. |  | new |
| `bank_gl_account_id` | varchar | stg_fact_ap_payment.bank_gl_account_id | Passed through from the latest row. |  | new |
| `currency_code` | varchar(3) | stg_fact_ap_payment.currency_code | Passed through from the latest row. |  | new |
| `exchange_rate` | number(18,10) | stg_fact_ap_payment.exchange_rate | Passed through from the latest row. |  | new |
| `payment_amount` | number(18,2) | stg_fact_ap_payment.payment_amount | Passed through from the latest row. |  | new |
| `discount_available_amount` | number(18,2) | stg_fact_ap_payment.discount_available_amount | Passed through from the latest row. |  | new |
| `discount_taken_amount` | number(18,2) | stg_fact_ap_payment.discount_taken_amount | Passed through from the latest row. |  | new |
| `functional_amount` | number(18,2) | stg_fact_ap_payment.functional_amount | Passed through from the latest row. |  | new |
| `realised_fx_gain_loss` | number(18,2) | stg_fact_ap_payment.realised_fx_gain_loss | Passed through from the latest row. |  | new |
| `payment_status` | varchar(50) | stg_fact_ap_payment.payment_status | Passed through from the latest row. |  | new |
| `is_void` | boolean | stg_fact_ap_payment.is_void | Passed through from the latest row. |  | new |
| `approved_by_id` | varchar | stg_fact_ap_payment.approved_by_id | Passed through from the latest row. |  | new |
| `created_by_id` | varchar | stg_fact_ap_payment.created_by_id | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_ap_payment.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_ap_payment.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(100) | stg_fact_ap_payment.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_ap_payment.batch_id | Passed through from the latest row. |  | staging only |

## fact_ar_invoice

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `ar_invoice_key` | varchar | derived | md5 of the grain (invoice_id, line_number); empty parts allowed. | AR_INVOICE_KEY | was a number; now a text hash |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` version in force at the event time; -1 when it has not arrived. | CUSTOMER_KEY | was a number; now a text hash |
| `gl_account_key` | varchar | derived | Hash of feed gl_account_id finds the `dim_gl_account` version in force at the event time; -1 when it has not arrived. | GL_ACCOUNT_KEY | was a number; now a text hash |
| `product_key` | varchar | derived | Hash of feed product_id finds the `dim_product` version in force at the event time; -1 when it has not arrived. | PRODUCT_KEY | was a number; now a text hash |
| `location_key` | varchar | derived | Hash of feed location_id finds the `dim_location` version in force at the event time; -1 when it has not arrived. | LOCATION_KEY | was a number; now a text hash |
| `currency_key` | varchar | derived | Hash of feed currency_id finds the `dim_currency` version in force at the event time; -1 when it has not arrived. | CURRENCY_KEY | was a number; now a text hash |
| `legal_entity_key` | varchar | derived | Hash of feed legal_entity_id finds the `dim_legal_entity` version in force at the event time; -1 when it has not arrived. |  | new |
| `invoice_date_key` | integer | derived | YYYYMMDD of feed invoice_date. | INVOICE_DATE_KEY | type was number(8,0) |
| `due_date_key` | integer | derived | YYYYMMDD of feed due_date. | DUE_DATE_KEY | type was number(8,0) |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_ar_invoice.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_ar_invoice.is_deleted | Passed through from the latest row. |  | new |
| `invoice_id` | varchar | stg_fact_ar_invoice.invoice_id | Passed through from the latest row. | INVOICE_ID | type was varchar(255) |
| `invoice_number` | varchar(100) | stg_fact_ar_invoice.invoice_number | Passed through from the latest row. | INVOICE_NUMBER | same |
| `line_number` | number(5,0) | stg_fact_ar_invoice.line_number | Passed through from the latest row. | LINE_NUMBER | same |
| `invoice_date` | date | stg_fact_ar_invoice.invoice_date | Passed through from the latest row. | INVOICE_DATE | same |
| `due_date` | date | stg_fact_ar_invoice.due_date | Passed through from the latest row. | DUE_DATE | same |
| `customer_id` | varchar | stg_fact_ar_invoice.customer_id | Passed through from the latest row. |  | new |
| `gl_account_id` | varchar | stg_fact_ar_invoice.gl_account_id | Passed through from the latest row. |  | new |
| `product_id` | varchar | stg_fact_ar_invoice.product_id | Passed through from the latest row. |  | new |
| `location_id` | varchar | stg_fact_ar_invoice.location_id | Passed through from the latest row. |  | new |
| `legal_entity_id` | varchar | stg_fact_ar_invoice.legal_entity_id | Passed through from the latest row. |  | new |
| `item_description` | varchar | stg_fact_ar_invoice.item_description | Passed through from the latest row. | ITEM_DESCRIPTION | same |
| `quantity` | number(18,4) | stg_fact_ar_invoice.quantity | Passed through from the latest row. | QUANTITY | same |
| `unit_price` | number(18,4) | stg_fact_ar_invoice.unit_price | Passed through from the latest row. | UNIT_PRICE | same |
| `line_amount` | number(18,2) | stg_fact_ar_invoice.line_amount | Passed through from the latest row. | LINE_AMOUNT | same |
| `discount_amount` | number(18,2) | stg_fact_ar_invoice.discount_amount | Passed through from the latest row. | DISCOUNT_AMOUNT | same |
| `tax_amount` | number(18,2) | stg_fact_ar_invoice.tax_amount | Passed through from the latest row. | TAX_AMOUNT | same |
| `line_total` | number(18,2) | stg_fact_ar_invoice.line_total | Passed through from the latest row. | LINE_TOTAL | same |
| `invoice_subtotal` | number(18,2) | stg_fact_ar_invoice.invoice_subtotal | Passed through from the latest row. | INVOICE_SUBTOTAL | same |
| `invoice_tax_total` | number(18,2) | stg_fact_ar_invoice.invoice_tax_total | Passed through from the latest row. | INVOICE_TAX_TOTAL | same |
| `invoice_total` | number(18,2) | stg_fact_ar_invoice.invoice_total | Passed through from the latest row. | INVOICE_TOTAL | same |
| `currency_code` | varchar(3) | stg_fact_ar_invoice.currency_code | Passed through from the latest row. | CURRENCY_CODE | same |
| `currency_id` | varchar | stg_fact_ar_invoice.currency_id | Passed through from the latest row. |  | new |
| `amount_paid` | number(18,2) | stg_fact_ar_invoice.amount_paid | Passed through from the latest row. | AMOUNT_PAID | same |
| `amount_due` | number(18,2) | stg_fact_ar_invoice.amount_due | Passed through from the latest row. | AMOUNT_DUE | same |
| `payment_status` | varchar(50) | stg_fact_ar_invoice.payment_status | Passed through from the latest row. | PAYMENT_STATUS | same |
| `is_paid` | boolean | stg_fact_ar_invoice.is_paid | Passed through from the latest row. | IS_PAID | same |
| `paid_date` | date | stg_fact_ar_invoice.paid_date | Passed through from the latest row. | PAID_DATE | same |
| `days_outstanding` | number(10,0) | stg_fact_ar_invoice.days_outstanding | Passed through from the latest row. | DAYS_OUTSTANDING | same |
| `days_overdue` | number(10,0) | stg_fact_ar_invoice.days_overdue | Passed through from the latest row. | DAYS_OVERDUE | same |
| `is_overdue` | boolean | stg_fact_ar_invoice.is_overdue | Passed through from the latest row. | IS_OVERDUE | same |
| `aging_bucket` | varchar(20) | stg_fact_ar_invoice.aging_bucket | Passed through from the latest row. | AGING_BUCKET | same |
| `order_id` | varchar | stg_fact_ar_invoice.order_id | Passed through from the latest row. | ORDER_ID | type was varchar(255) |
| `is_from_order` | boolean | stg_fact_ar_invoice.is_from_order | Passed through from the latest row. | IS_FROM_ORDER | same |
| `invoice_type` | varchar(50) | stg_fact_ar_invoice.invoice_type | Passed through from the latest row. | INVOICE_TYPE | same |
| `is_credit_memo` | boolean | stg_fact_ar_invoice.is_credit_memo | Passed through from the latest row. | IS_CREDIT_MEMO | same |
| `original_invoice_id` | varchar | stg_fact_ar_invoice.original_invoice_id | Passed through from the latest row. | ORIGINAL_INVOICE_ID | type was varchar(255) |
| `payment_terms` | varchar(100) | stg_fact_ar_invoice.payment_terms | Passed through from the latest row. | PAYMENT_TERMS | same |
| `discount_percentage` | number(5,2) | stg_fact_ar_invoice.discount_percentage | Passed through from the latest row. | DISCOUNT_PERCENTAGE | same |
| `discount_days` | number(5,0) | stg_fact_ar_invoice.discount_days | Passed through from the latest row. | DISCOUNT_DAYS | same |
| `is_written_off` | boolean | stg_fact_ar_invoice.is_written_off | Passed through from the latest row. | IS_WRITTEN_OFF | same |
| `write_off_date` | date | stg_fact_ar_invoice.write_off_date | Passed through from the latest row. | WRITE_OFF_DATE | same |
| `write_off_amount` | number(18,2) | stg_fact_ar_invoice.write_off_amount | Passed through from the latest row. | WRITE_OFF_AMOUNT | same |
| `loaded_timestamp` | timestamp_ntz | stg_fact_ar_invoice.loaded_timestamp | Passed through from the latest row. | LOADED_TIMESTAMP | same |
| `source_system` | varchar(50) | stg_fact_ar_invoice.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `source_record_id` | varchar | stg_fact_ar_invoice.source_record_id | Passed through from the latest row. |  | new |
| `batch_id` | varchar | stg_fact_ar_invoice.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_ar_receipt

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `ar_receipt_key` | varchar | derived | md5 of the grain (receipt_id, application_line_number); empty parts allowed. |  | new |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` version in force at the event time; -1 when it has not arrived. |  | new |
| `legal_entity_key` | varchar | derived | Hash of feed legal_entity_id finds the `dim_legal_entity` version in force at the event time; -1 when it has not arrived. |  | new |
| `bank_gl_account_key` | varchar | derived | Hash of feed bank_gl_account_id finds the `dim_gl_account` version in force at the event time; -1 when it has not arrived. |  | new |
| `currency_key` | varchar | derived | Hash of feed currency_code finds the `dim_currency` version in force at the event time; -1 when it has not arrived. |  | new |
| `receipt_date_key` | integer | derived | YYYYMMDD of feed receipt_date. |  | new |
| `invoice_date_key` | integer | derived | YYYYMMDD of feed invoice_date. |  | new |
| `invoice_due_date_key` | integer | derived | YYYYMMDD of feed invoice_due_date. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_ar_receipt.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_ar_receipt.is_deleted | Passed through from the latest row. |  | new |
| `receipt_id` | varchar | stg_fact_ar_receipt.receipt_id | Passed through from the latest row. |  | new |
| `application_line_number` | number(5,0) | stg_fact_ar_receipt.application_line_number | Passed through from the latest row. |  | new |
| `receipt_number` | varchar(100) | stg_fact_ar_receipt.receipt_number | Passed through from the latest row. |  | new |
| `receipt_date` | date | stg_fact_ar_receipt.receipt_date | Passed through from the latest row. |  | new |
| `value_date` | date | stg_fact_ar_receipt.value_date | Passed through from the latest row. |  | new |
| `customer_id` | varchar | stg_fact_ar_receipt.customer_id | Passed through from the latest row. |  | new |
| `legal_entity_id` | varchar | stg_fact_ar_receipt.legal_entity_id | Passed through from the latest row. |  | new |
| `invoice_id` | varchar | stg_fact_ar_receipt.invoice_id | Passed through from the latest row. |  | new |
| `invoice_date` | date | stg_fact_ar_receipt.invoice_date | Passed through from the latest row. |  | new |
| `invoice_due_date` | date | stg_fact_ar_receipt.invoice_due_date | Passed through from the latest row. |  | new |
| `payment_method` | varchar(50) | stg_fact_ar_receipt.payment_method | Passed through from the latest row. |  | new |
| `bank_gl_account_id` | varchar | stg_fact_ar_receipt.bank_gl_account_id | Passed through from the latest row. |  | new |
| `currency_code` | varchar(3) | stg_fact_ar_receipt.currency_code | Passed through from the latest row. |  | new |
| `exchange_rate` | number(18,10) | stg_fact_ar_receipt.exchange_rate | Passed through from the latest row. |  | new |
| `receipt_amount` | number(18,2) | stg_fact_ar_receipt.receipt_amount | Passed through from the latest row. |  | new |
| `applied_amount` | number(18,2) | stg_fact_ar_receipt.applied_amount | Passed through from the latest row. |  | new |
| `unapplied_amount` | number(18,2) | stg_fact_ar_receipt.unapplied_amount | Passed through from the latest row. |  | new |
| `discount_taken_amount` | number(18,2) | stg_fact_ar_receipt.discount_taken_amount | Passed through from the latest row. |  | new |
| `write_off_amount` | number(18,2) | stg_fact_ar_receipt.write_off_amount | Passed through from the latest row. |  | new |
| `functional_amount` | number(18,2) | stg_fact_ar_receipt.functional_amount | Passed through from the latest row. |  | new |
| `realised_fx_gain_loss` | number(18,2) | stg_fact_ar_receipt.realised_fx_gain_loss | Passed through from the latest row. |  | new |
| `receipt_status` | varchar(50) | stg_fact_ar_receipt.receipt_status | Passed through from the latest row. |  | new |
| `is_reversed` | boolean | stg_fact_ar_receipt.is_reversed | Passed through from the latest row. |  | new |
| `reversal_reason` | varchar(255) | stg_fact_ar_receipt.reversal_reason | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_ar_receipt.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_ar_receipt.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(100) | stg_fact_ar_receipt.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_ar_receipt.batch_id | Passed through from the latest row. |  | staging only |

## fact_asset_depreciation

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `asset_depreciation_key` | varchar | derived | md5 of the grain (asset_id, depreciation_book, fiscal_year, fiscal_period); empty parts allowed. |  | new |
| `fixed_asset_key` | varchar | derived | Hash of feed asset_id finds the `dim_fixed_asset` version in force at the event time; -1 when it has not arrived. |  | new |
| `legal_entity_key` | varchar | derived | Hash of feed legal_entity_id finds the `dim_legal_entity` version in force at the event time; -1 when it has not arrived. |  | new |
| `accounting_period_key` | varchar | derived | Hash of feed legal_entity_id, fiscal_year, fiscal_period matches `dim_accounting_period.accounting_period_key`; -1 when it has not arrived. |  | new |
| `currency_key` | varchar | derived | Hash of feed currency_code finds the `dim_currency` version in force at the event time; -1 when it has not arrived. |  | new |
| `period_end_date_key` | integer | derived | YYYYMMDD of feed period_end_date. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_asset_depreciation.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_asset_depreciation.is_deleted | Passed through from the latest row. |  | new |
| `asset_id` | varchar | stg_fact_asset_depreciation.asset_id | Passed through from the latest row. |  | new |
| `depreciation_book` | varchar(50) | stg_fact_asset_depreciation.depreciation_book | Passed through from the latest row. |  | new |
| `fiscal_year` | number(4,0) | stg_fact_asset_depreciation.fiscal_year | Passed through from the latest row. |  | new |
| `fiscal_period` | number(2,0) | stg_fact_asset_depreciation.fiscal_period | Passed through from the latest row. |  | new |
| `legal_entity_id` | varchar | stg_fact_asset_depreciation.legal_entity_id | Passed through from the latest row. |  | new |
| `period_end_date` | date | stg_fact_asset_depreciation.period_end_date | Passed through from the latest row. |  | new |
| `currency_code` | varchar(3) | stg_fact_asset_depreciation.currency_code | Passed through from the latest row. |  | new |
| `cost_basis` | number(18,2) | stg_fact_asset_depreciation.cost_basis | Passed through from the latest row. |  | new |
| `depreciation_amount` | number(18,2) | stg_fact_asset_depreciation.depreciation_amount | Passed through from the latest row. |  | new |
| `accumulated_depreciation` | number(18,2) | stg_fact_asset_depreciation.accumulated_depreciation | Passed through from the latest row. |  | new |
| `impairment_amount` | number(18,2) | stg_fact_asset_depreciation.impairment_amount | Passed through from the latest row. |  | new |
| `revaluation_amount` | number(18,2) | stg_fact_asset_depreciation.revaluation_amount | Passed through from the latest row. |  | new |
| `net_book_value` | number(18,2) | stg_fact_asset_depreciation.net_book_value | Passed through from the latest row. |  | new |
| `disposal_gain_loss` | number(18,2) | stg_fact_asset_depreciation.disposal_gain_loss | Passed through from the latest row. |  | new |
| `is_disposed_in_period` | boolean | stg_fact_asset_depreciation.is_disposed_in_period | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_asset_depreciation.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_asset_depreciation.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(100) | stg_fact_asset_depreciation.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_asset_depreciation.batch_id | Passed through from the latest row. |  | staging only |

## fact_bank_transaction

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `bank_transaction_key` | varchar | derived | md5 of the grain (bank_transaction_id); empty parts allowed. |  | new |
| `bank_account_key` | varchar | derived | Hash of feed bank_account_id finds the `dim_bank_account` version in force at the event time; -1 when it has not arrived. |  | new |
| `legal_entity_key` | varchar | derived | Hash of feed legal_entity_id finds the `dim_legal_entity` version in force at the event time; -1 when it has not arrived. |  | new |
| `currency_key` | varchar | derived | Hash of feed currency_id finds the `dim_currency` version in force at the event time; -1 when it has not arrived. |  | new |
| `transaction_date_key` | integer | derived | YYYYMMDD of feed transaction_date. |  | new |
| `value_date_key` | integer | derived | YYYYMMDD of feed value_date. |  | new |
| `reconciled_date_key` | integer | derived | YYYYMMDD of feed reconciled_date. |  | new |
| `is_reconciled` | expression | derived | coalesce(lower(f.reconciliation_status) = 'matched', False) |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_bank_transaction.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_bank_transaction.is_deleted | Passed through from the latest row. |  | new |
| `bank_transaction_id` | varchar | stg_fact_bank_transaction.bank_transaction_id | Passed through from the latest row. |  | new |
| `bank_account_id` | varchar | stg_fact_bank_transaction.bank_account_id | Passed through from the latest row. |  | new |
| `legal_entity_id` | varchar | stg_fact_bank_transaction.legal_entity_id | Passed through from the latest row. |  | new |
| `currency_id` | varchar | stg_fact_bank_transaction.currency_id | Passed through from the latest row. |  | new |
| `transaction_date` | date | stg_fact_bank_transaction.transaction_date | Passed through from the latest row. |  | new |
| `value_date` | date | stg_fact_bank_transaction.value_date | Passed through from the latest row. |  | new |
| `transaction_type` | varchar(50) | stg_fact_bank_transaction.transaction_type | Passed through from the latest row. |  | new |
| `transaction_amount` | number(18,2) | stg_fact_bank_transaction.transaction_amount | Passed through from the latest row. |  | new |
| `amount_reporting_currency` | number(18,2) | stg_fact_bank_transaction.amount_reporting_currency | Passed through from the latest row. |  | new |
| `exchange_rate` | number(18,10) | stg_fact_bank_transaction.exchange_rate | Passed through from the latest row. |  | new |
| `counterparty_name` | varchar(255) | stg_fact_bank_transaction.counterparty_name | Passed through from the latest row. |  | new |
| `bank_reference` | varchar(255) | stg_fact_bank_transaction.bank_reference | Passed through from the latest row. |  | new |
| `transaction_description` | varchar | stg_fact_bank_transaction.transaction_description | Passed through from the latest row. |  | new |
| `reconciliation_status` | varchar(50) | stg_fact_bank_transaction.reconciliation_status | Passed through from the latest row. |  | new |
| `reconciled_date` | date | stg_fact_bank_transaction.reconciled_date | Passed through from the latest row. |  | new |
| `matched_journal_entry_id` | varchar | stg_fact_bank_transaction.matched_journal_entry_id | Passed through from the latest row. |  | new |
| `matched_payment_id` | varchar | stg_fact_bank_transaction.matched_payment_id | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_bank_transaction.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_bank_transaction.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(50) | stg_fact_bank_transaction.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_bank_transaction.batch_id | Passed through from the latest row. |  | staging only |

## fact_corporate_spend

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `spend_key` | varchar | derived | md5 of the grain (transaction_id); empty parts allowed. | SPEND_KEY | was a number; now a text hash |
| `vendor_key` | varchar | derived | Hash of feed vendor_id finds the `dim_vendor` version in force at the event time; -1 when it has not arrived. | VENDOR_KEY | was a number; now a text hash |
| `employee_key` | varchar | derived | Hash of feed employee_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. | EMPLOYEE_KEY | was a number; now a text hash |
| `gl_account_key` | varchar | derived | Hash of feed gl_account_id finds the `dim_gl_account` version in force at the event time; -1 when it has not arrived. | GL_ACCOUNT_KEY | was a number; now a text hash |
| `currency_key` | varchar | derived | Hash of feed currency_id finds the `dim_currency` version in force at the event time; -1 when it has not arrived. | CURRENCY_KEY | was a number; now a text hash |
| `approved_by_employee_key` | varchar | derived | Hash of feed approved_by_employee_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. | APPROVED_BY_EMPLOYEE_KEY | was a number; now a text hash |
| `transaction_date_key` | integer | derived | YYYYMMDD of feed transaction_date. | TRANSACTION_DATE_KEY | type was number(38,0) |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_corporate_spend.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_corporate_spend.is_deleted | Passed through from the latest row. |  | new |
| `transaction_id` | varchar | stg_fact_corporate_spend.transaction_id | Passed through from the latest row. | TRANSACTION_ID | type was varchar(100) |
| `vendor_id` | varchar | stg_fact_corporate_spend.vendor_id | Passed through from the latest row. |  | new |
| `employee_id` | varchar | stg_fact_corporate_spend.employee_id | Passed through from the latest row. |  | new |
| `gl_account_id` | varchar | stg_fact_corporate_spend.gl_account_id | Passed through from the latest row. |  | new |
| `currency_id` | varchar | stg_fact_corporate_spend.currency_id | Passed through from the latest row. |  | new |
| `transaction_date` | date | stg_fact_corporate_spend.transaction_date | Passed through from the latest row. | TRANSACTION_DATE | same |
| `merchant_name` | varchar(255) | stg_fact_corporate_spend.merchant_name | Passed through from the latest row. | MERCHANT_NAME | same |
| `expense_category` | varchar(100) | stg_fact_corporate_spend.expense_category | Passed through from the latest row. | EXPENSE_CATEGORY | same |
| `description` | varchar | stg_fact_corporate_spend.description | Passed through from the latest row. | DESCRIPTION | same |
| `transaction_amount` | number(18,2) | stg_fact_corporate_spend.transaction_amount | Passed through from the latest row. | TRANSACTION_AMOUNT | same |
| `tax_amount` | number(18,2) | stg_fact_corporate_spend.tax_amount | Passed through from the latest row. | TAX_AMOUNT | same |
| `tip_amount` | number(18,2) | stg_fact_corporate_spend.tip_amount | Passed through from the latest row. | TIP_AMOUNT | same |
| `amount_reporting_currency` | number(18,2) | stg_fact_corporate_spend.amount_reporting_currency | Passed through from the latest row. |  | new |
| `exchange_rate` | number(18,10) | stg_fact_corporate_spend.exchange_rate | Passed through from the latest row. | EXCHANGE_RATE | same |
| `approval_status` | varchar(50) | stg_fact_corporate_spend.approval_status | Passed through from the latest row. | APPROVAL_STATUS | same |
| `approved_by_employee_id` | varchar | stg_fact_corporate_spend.approved_by_employee_id | Passed through from the latest row. |  | new |
| `approved_date` | timestamp_ntz | stg_fact_corporate_spend.approved_date | Passed through from the latest row. | APPROVED_DATE | same |
| `receipt_url` | varchar(500) | stg_fact_corporate_spend.receipt_url | Passed through from the latest row. | RECEIPT_URL | same |
| `has_receipt` | boolean | stg_fact_corporate_spend.has_receipt | Passed through from the latest row. | HAS_RECEIPT | same |
| `record_created_timestamp` | timestamp_ntz | stg_fact_corporate_spend.record_created_timestamp | Passed through from the latest row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_corporate_spend.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(50) | stg_fact_corporate_spend.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_corporate_spend.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_general_ledger

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `gl_transaction_key` | varchar | derived | md5 of the grain (journal_entry_id, line_number); empty parts allowed. | GL_TRANSACTION_KEY | was a number; now a text hash |
| `gl_account_key` | varchar | derived | Hash of feed gl_account_id finds the `dim_gl_account` version in force at the event time; -1 when it has not arrived. | GL_ACCOUNT_KEY | was a number; now a text hash |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` version in force at the event time; -1 when it has not arrived. | CUSTOMER_KEY | was a number; now a text hash |
| `vendor_key` | varchar | derived | Hash of feed vendor_id finds the `dim_vendor` version in force at the event time; -1 when it has not arrived. | VENDOR_KEY | was a number; now a text hash |
| `employee_key` | varchar | derived | Hash of feed employee_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. | EMPLOYEE_KEY | was a number; now a text hash |
| `location_key` | varchar | derived | Hash of feed location_id finds the `dim_location` version in force at the event time; -1 when it has not arrived. | LOCATION_KEY | was a number; now a text hash |
| `currency_key` | varchar | derived | Hash of feed currency_id finds the `dim_currency` version in force at the event time; -1 when it has not arrived. | CURRENCY_KEY | was a number; now a text hash |
| `approved_by_key` | varchar | derived | Hash of feed approved_by_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. | APPROVED_BY_KEY | was a number; now a text hash |
| `created_by_key` | varchar | derived | Hash of feed created_by_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. | CREATED_BY_KEY | was a number; now a text hash |
| `legal_entity_key` | varchar | derived | Hash of feed legal_entity_id finds the `dim_legal_entity` version in force at the event time; -1 when it has not arrived. |  | new |
| `cost_center_key` | varchar | derived | Hash of feed cost_center_id finds the `dim_cost_center` version in force at the event time; -1 when it has not arrived. |  | new |
| `intercompany_legal_entity_key` | varchar | derived | Hash of feed intercompany_legal_entity_id finds the `dim_legal_entity` version in force at the event time; -1 when it has not arrived. |  | new |
| `transaction_date_key` | integer | derived | YYYYMMDD of feed transaction_timestamp. | TRANSACTION_DATE_KEY | type was number(8,0) |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_general_ledger.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_general_ledger.is_deleted | Passed through from the latest row. |  | new |
| `journal_entry_id` | varchar | stg_fact_general_ledger.journal_entry_id | Passed through from the latest row. | JOURNAL_ENTRY_ID | type was varchar(255) |
| `journal_entry_number` | varchar(100) | stg_fact_general_ledger.journal_entry_number | Passed through from the latest row. | JOURNAL_ENTRY_NUMBER | same |
| `line_number` | number(5,0) | stg_fact_general_ledger.line_number | Passed through from the latest row. | LINE_NUMBER | same |
| `transaction_timestamp` | timestamp_ntz | stg_fact_general_ledger.transaction_timestamp | Passed through from the latest row. | TRANSACTION_TIMESTAMP | same |
| `posting_date_key` | number(8,0) | stg_fact_general_ledger.posting_date_key | Passed through from the latest row. | POSTING_DATE_KEY | same |
| `period_name` | varchar(50) | stg_fact_general_ledger.period_name | Passed through from the latest row. | PERIOD_NAME | same |
| `fiscal_year` | number(4,0) | stg_fact_general_ledger.fiscal_year | Passed through from the latest row. | FISCAL_YEAR | same |
| `fiscal_quarter` | number(1,0) | stg_fact_general_ledger.fiscal_quarter | Passed through from the latest row. | FISCAL_QUARTER | same |
| `fiscal_month` | number(2,0) | stg_fact_general_ledger.fiscal_month | Passed through from the latest row. | FISCAL_MONTH | same |
| `gl_account_id` | varchar | stg_fact_general_ledger.gl_account_id | Passed through from the latest row. |  | new |
| `customer_id` | varchar | stg_fact_general_ledger.customer_id | Passed through from the latest row. |  | new |
| `vendor_id` | varchar | stg_fact_general_ledger.vendor_id | Passed through from the latest row. |  | new |
| `employee_id` | varchar | stg_fact_general_ledger.employee_id | Passed through from the latest row. |  | new |
| `location_id` | varchar | stg_fact_general_ledger.location_id | Passed through from the latest row. |  | new |
| `department_name` | varchar(255) | stg_fact_general_ledger.department_name | Passed through from the latest row. | DEPARTMENT_NAME | same |
| `class_name` | varchar(255) | stg_fact_general_ledger.class_name | Passed through from the latest row. | CLASS_NAME | same |
| `legal_entity_id` | varchar | stg_fact_general_ledger.legal_entity_id | Passed through from the latest row. |  | new |
| `cost_center_id` | varchar | stg_fact_general_ledger.cost_center_id | Passed through from the latest row. |  | new |
| `intercompany_legal_entity_id` | varchar | stg_fact_general_ledger.intercompany_legal_entity_id | Passed through from the latest row. |  | new |
| `project_id` | varchar | stg_fact_general_ledger.project_id | Passed through from the latest row. |  | new |
| `posted_timestamp` | timestamp_ntz | stg_fact_general_ledger.posted_timestamp | Passed through from the latest row. |  | new |
| `debit_amount` | number(18,2) | stg_fact_general_ledger.debit_amount | Passed through from the latest row. | DEBIT_AMOUNT | same |
| `credit_amount` | number(18,2) | stg_fact_general_ledger.credit_amount | Passed through from the latest row. | CREDIT_AMOUNT | same |
| `net_amount` | number(18,2) | stg_fact_general_ledger.net_amount | Passed through from the latest row. | NET_AMOUNT | same |
| `currency_code` | varchar(3) | stg_fact_general_ledger.currency_code | Passed through from the latest row. | CURRENCY_CODE | same |
| `currency_id` | varchar | stg_fact_general_ledger.currency_id | Passed through from the latest row. |  | new |
| `exchange_rate` | number(18,10) | stg_fact_general_ledger.exchange_rate | Passed through from the latest row. | EXCHANGE_RATE | same |
| `base_currency_debit` | number(18,2) | stg_fact_general_ledger.base_currency_debit | Passed through from the latest row. | BASE_CURRENCY_DEBIT | same |
| `base_currency_credit` | number(18,2) | stg_fact_general_ledger.base_currency_credit | Passed through from the latest row. | BASE_CURRENCY_CREDIT | same |
| `base_currency_net` | number(18,2) | stg_fact_general_ledger.base_currency_net | Passed through from the latest row. | BASE_CURRENCY_NET | same |
| `quantity` | number(18,4) | stg_fact_general_ledger.quantity | Passed through from the latest row. | QUANTITY | same |
| `unit_of_measure` | varchar(20) | stg_fact_general_ledger.unit_of_measure | Passed through from the latest row. | UNIT_OF_MEASURE | same |
| `transaction_type` | varchar(50) | stg_fact_general_ledger.transaction_type | Passed through from the latest row. | TRANSACTION_TYPE | same |
| `transaction_source` | varchar(100) | stg_fact_general_ledger.transaction_source | Passed through from the latest row. | TRANSACTION_SOURCE | same |
| `is_manual_entry` | boolean | stg_fact_general_ledger.is_manual_entry | Passed through from the latest row. | IS_MANUAL_ENTRY | same |
| `is_system_generated` | boolean | stg_fact_general_ledger.is_system_generated | Passed through from the latest row. | IS_SYSTEM_GENERATED | same |
| `is_adjustment` | boolean | stg_fact_general_ledger.is_adjustment | Passed through from the latest row. | IS_ADJUSTMENT | same |
| `is_recurring` | boolean | stg_fact_general_ledger.is_recurring | Passed through from the latest row. | IS_RECURRING | same |
| `is_closing_entry` | boolean | stg_fact_general_ledger.is_closing_entry | Passed through from the latest row. | IS_CLOSING_ENTRY | same |
| `line_description` | varchar | stg_fact_general_ledger.line_description | Passed through from the latest row. | LINE_DESCRIPTION | same |
| `memo` | varchar | stg_fact_general_ledger.memo | Passed through from the latest row. | MEMO | same |
| `is_reversing` | boolean | stg_fact_general_ledger.is_reversing | Passed through from the latest row. | IS_REVERSING | same |
| `reversal_date` | date | stg_fact_general_ledger.reversal_date | Passed through from the latest row. | REVERSAL_DATE | same |
| `original_transaction_id` | varchar | stg_fact_general_ledger.original_transaction_id | Passed through from the latest row. | ORIGINAL_TRANSACTION_ID | type was varchar(255) |
| `is_posted` | boolean | stg_fact_general_ledger.is_posted | Passed through from the latest row. | IS_POSTED | same |
| `is_approved` | boolean | stg_fact_general_ledger.is_approved | Passed through from the latest row. | IS_APPROVED | same |
| `approved_by_id` | varchar | stg_fact_general_ledger.approved_by_id | Passed through from the latest row. |  | new |
| `approved_date` | date | stg_fact_general_ledger.approved_date | Passed through from the latest row. | APPROVED_DATE | same |
| `created_by_id` | varchar | stg_fact_general_ledger.created_by_id | Passed through from the latest row. |  | new |
| `is_reconciled` | boolean | stg_fact_general_ledger.is_reconciled | Passed through from the latest row. | IS_RECONCILED | same |
| `reconciliation_date` | date | stg_fact_general_ledger.reconciliation_date | Passed through from the latest row. | RECONCILIATION_DATE | same |
| `reconciliation_id` | varchar | stg_fact_general_ledger.reconciliation_id | Passed through from the latest row. | RECONCILIATION_ID | type was varchar(255) |
| `source_document_type` | varchar(100) | stg_fact_general_ledger.source_document_type | Passed through from the latest row. | SOURCE_DOCUMENT_TYPE | same |
| `source_document_id` | varchar | stg_fact_general_ledger.source_document_id | Passed through from the latest row. | SOURCE_DOCUMENT_ID | type was varchar(255) |
| `source_document_number` | varchar(100) | stg_fact_general_ledger.source_document_number | Passed through from the latest row. | SOURCE_DOCUMENT_NUMBER | same |
| `journal_batch_number` | varchar(50) | stg_fact_general_ledger.journal_batch_number | Passed through from the latest row. |  | new |
| `loaded_timestamp` | timestamp_ntz | stg_fact_general_ledger.loaded_timestamp | Passed through from the latest row. | LOADED_TIMESTAMP | same |
| `source_system` | varchar(50) | stg_fact_general_ledger.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `source_record_id` | varchar | stg_fact_general_ledger.source_record_id | Passed through from the latest row. |  | new |
| `batch_id` | varchar | stg_fact_general_ledger.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_gl_period_balance

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `gl_period_balance_key` | varchar | derived | md5 of the grain (legal_entity_id, gl_account_id, cost_center_id, fiscal_year, fiscal_period, scenario, scenario_version, intercompany_legal_entity_id); empty parts allowed. |  | new |
| `legal_entity_key` | varchar | derived | Hash of feed legal_entity_id finds the `dim_legal_entity` version in force at the event time; -1 when it has not arrived. |  | new |
| `gl_account_key` | varchar | derived | Hash of feed gl_account_id finds the `dim_gl_account` version in force at the event time; -1 when it has not arrived. |  | new |
| `cost_center_key` | varchar | derived | Hash of feed cost_center_id finds the `dim_cost_center` version in force at the event time; -1 when it has not arrived. |  | new |
| `accounting_period_key` | varchar | derived | Hash of feed legal_entity_id, fiscal_year, fiscal_period matches `dim_accounting_period.accounting_period_key`; -1 when it has not arrived. |  | new |
| `intercompany_legal_entity_key` | varchar | derived | Hash of feed intercompany_legal_entity_id finds the `dim_legal_entity` version in force at the event time; -1 when it has not arrived. |  | new |
| `currency_key` | varchar | derived | Hash of feed functional_currency_code finds the `dim_currency` version in force at the event time; -1 when it has not arrived. |  | new |
| `period_end_date_key` | integer | derived | YYYYMMDD of feed period_end_date. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_gl_period_balance.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_gl_period_balance.is_deleted | Passed through from the latest row. |  | new |
| `legal_entity_id` | varchar | stg_fact_gl_period_balance.legal_entity_id | Passed through from the latest row. |  | new |
| `gl_account_id` | varchar | stg_fact_gl_period_balance.gl_account_id | Passed through from the latest row. |  | new |
| `cost_center_id` | varchar | stg_fact_gl_period_balance.cost_center_id | Passed through from the latest row. |  | new |
| `fiscal_year` | number(4,0) | stg_fact_gl_period_balance.fiscal_year | Passed through from the latest row. |  | new |
| `fiscal_period` | number(2,0) | stg_fact_gl_period_balance.fiscal_period | Passed through from the latest row. |  | new |
| `scenario` | varchar(50) | stg_fact_gl_period_balance.scenario | Passed through from the latest row. |  | new |
| `scenario_version` | varchar(100) | stg_fact_gl_period_balance.scenario_version | Passed through from the latest row. |  | new |
| `intercompany_legal_entity_id` | varchar | stg_fact_gl_period_balance.intercompany_legal_entity_id | Passed through from the latest row. |  | new |
| `period_end_date` | date | stg_fact_gl_period_balance.period_end_date | Passed through from the latest row. |  | new |
| `functional_currency_code` | varchar(3) | stg_fact_gl_period_balance.functional_currency_code | Passed through from the latest row. |  | new |
| `opening_balance` | number(18,2) | stg_fact_gl_period_balance.opening_balance | Passed through from the latest row. |  | new |
| `period_debit` | number(18,2) | stg_fact_gl_period_balance.period_debit | Passed through from the latest row. |  | new |
| `period_credit` | number(18,2) | stg_fact_gl_period_balance.period_credit | Passed through from the latest row. |  | new |
| `period_net` | number(18,2) | stg_fact_gl_period_balance.period_net | Passed through from the latest row. |  | new |
| `closing_balance` | number(18,2) | stg_fact_gl_period_balance.closing_balance | Passed through from the latest row. |  | new |
| `statistical_quantity` | number(18,4) | stg_fact_gl_period_balance.statistical_quantity | Passed through from the latest row. |  | new |
| `project_id` | varchar | stg_fact_gl_period_balance.project_id | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_gl_period_balance.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_gl_period_balance.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(100) | stg_fact_gl_period_balance.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_gl_period_balance.batch_id | Passed through from the latest row. |  | staging only |

## fact_intercompany

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `intercompany_key` | varchar | derived | md5 of the grain (intercompany_id); empty parts allowed. |  | new |
| `from_legal_entity_key` | varchar | derived | Hash of feed from_legal_entity_id finds the `dim_legal_entity` version in force at the event time; -1 when it has not arrived. |  | new |
| `to_legal_entity_key` | varchar | derived | Hash of feed to_legal_entity_id finds the `dim_legal_entity` version in force at the event time; -1 when it has not arrived. |  | new |
| `currency_key` | varchar | derived | Hash of feed currency_id finds the `dim_currency` version in force at the event time; -1 when it has not arrived. |  | new |
| `transaction_date_key` | integer | derived | YYYYMMDD of feed transaction_date. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_intercompany.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_intercompany.is_deleted | Passed through from the latest row. |  | new |
| `intercompany_id` | varchar | stg_fact_intercompany.intercompany_id | Passed through from the latest row. |  | new |
| `from_legal_entity_id` | varchar | stg_fact_intercompany.from_legal_entity_id | Passed through from the latest row. |  | new |
| `to_legal_entity_id` | varchar | stg_fact_intercompany.to_legal_entity_id | Passed through from the latest row. |  | new |
| `currency_id` | varchar | stg_fact_intercompany.currency_id | Passed through from the latest row. |  | new |
| `transaction_date` | date | stg_fact_intercompany.transaction_date | Passed through from the latest row. |  | new |
| `transaction_type` | varchar(50) | stg_fact_intercompany.transaction_type | Passed through from the latest row. |  | new |
| `intercompany_amount` | number(18,2) | stg_fact_intercompany.intercompany_amount | Passed through from the latest row. |  | new |
| `matched_intercompany_id` | varchar | stg_fact_intercompany.matched_intercompany_id | Passed through from the latest row. |  | new |
| `is_eliminated` | boolean | stg_fact_intercompany.is_eliminated | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_intercompany.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_intercompany.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(50) | stg_fact_intercompany.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_intercompany.batch_id | Passed through from the latest row. |  | staging only |

## fact_lease_schedule

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `lease_schedule_key` | varchar | derived | md5 of the grain (lease_schedule_id); empty parts allowed. |  | new |
| `lease_key` | varchar | derived | Hash of feed lease_id finds the `dim_lease` version in force at the event time; -1 when it has not arrived. |  | new |
| `currency_key` | varchar | derived | Hash of feed currency_id finds the `dim_currency` version in force at the event time; -1 when it has not arrived. |  | new |
| `period_date_key` | integer | derived | YYYYMMDD of feed period_date. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_lease_schedule.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_lease_schedule.is_deleted | Passed through from the latest row. |  | new |
| `lease_schedule_id` | varchar | stg_fact_lease_schedule.lease_schedule_id | Passed through from the latest row. |  | new |
| `lease_id` | varchar | stg_fact_lease_schedule.lease_id | Passed through from the latest row. |  | new |
| `currency_id` | varchar | stg_fact_lease_schedule.currency_id | Passed through from the latest row. |  | new |
| `period_date` | date | stg_fact_lease_schedule.period_date | Passed through from the latest row. |  | new |
| `payment_amount` | number(18,2) | stg_fact_lease_schedule.payment_amount | Passed through from the latest row. |  | new |
| `interest_amount` | number(18,2) | stg_fact_lease_schedule.interest_amount | Passed through from the latest row. |  | new |
| `principal_amount` | number(18,2) | stg_fact_lease_schedule.principal_amount | Passed through from the latest row. |  | new |
| `liability_balance` | number(18,2) | stg_fact_lease_schedule.liability_balance | Passed through from the latest row. |  | new |
| `right_of_use_value` | number(18,2) | stg_fact_lease_schedule.right_of_use_value | Passed through from the latest row. |  | new |
| `depreciation_amount` | number(18,2) | stg_fact_lease_schedule.depreciation_amount | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_lease_schedule.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_lease_schedule.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(50) | stg_fact_lease_schedule.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_lease_schedule.batch_id | Passed through from the latest row. |  | staging only |

## fact_loan_schedule

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `loan_schedule_key` | varchar | derived | md5 of the grain (loan_schedule_id); empty parts allowed. |  | new |
| `loan_key` | varchar | derived | Hash of feed loan_id finds the `dim_loan` version in force at the event time; -1 when it has not arrived. |  | new |
| `currency_key` | varchar | derived | Hash of feed currency_id finds the `dim_currency` version in force at the event time; -1 when it has not arrived. |  | new |
| `period_date_key` | integer | derived | YYYYMMDD of feed period_date. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_loan_schedule.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_loan_schedule.is_deleted | Passed through from the latest row. |  | new |
| `loan_schedule_id` | varchar | stg_fact_loan_schedule.loan_schedule_id | Passed through from the latest row. |  | new |
| `loan_id` | varchar | stg_fact_loan_schedule.loan_id | Passed through from the latest row. |  | new |
| `currency_id` | varchar | stg_fact_loan_schedule.currency_id | Passed through from the latest row. |  | new |
| `period_date` | date | stg_fact_loan_schedule.period_date | Passed through from the latest row. |  | new |
| `repayment_amount` | number(18,2) | stg_fact_loan_schedule.repayment_amount | Passed through from the latest row. |  | new |
| `interest_amount` | number(18,2) | stg_fact_loan_schedule.interest_amount | Passed through from the latest row. |  | new |
| `balance_outstanding` | number(18,2) | stg_fact_loan_schedule.balance_outstanding | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_loan_schedule.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_loan_schedule.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(50) | stg_fact_loan_schedule.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_loan_schedule.batch_id | Passed through from the latest row. |  | staging only |

## fact_revenue_schedule

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `revenue_schedule_key` | varchar | derived | md5 of the grain (revenue_schedule_id); empty parts allowed. |  | new |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` version in force at the event time; -1 when it has not arrived. |  | new |
| `product_key` | varchar | derived | Hash of feed product_id finds the `dim_product` version in force at the event time; -1 when it has not arrived. |  | new |
| `gl_account_key` | varchar | derived | Hash of feed gl_account_id finds the `dim_gl_account` version in force at the event time; -1 when it has not arrived. |  | new |
| `legal_entity_key` | varchar | derived | Hash of feed legal_entity_id finds the `dim_legal_entity` version in force at the event time; -1 when it has not arrived. |  | new |
| `currency_key` | varchar | derived | Hash of feed currency_id finds the `dim_currency` version in force at the event time; -1 when it has not arrived. |  | new |
| `recognition_date_key` | integer | derived | YYYYMMDD of feed recognition_date. |  | new |
| `service_start_date_key` | integer | derived | YYYYMMDD of feed service_start_date. |  | new |
| `service_end_date_key` | integer | derived | YYYYMMDD of feed service_end_date. |  | new |
| `recognised_date_key` | integer | derived | YYYYMMDD of feed recognised_date. |  | new |
| `is_recognised` | expression | derived | coalesce(lower(f.recognition_status) = 'recognised', False) |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_revenue_schedule.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_revenue_schedule.is_deleted | Passed through from the latest row. |  | new |
| `revenue_schedule_id` | varchar | stg_fact_revenue_schedule.revenue_schedule_id | Passed through from the latest row. |  | new |
| `invoice_id` | varchar | stg_fact_revenue_schedule.invoice_id | Passed through from the latest row. |  | new |
| `invoice_line_number` | number(9,0) | stg_fact_revenue_schedule.invoice_line_number | Passed through from the latest row. |  | new |
| `contract_id` | varchar | stg_fact_revenue_schedule.contract_id | Passed through from the latest row. |  | new |
| `customer_id` | varchar | stg_fact_revenue_schedule.customer_id | Passed through from the latest row. |  | new |
| `product_id` | varchar | stg_fact_revenue_schedule.product_id | Passed through from the latest row. |  | new |
| `gl_account_id` | varchar | stg_fact_revenue_schedule.gl_account_id | Passed through from the latest row. |  | new |
| `legal_entity_id` | varchar | stg_fact_revenue_schedule.legal_entity_id | Passed through from the latest row. |  | new |
| `currency_id` | varchar | stg_fact_revenue_schedule.currency_id | Passed through from the latest row. |  | new |
| `recognition_date` | date | stg_fact_revenue_schedule.recognition_date | Passed through from the latest row. |  | new |
| `service_start_date` | date | stg_fact_revenue_schedule.service_start_date | Passed through from the latest row. |  | new |
| `service_end_date` | date | stg_fact_revenue_schedule.service_end_date | Passed through from the latest row. |  | new |
| `scheduled_amount` | number(18,2) | stg_fact_revenue_schedule.scheduled_amount | Passed through from the latest row. |  | new |
| `amount_reporting_currency` | number(18,2) | stg_fact_revenue_schedule.amount_reporting_currency | Passed through from the latest row. |  | new |
| `recognition_status` | varchar(50) | stg_fact_revenue_schedule.recognition_status | Passed through from the latest row. |  | new |
| `recognised_date` | date | stg_fact_revenue_schedule.recognised_date | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_revenue_schedule.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_revenue_schedule.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(50) | stg_fact_revenue_schedule.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_revenue_schedule.batch_id | Passed through from the latest row. |  | staging only |

## fact_tax_transaction

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `tax_transaction_key` | varchar | derived | md5 of the grain (tax_transaction_id); empty parts allowed. |  | new |
| `tax_code_key` | varchar | derived | Hash of feed tax_code_id finds the `dim_tax_code` version in force at the event time; -1 when it has not arrived. |  | new |
| `legal_entity_key` | varchar | derived | Hash of feed legal_entity_id finds the `dim_legal_entity` version in force at the event time; -1 when it has not arrived. |  | new |
| `currency_key` | varchar | derived | Hash of feed currency_id finds the `dim_currency` version in force at the event time; -1 when it has not arrived. |  | new |
| `tax_point_date_key` | integer | derived | YYYYMMDD of feed tax_point_date. |  | new |
| `filed_date_key` | integer | derived | YYYYMMDD of feed filed_date. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_tax_transaction.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_tax_transaction.is_deleted | Passed through from the latest row. |  | new |
| `tax_transaction_id` | varchar | stg_fact_tax_transaction.tax_transaction_id | Passed through from the latest row. |  | new |
| `tax_code_id` | varchar | stg_fact_tax_transaction.tax_code_id | Passed through from the latest row. |  | new |
| `legal_entity_id` | varchar | stg_fact_tax_transaction.legal_entity_id | Passed through from the latest row. |  | new |
| `currency_id` | varchar | stg_fact_tax_transaction.currency_id | Passed through from the latest row. |  | new |
| `source_document_type` | varchar(50) | stg_fact_tax_transaction.source_document_type | Passed through from the latest row. |  | new |
| `source_document_id` | varchar | stg_fact_tax_transaction.source_document_id | Passed through from the latest row. |  | new |
| `tax_point_date` | date | stg_fact_tax_transaction.tax_point_date | Passed through from the latest row. |  | new |
| `tax_direction` | varchar(50) | stg_fact_tax_transaction.tax_direction | Passed through from the latest row. |  | new |
| `net_amount` | number(18,2) | stg_fact_tax_transaction.net_amount | Passed through from the latest row. |  | new |
| `tax_amount` | number(18,2) | stg_fact_tax_transaction.tax_amount | Passed through from the latest row. |  | new |
| `tax_amount_reporting_currency` | number(18,2) | stg_fact_tax_transaction.tax_amount_reporting_currency | Passed through from the latest row. |  | new |
| `return_period` | varchar(50) | stg_fact_tax_transaction.return_period | Passed through from the latest row. |  | new |
| `filing_status` | varchar(50) | stg_fact_tax_transaction.filing_status | Passed through from the latest row. |  | new |
| `filed_date` | date | stg_fact_tax_transaction.filed_date | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_tax_transaction.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_tax_transaction.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(50) | stg_fact_tax_transaction.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_tax_transaction.batch_id | Passed through from the latest row. |  | staging only |
