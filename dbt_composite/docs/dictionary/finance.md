# Finance data dictionary

Last updated: 2026-12-23 · commit 879f6d199

Each column with its type, meaning and rules. Back to the [dictionary index](README.md).

## dim_accounting_period

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `accounting_period_key` | varchar | key | Key of the accounting period: a hash, not a number. | must be filled |
| `legal_entity_key` | varchar | link | Key of the legal entity this row refers to; -1 when the record has not arrived. |  |
| `closed_by_employee_key` | varchar | link | Key of the employee this row refers to; -1 when the record has not arrived. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `legal_entity_id` | varchar | business key | Entity the period belongs to; each entity closes its own periods. | must be filled |
| `fiscal_year` | number(4,0) | business key | Fiscal year of the period. | must be filled |
| `fiscal_period` | number(2,0) | business key | Period number within the fiscal year (1 to 12, or 13 and up for adjustment periods). | must be filled |
| `period_name` | varchar(50) | attribute | Name of the period in the ERP, for example Jan-2026 or 2026-P01. |  |
| `period_start_date` | date | attribute | First day of the period. | not after period_end_date |
| `period_end_date` | date | attribute | Last day of the period. | not before period_start_date |
| `fiscal_quarter` | number(1,0) | attribute | Fiscal quarter of the period. |  |
| `is_adjustment_period` | boolean | attribute | True for a period that only takes year-end adjustments. |  |
| `period_status` | varchar(50) | attribute | Future, Open, Soft Close, Closed or Locked. |  |
| `opened_timestamp` | timestamp_ntz | attribute | When the period was opened for posting. |  |
| `close_started_timestamp` | timestamp_ntz | attribute | When period-end close began. |  |
| `closed_timestamp` | timestamp_ntz | attribute | When the period was closed; empty while open. |  |
| `closed_by_id` | varchar | link source | Employee who closed the period. |  |
| `reopen_count` | number(5,0) | attribute | Times the period was reopened after closing. | zero or more |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(100) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## dim_bank_account

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `bank_account_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `bank_account_durable_key` | varchar | durable key | The same for every version of one bank account. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True on the version in force now. |  |
| `effective_from_date` | date | version | Date the version became valid. |  |
| `effective_to_date` | date | version | Day before the version stopped being valid; null while current. |  |
| `md5_hash` | varchar | version | Change-detection hash of the version. |  |
| `legal_entity_key` | varchar | link | FK to REFERENCE_DATA.DIM_LEGAL_ENTITY; -1 when unknown. |  |
| `gl_account_key` | varchar | link | FK to DIM_GL_ACCOUNT: the ledger account the bank account posts to; -1 when unknown. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `bank_account_id` | varchar | business key | Business identifier; part of the key of the bank account. | must be filled |
| `legal_entity_id` | varchar | link source | Business identifier of the legal entity; used to find `legal_entity_key`. |  |
| `gl_account_id` | varchar | link source | Business identifier of the gl account; used to find `gl_account_key`. |  |
| `account_name` | varchar(255) | attribute | TODO: describe |  |
| `bank_name` | varchar(255) | attribute | TODO: describe |  |
| `account_number_last4` | varchar(4) | attribute | TODO: describe |  |
| `account_type` | varchar(50) | attribute | TODO: describe |  |
| `currency_code` | varchar(3) | attribute | TODO: describe |  |
| `is_active` | boolean | attribute | TODO: describe |  |
| `opened_date` | date | attribute | TODO: describe |  |
| `closed_date` | date | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## dim_cost_center

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `cost_center_key` | varchar | key | Key of the cost centre: a hash, not a number. | must be filled |
| `cost_center_durable_key` | varchar | durable key | The same for every version of one cost centre. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True for the version in force now. |  |
| `effective_from_date` | date | version | Date the version became valid. |  |
| `effective_to_date` | date | version | Day before the version stopped being valid; null while current. |  |
| `md5_hash` | varchar | version | Change-detection hash of the version. |  |
| `legal_entity_key` | varchar | link | Key of the legal entity this row refers to; -1 when the record has not arrived. |  |
| `business_unit_key` | varchar | link | Key of the business unit this row refers to; -1 when the record has not arrived. |  |
| `location_key` | varchar | link | Key of the location this row refers to; -1 when the record has not arrived. |  |
| `manager_employee_key` | varchar | link | Key of the employee this row refers to; -1 when the record has not arrived. |  |
| `parent_cost_center_key` | varchar | link | Durable key of the parent or manager record in this same dimension. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `cost_center_id` | varchar | business key | Business identifier of the cost centre (department, team, site or project budget holder). | must be filled |
| `cost_center_code` | varchar(50) | attribute | Code of the cost centre in the ERP. |  |
| `cost_center_name` | varchar(255) | attribute | Display name of the cost centre. |  |
| `cost_center_type` | varchar(50) | attribute | Cost, Profit, Revenue or Investment centre. |  |
| `function_name` | varchar(100) | attribute | Function for the income statement by function: Cost of Sales, Selling, Marketing, Research and Development, General and Administrative or Operations. |  |
| `department_name` | varchar(255) | attribute | Department the cost centre belongs to. |  |
| `parent_cost_center_id` | varchar | attribute | Cost centre above this one in the hierarchy; empty at the top. |  |
| `legal_entity_id` | varchar | link source | Entity whose books the cost centre is in; empty when it is shared across entities. |  |
| `business_unit_id` | varchar | link source | Business unit the cost centre reports to. |  |
| `location_id` | varchar | link source | Site the cost centre is at, if any. |  |
| `manager_employee_id` | varchar | link source | Employee who owns the cost centre's budget. |  |
| `is_active` | boolean | attribute | True while postings are allowed. |  |
| `start_date` | date | attribute | Date the cost centre opened. | not after end_date |
| `end_date` | date | attribute | Date the cost centre closed; empty while active. | not before start_date |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(100) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## dim_fixed_asset

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `fixed_asset_key` | varchar | key | Key of the fixed asset: a hash, not a number. | must be filled |
| `fixed_asset_durable_key` | varchar | durable key | The same for every version of one fixed asset. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True for the version in force now. |  |
| `effective_from_date` | date | version | Date the version became valid. |  |
| `effective_to_date` | date | version | Day before the version stopped being valid; null while current. |  |
| `md5_hash` | varchar | version | Change-detection hash of the version. |  |
| `legal_entity_key` | varchar | link | Key of the legal entity this row refers to; -1 when the record has not arrived. |  |
| `cost_center_key` | varchar | link | Key of the cost centre this row refers to; -1 when the record has not arrived. |  |
| `location_key` | varchar | link | Key of the location this row refers to; -1 when the record has not arrived. |  |
| `vendor_key` | varchar | link | Key of the vendor this row refers to; -1 when the record has not arrived. |  |
| `custodian_employee_key` | varchar | link | Key of the employee this row refers to; -1 when the record has not arrived. |  |
| `asset_gl_account_key` | varchar | link | Key of the gl account this row refers to; -1 when the record has not arrived. |  |
| `accumulated_depreciation_gl_account_key` | varchar | link | Key of the gl account this row refers to; -1 when the record has not arrived. |  |
| `depreciation_expense_gl_account_key` | varchar | link | Key of the gl account this row refers to; -1 when the record has not arrived. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `asset_id` | varchar | business key | Business identifier of the fixed asset. | must be filled |
| `asset_tag` | varchar(100) | attribute | Tag or register number on the asset. |  |
| `asset_name` | varchar(255) | attribute | Description of the asset. |  |
| `asset_class` | varchar(100) | attribute | Land, Buildings, Leasehold Improvements, Plant and Machinery, Vehicles, IT Equipment, Furniture and Fittings, Intangible, Right-of-Use or Construction in Progress. |  |
| `asset_category` | varchar(100) | attribute | Finer grouping within the class. |  |
| `legal_entity_id` | varchar | link source | Entity that owns the asset. |  |
| `cost_center_id` | varchar | link source | Cost centre charged with the depreciation. |  |
| `location_id` | varchar | link source | Site the asset is at. |  |
| `vendor_id` | varchar | link source | Supplier the asset was bought from. |  |
| `custodian_employee_id` | varchar | link source | Employee responsible for the asset. |  |
| `asset_gl_account_id` | varchar | link source | Account number of the balance sheet account holding the asset's cost. |  |
| `accumulated_depreciation_gl_account_id` | varchar | link source | Account number of the accumulated depreciation account. |  |
| `depreciation_expense_gl_account_id` | varchar | link source | Account number of the depreciation expense account. |  |
| `acquisition_date` | date | attribute | Date the asset was acquired. | not after disposal_date |
| `in_service_date` | date | attribute | Date depreciation started. |  |
| `acquisition_cost` | number(18,2) | attribute | Cost capitalised, in the functional currency. | zero or more |
| `salvage_value` | number(18,2) | attribute | Residual value expected at the end of its life. | zero or more |
| `useful_life_months` | number(5,0) | attribute | Life over which the asset is depreciated. | zero or more |
| `depreciation_method` | varchar(50) | attribute | Straight Line, Declining Balance, Sum of Years, Units of Production or None. |  |
| `asset_status` | varchar(50) | attribute | Construction in Progress, Active, Fully Depreciated, Impaired, Held for Sale or Disposed. |  |
| `disposal_date` | date | attribute | Date the asset was sold or scrapped. | not before acquisition_date |
| `disposal_proceeds` | number(18,2) | attribute | Money received on disposal. |  |
| `serial_number` | varchar(100) | attribute | Manufacturer's serial number. |  |
| `is_leased` | boolean | attribute | True for a right-of-use asset under a lease. |  |
| `purchase_order_id` | varchar | attribute | Purchase order the asset was bought on. |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(100) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## dim_gl_account

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `gl_account_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `gl_account_durable_key` | varchar | durable key | The same for every version of one gl account. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True when current row |  |
| `effective_from_date` | date | version | Row start date |  |
| `effective_to_date` | date | version | Row end date |  |
| `md5_hash` | varchar | version | Hashdiff for SCD2 tracked attributes |  |
| `parent_account_key` | varchar | link | Durable key of the parent account in this chart of accounts (self-referencing hierarchy); -1 for a top-level account. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `account_number` | varchar(50) | business key | GL account number | must be filled |
| `account_name` | varchar(500) | attribute | Account display name |  |
| `account_type` | varchar(50) | attribute | Account type (Asset, Liability, Equity, Revenue, Expense) |  |
| `account_sub_type` | varchar(100) | attribute | Sub-type (Current Asset, Fixed Asset, Current Liability, Long-Term Liability, Operating Revenue, COGS, Operating Expense) |  |
| `account_category` | varchar(100) | attribute | Category grouping for reporting |  |
| `financial_statement` | varchar(50) | attribute | Primary financial statement (Balance Sheet, Income Statement, Cash Flow) |  |
| `financial_statement_section` | varchar(100) | attribute | Section within statement |  |
| `parent_account_id` | varchar | attribute | Business identifier of the account; used to find `parent_account_key`. |  |
| `account_level` | number(2,0) | attribute | Hierarchy level (1 = top level) |  |
| `account_path` | varchar(1000) | attribute | Full hierarchy path |  |
| `is_summary_account` | boolean | attribute | True if summary/parent account (no transactions posted) |  |
| `is_detail_account` | boolean | attribute | True if detail/leaf account (transactions allowed) |  |
| `normal_balance` | varchar(20) | attribute | Normal balance (Debit, Credit) |  |
| `is_active` | boolean | attribute | True if account is currently active |  |
| `is_bank_account` | boolean | attribute | True if bank/cash account |  |
| `is_reconcilable` | boolean | attribute | True if account requires reconciliation |  |
| `tax_line_id` | varchar | attribute | Tax form line mapping (e.g., 1040 line) |  |
| `is_tax_related` | boolean | attribute | True if tax-related account |  |
| `allow_manual_journal` | boolean | attribute | True if manual journal entries allowed |  |
| `currency_code` | varchar(3) | attribute | Default currency (NULL = base currency) |  |
| `current_balance` | number(18,2) | attribute | Current balance (point-in-time) |  |
| `opening_balance` | number(18,2) | attribute | Opening balance for fiscal year |  |
| `description` | varchar | attribute | Account description and usage notes |  |
| `account_code_alternative` | varchar(50) | attribute | Alternative coding scheme |  |
| `sub_account_code` | varchar(50) | attribute | Sub-account code |  |
| `account_class` | varchar(50) | attribute | Account class |  |
| `cash_flow_category` | varchar(50) | attribute | Section of the cash flow statement movements on this account belong to: Operating, Investing, Financing, or Cash for the cash accounts themselves. |  |
| `group_account_number` | varchar(50) | attribute | Account in the group chart of accounts this local account rolls up to, for consolidation across ERPs. |  |
| `is_intercompany` | boolean | attribute | True for an account that holds balances with other entities of the group. |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `attributes` | variant | attribute | Client-specific fields with no standard column, as a JSON object of name and value pairs. Read them with attributes:field_name; promote a field to its own column once reports use it. |  |
| `source_system` | varchar(50) | load metadata | Source accounting system |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## dim_lease

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `lease_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `lease_durable_key` | varchar | durable key | The same for every version of one lease. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True on the version in force now. |  |
| `effective_from_date` | date | version | Date the version became valid. |  |
| `effective_to_date` | date | version | Day before the version stopped being valid; null while current. |  |
| `md5_hash` | varchar | version | Change-detection hash of the version. |  |
| `vendor_key` | varchar | link | FK to DIM_VENDOR; -1 when unknown. |  |
| `legal_entity_key` | varchar | link | FK to DIM_LEGAL_ENTITY; -1 when unknown. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `lease_id` | varchar | business key | Business identifier; part of the key of the lease. | must be filled |
| `vendor_id` | varchar | link source | Business identifier of the vendor; used to find `vendor_key`. |  |
| `legal_entity_id` | varchar | link source | Business identifier of the legal entity; used to find `legal_entity_key`. |  |
| `asset_description` | varchar(255) | attribute | TODO: describe |  |
| `lease_type` | varchar(50) | attribute | TODO: describe |  |
| `currency_code` | varchar(3) | attribute | TODO: describe |  |
| `start_date` | date | attribute | TODO: describe |  |
| `end_date` | date | attribute | TODO: describe |  |
| `payment_frequency` | varchar(50) | attribute | TODO: describe |  |
| `lease_status` | varchar(50) | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## dim_loan

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `loan_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `loan_durable_key` | varchar | durable key | The same for every version of one loan. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True on the version in force now. |  |
| `effective_from_date` | date | version | Date the version became valid. |  |
| `effective_to_date` | date | version | Day before the version stopped being valid; null while current. |  |
| `md5_hash` | varchar | version | Change-detection hash of the version. |  |
| `legal_entity_key` | varchar | link | FK to DIM_LEGAL_ENTITY; -1 when unknown. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `loan_id` | varchar | business key | Business identifier; part of the key of the loan. | must be filled |
| `legal_entity_id` | varchar | link source | Business identifier of the legal entity; used to find `legal_entity_key`. |  |
| `lender_name` | varchar(255) | attribute | TODO: describe |  |
| `loan_type` | varchar(50) | attribute | TODO: describe |  |
| `currency_code` | varchar(3) | attribute | TODO: describe |  |
| `principal_amount` | number(18,2) | attribute | TODO: describe |  |
| `interest_rate` | number(9,6) | attribute | TODO: describe |  |
| `start_date` | date | attribute | TODO: describe |  |
| `maturity_date` | date | attribute | TODO: describe |  |
| `loan_status` | varchar(50) | attribute | TODO: describe |  |
| `covenant_description` | varchar | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## dim_tax_code

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `tax_code_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `tax_code_durable_key` | varchar | durable key | The same for every version of one tax code. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True on the version in force now. |  |
| `effective_from_date` | date | version | Date the version became valid. |  |
| `effective_to_date` | date | version | Day before the version stopped being valid; null while current. |  |
| `md5_hash` | varchar | version | Change-detection hash of the version. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `tax_code_id` | varchar | business key | Business identifier; part of the key of the tax code. | must be filled |
| `tax_code` | varchar(50) | attribute | TODO: describe |  |
| `tax_code_name` | varchar(255) | attribute | TODO: describe |  |
| `tax_type` | varchar(50) | attribute | TODO: describe |  |
| `jurisdiction` | varchar(100) | attribute | TODO: describe |  |
| `tax_rate` | number(9,6) | attribute | TODO: describe |  |
| `is_recoverable` | boolean | attribute | TODO: describe |  |
| `is_active` | boolean | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_ap_bill

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `ap_bill_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `vendor_key` | varchar | link | FK to REFERENCE_DATA.DIM_VENDOR Text hash in the composite models; -1 when unknown. |  |
| `gl_account_key` | varchar | link | FK to FINANCE.DIM_GL_ACCOUNT (expense account) Text hash in the composite models; -1 when unknown. |  |
| `location_key` | varchar | link | FK to REFERENCE_DATA.DIM_LOCATION Text hash in the composite models; -1 when unknown. |  |
| `employee_key` | varchar | link | FK to REFERENCE_DATA.DIM_EMPLOYEE (approver) Text hash in the composite models; -1 when unknown. |  |
| `currency_key` | varchar | link | FK to REFERENCE_DATA.DIM_CURRENCY Text hash in the composite models; -1 when unknown. |  |
| `approved_by_key` | varchar | link | FK to REFERENCE_DATA.DIM_EMPLOYEE (approver) Text hash in the composite models; -1 when unknown. |  |
| `legal_entity_key` | varchar | link | Key of the legal entity this row refers to; -1 when the record has not arrived. |  |
| `cost_center_key` | varchar | link | Key of the cost centre this row refers to; -1 when the record has not arrived. |  |
| `bill_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `due_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `bill_id` | varchar | business key | Bill ID from accounting system | must be filled |
| `bill_number` | varchar(100) | attribute | User-facing bill number |  |
| `line_number` | number(5,0) | business key | Line number within bill | must be filled |
| `bill_date` | date | attribute | Bill/invoice date |  |
| `due_date` | date | attribute | Payment due date |  |
| `vendor_id` | varchar | link source | Business identifier of the vendor; used to find `vendor_key`. |  |
| `gl_account_id` | varchar | link source | Business identifier of the gl account; used to find `gl_account_key`. |  |
| `location_id` | varchar | link source | Business identifier of the location; used to find `location_key`. |  |
| `legal_entity_id` | varchar | link source | Entity the bill is addressed to. |  |
| `cost_center_id` | varchar | link source | Cost centre the bill line is charged to. |  |
| `employee_id` | varchar | link source | Business identifier of the employee; used to find `employee_key`. |  |
| `item_description` | varchar | attribute | Line item description |  |
| `quantity` | number(18,4) | attribute | Quantity | zero or more |
| `unit_cost` | number(18,4) | attribute | Unit cost |  |
| `line_amount` | number(18,2) | attribute | Line amount |  |
| `tax_amount` | number(18,2) | attribute | Tax amount for this line |  |
| `line_total` | number(18,2) | attribute | Line total including tax |  |
| `bill_subtotal` | number(18,2) | attribute | Bill subtotal (all lines) |  |
| `bill_tax_total` | number(18,2) | attribute | Bill tax total |  |
| `bill_total` | number(18,2) | attribute | Bill grand total |  |
| `currency_code` | varchar(3) | attribute | Bill currency |  |
| `currency_id` | varchar | link source | Business identifier of the currency; used to find `currency_key`. |  |
| `amount_paid` | number(18,2) | attribute | Amount paid to date |  |
| `amount_due` | number(18,2) | attribute | Amount still outstanding |  |
| `payment_status` | varchar(50) | attribute | Status (Unpaid, Partially Paid, Paid, Overdue, Voided) |  |
| `is_paid` | boolean | attribute | True if fully paid |  |
| `paid_date` | date | attribute | Date fully paid |  |
| `days_outstanding` | number(10,0) | attribute | Days since bill date |  |
| `days_until_due` | number(10,0) | attribute | Days until due (negative if overdue) |  |
| `is_overdue` | boolean | attribute | True if past due date and unpaid |  |
| `aging_bucket` | varchar(20) | attribute | Aging bucket (Current, 1-30, 31-60, 61-90, 90+) |  |
| `purchase_order_id` | varchar | attribute | Related PO ID (links to SUPPLY_CHAIN.FACT_PURCHASE_ORDER) |  |
| `purchase_order_line_number` | number(5,0) | attribute | Line of the purchase order the bill line is for, for the three-way match. |  |
| `is_from_po` | boolean | attribute | True if generated from purchase order |  |
| `bill_type` | varchar(50) | attribute | Type (Standard, Credit Note, Recurring) |  |
| `is_credit_note` | boolean | attribute | True if credit note/vendor refund |  |
| `original_bill_id` | varchar | attribute | Original bill ID (for credit notes) |  |
| `is_recurring` | boolean | attribute | True if recurring bill |  |
| `payment_terms` | varchar(100) | attribute | Payment terms (Net 30, Net 60, 2/10 Net 30) |  |
| `discount_percentage` | number(5,2) | attribute | Early payment discount percentage |  |
| `discount_days` | number(5,0) | attribute | Days for discount eligibility | zero or more |
| `discount_available` | number(18,2) | attribute | Discount amount if paid early |  |
| `is_approved` | boolean | attribute | True if bill approved |  |
| `approved_by_id` | varchar | link source | Business identifier of the employee; used to find `approved_by_key`. |  |
| `approved_date` | date | attribute | Approval date |  |
| `approval_level` | number(2,0) | attribute | Approval level required (based on amount) |  |
| `is_1099_eligible` | boolean | attribute | True if eligible for 1099 reporting |  |
| `tax_id` | varchar | attribute | Vendor tax ID |  |
| `department_name` | varchar(255) | attribute | Department |  |
| `project_id` | varchar | attribute | Project/job ID for cost allocation |  |
| `class_name` | varchar(255) | attribute | Class/division |  |
| `loaded_timestamp` | timestamp_ntz | attribute | ETL load timestamp |  |
| `source_system` | varchar(50) | load metadata | Source accounting system |  |
| `source_record_id` | varchar | attribute | ID of the record in the system it came from (source_system), when that differs from the business ID; for tracing a row back to the ERP or app. |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_ap_payment

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `ap_payment_key` | varchar | key | Key of the ap payment: a hash, not a number. | must be filled |
| `vendor_key` | varchar | link | Key of the vendor this row refers to; -1 when the record has not arrived. |  |
| `legal_entity_key` | varchar | link | Key of the legal entity this row refers to; -1 when the record has not arrived. |  |
| `bank_gl_account_key` | varchar | link | Key of the gl account this row refers to; -1 when the record has not arrived. |  |
| `currency_key` | varchar | link | Key of the currency this row refers to; -1 when the record has not arrived. |  |
| `approved_by_key` | varchar | link | Key of the employee this row refers to; -1 when the record has not arrived. |  |
| `created_by_key` | varchar | link | Key of the employee this row refers to; -1 when the record has not arrived. |  |
| `payment_date_key` | integer | date key | Joins to dim_date.date_key. |  |
| `bill_date_key` | integer | date key | Joins to dim_date.date_key. |  |
| `bill_due_date_key` | integer | date key | Joins to dim_date.date_key. |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `payment_id` | varchar | business key | Business identifier of the payment made to a supplier. | must be filled |
| `application_line_number` | number(5,0) | business key | Line of the payment: one per bill it pays. | must be filled |
| `payment_number` | varchar(100) | attribute | Payment, cheque or remittance number. |  |
| `payment_date` | date | attribute | Date the payment was issued. | not in the future; not before bill_date |
| `cleared_date` | date | attribute | Date the payment cleared the bank. |  |
| `vendor_id` | varchar | link source | Supplier paid. |  |
| `legal_entity_id` | varchar | link source | Entity that paid. |  |
| `bill_id` | varchar | attribute | Bill this line pays (matches bill_id in the AP bill feed). |  |
| `bill_date` | date | attribute | Date of the bill paid, for days-to-pay. | not after payment_date |
| `bill_due_date` | date | attribute | Due date of the bill paid, for on-time measures. |  |
| `discount_due_date` | date | attribute | Last date the early-payment discount was available. |  |
| `payment_method` | varchar(50) | attribute | Bank transfer, Cheque, Card, Direct Debit or another method. |  |
| `bank_gl_account_id` | varchar | link source | Account number of the bank account the money left. |  |
| `currency_code` | varchar(3) | link source | Currency of the payment. |  |
| `exchange_rate` | number(18,10) | attribute | Rate used to convert to the functional currency. |  |
| `payment_amount` | number(18,2) | attribute | Amount paid on this line, in the payment currency. |  |
| `discount_available_amount` | number(18,2) | attribute | Early-payment discount the supplier offered. | zero or more |
| `discount_taken_amount` | number(18,2) | attribute | Early-payment discount actually taken. | zero or more |
| `functional_amount` | number(18,2) | attribute | Amount paid in the entity's functional currency. |  |
| `realised_fx_gain_loss` | number(18,2) | attribute | Exchange gain (positive) or loss (negative) realised on settlement. |  |
| `payment_status` | varchar(50) | attribute | Issued, Cleared, Void or Returned. |  |
| `is_void` | boolean | attribute | True when the payment was voided. |  |
| `approved_by_id` | varchar | link source | Employee who approved the payment. |  |
| `created_by_id` | varchar | link source | Employee who created the payment. |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(100) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_ar_invoice

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `ar_invoice_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `customer_key` | varchar | link | FK to REFERENCE_DATA.DIM_CUSTOMER Text hash in the composite models; -1 when unknown. |  |
| `gl_account_key` | varchar | link | FK to FINANCE.DIM_GL_ACCOUNT (revenue account) Text hash in the composite models; -1 when unknown. |  |
| `product_key` | varchar | link | FK to PRODUCTS.DIM_PRODUCT (if product invoice) Text hash in the composite models; -1 when unknown. |  |
| `location_key` | varchar | link | FK to REFERENCE_DATA.DIM_LOCATION (billing location) Text hash in the composite models; -1 when unknown. |  |
| `currency_key` | varchar | link | FK to REFERENCE_DATA.DIM_CURRENCY Text hash in the composite models; -1 when unknown. |  |
| `legal_entity_key` | varchar | link | Key of the legal entity this row refers to; -1 when the record has not arrived. |  |
| `invoice_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `due_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `invoice_id` | varchar | business key | Invoice ID from accounting system | must be filled |
| `invoice_number` | varchar(100) | attribute | User-facing invoice number |  |
| `line_number` | number(5,0) | business key | Line number within invoice | must be filled |
| `invoice_date` | date | attribute | Invoice date |  |
| `due_date` | date | attribute | Payment due date |  |
| `customer_id` | varchar | link source | Business identifier of the customer; used to find `customer_key`. |  |
| `gl_account_id` | varchar | link source | Business identifier of the gl account; used to find `gl_account_key`. |  |
| `product_id` | varchar | link source | Business identifier of the product; used to find `product_key`. |  |
| `location_id` | varchar | link source | Business identifier of the location; used to find `location_key`. |  |
| `legal_entity_id` | varchar | link source | Entity that issued the invoice. |  |
| `item_description` | varchar | attribute | Line item description |  |
| `quantity` | number(18,4) | attribute | Quantity invoiced | zero or more |
| `unit_price` | number(18,4) | attribute | Unit price |  |
| `line_amount` | number(18,2) | attribute | Line amount (quantity * unit_price) |  |
| `discount_amount` | number(18,2) | attribute | Discount amount |  |
| `tax_amount` | number(18,2) | attribute | Tax amount for this line |  |
| `line_total` | number(18,2) | attribute | Line total including tax |  |
| `invoice_subtotal` | number(18,2) | attribute | Invoice subtotal (all lines) |  |
| `invoice_tax_total` | number(18,2) | attribute | Invoice tax total |  |
| `invoice_total` | number(18,2) | attribute | Invoice grand total |  |
| `currency_code` | varchar(3) | attribute | Invoice currency |  |
| `currency_id` | varchar | link source | Business identifier of the currency; used to find `currency_key`. |  |
| `amount_paid` | number(18,2) | attribute | Amount paid to date |  |
| `amount_due` | number(18,2) | attribute | Amount still outstanding |  |
| `payment_status` | varchar(50) | attribute | Status (Unpaid, Partially Paid, Paid, Overdue, Voided) |  |
| `is_paid` | boolean | attribute | True if fully paid |  |
| `paid_date` | date | attribute | Date fully paid |  |
| `days_outstanding` | number(10,0) | attribute | Days since invoice date |  |
| `days_overdue` | number(10,0) | attribute | Days past due date (NULL if not overdue) |  |
| `is_overdue` | boolean | attribute | True if past due date and unpaid |  |
| `aging_bucket` | varchar(20) | attribute | Aging bucket (Current, 1-30, 31-60, 61-90, 90+) |  |
| `order_id` | varchar | attribute | Related order ID (links to ORDERS.FACT_ORDER) |  |
| `is_from_order` | boolean | attribute | True if generated from order |  |
| `invoice_type` | varchar(50) | attribute | Type (Standard, Credit Memo, Debit Memo, Recurring) |  |
| `is_credit_memo` | boolean | attribute | True if credit memo |  |
| `original_invoice_id` | varchar | attribute | Original invoice ID (for credit memos) |  |
| `payment_terms` | varchar(100) | attribute | Payment terms (Net 30, 2/10 Net 30, COD) |  |
| `discount_percentage` | number(5,2) | attribute | Early payment discount percentage |  |
| `discount_days` | number(5,0) | attribute | Days for discount eligibility | zero or more |
| `is_written_off` | boolean | attribute | True if written off as bad debt |  |
| `write_off_date` | date | attribute | Write-off date |  |
| `write_off_amount` | number(18,2) | attribute | Amount written off |  |
| `loaded_timestamp` | timestamp_ntz | attribute | ETL load timestamp |  |
| `source_system` | varchar(50) | load metadata | Source accounting system |  |
| `source_record_id` | varchar | attribute | ID of the record in the system it came from (source_system), when that differs from the business ID; for tracing a row back to the ERP or app. |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_ar_receipt

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `ar_receipt_key` | varchar | key | Key of the ar receipt: a hash, not a number. | must be filled |
| `customer_key` | varchar | link | Key of the customer this row refers to; -1 when the record has not arrived. |  |
| `legal_entity_key` | varchar | link | Key of the legal entity this row refers to; -1 when the record has not arrived. |  |
| `bank_gl_account_key` | varchar | link | Key of the gl account this row refers to; -1 when the record has not arrived. |  |
| `currency_key` | varchar | link | Key of the currency this row refers to; -1 when the record has not arrived. |  |
| `receipt_date_key` | integer | date key | Joins to dim_date.date_key. |  |
| `invoice_date_key` | integer | date key | Joins to dim_date.date_key. |  |
| `invoice_due_date_key` | integer | date key | Joins to dim_date.date_key. |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `receipt_id` | varchar | business key | Business identifier of the customer payment received. | must be filled |
| `application_line_number` | number(5,0) | business key | Line of the receipt: one per invoice it pays, plus one for any amount left unapplied. | must be filled |
| `receipt_number` | varchar(100) | attribute | Receipt or remittance number. |  |
| `receipt_date` | date | attribute | Date the money was received. | not in the future; not before invoice_date |
| `value_date` | date | attribute | Date the bank credited the money. |  |
| `customer_id` | varchar | link source | Customer who paid. |  |
| `legal_entity_id` | varchar | link source | Entity that received the money. |  |
| `invoice_id` | varchar | attribute | Invoice this line pays (matches invoice_id in the AR invoice feed); empty when unapplied. |  |
| `invoice_date` | date | attribute | Date of the invoice paid, for days-to-pay. | not after receipt_date |
| `invoice_due_date` | date | attribute | Due date of the invoice paid, for paid-late measures. |  |
| `payment_method` | varchar(50) | attribute | Bank transfer, Card, Direct Debit, Cheque, Cash or another method. |  |
| `bank_gl_account_id` | varchar | link source | Account number of the bank account the money went into. |  |
| `currency_code` | varchar(3) | link source | Currency of the receipt. |  |
| `exchange_rate` | number(18,10) | attribute | Rate used to convert to the functional currency. |  |
| `receipt_amount` | number(18,2) | attribute | Amount received on this line, in the receipt currency. |  |
| `applied_amount` | number(18,2) | attribute | Part of the amount applied to the invoice. |  |
| `unapplied_amount` | number(18,2) | attribute | Part of the amount not yet applied to any invoice. |  |
| `discount_taken_amount` | number(18,2) | attribute | Early-payment discount the customer took. | zero or more |
| `write_off_amount` | number(18,2) | attribute | Short payment written off against this line. | zero or more |
| `functional_amount` | number(18,2) | attribute | Amount received in the entity's functional currency. |  |
| `realised_fx_gain_loss` | number(18,2) | attribute | Exchange gain (positive) or loss (negative) realised on settlement. |  |
| `receipt_status` | varchar(50) | attribute | Applied, Partially Applied, Unapplied, On Account or Reversed. |  |
| `is_reversed` | boolean | attribute | True when the receipt was reversed (returned or bounced payment). |  |
| `reversal_reason` | varchar(255) | attribute | Why the receipt was reversed. |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(100) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_asset_depreciation

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `asset_depreciation_key` | varchar | key | Key of the asset depreciation: a hash, not a number. | must be filled |
| `fixed_asset_key` | varchar | link | Key of the fixed asset this row refers to; -1 when the record has not arrived. |  |
| `legal_entity_key` | varchar | link | Key of the legal entity this row refers to; -1 when the record has not arrived. |  |
| `accounting_period_key` | varchar | link | Key of the accounting period this row refers to; -1 when the record has not arrived. |  |
| `currency_key` | varchar | link | Key of the currency this row refers to; -1 when the record has not arrived. |  |
| `period_end_date_key` | integer | date key | Joins to dim_date.date_key. |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `asset_id` | varchar | business key | Fixed asset depreciated. | must be filled |
| `depreciation_book` | varchar(50) | business key | Book the figures are kept in: Corporate, Tax, IFRS or Local GAAP. | must be filled |
| `fiscal_year` | number(4,0) | business key | Fiscal year. | must be filled |
| `fiscal_period` | number(2,0) | business key | Fiscal period within the year. | must be filled |
| `legal_entity_id` | varchar | link source | Entity that owns the asset. |  |
| `period_end_date` | date | attribute | Last day of the period. |  |
| `currency_code` | varchar(3) | link source | Currency of the amounts: the entity's functional currency. |  |
| `cost_basis` | number(18,2) | attribute | Cost of the asset at the end of the period, after additions and disposals. |  |
| `depreciation_amount` | number(18,2) | attribute | Depreciation charged in the period. |  |
| `accumulated_depreciation` | number(18,2) | attribute | Depreciation charged to date, at the end of the period. | zero or more |
| `impairment_amount` | number(18,2) | attribute | Impairment charged in the period. |  |
| `revaluation_amount` | number(18,2) | attribute | Revaluation recognised in the period. |  |
| `net_book_value` | number(18,2) | attribute | Cost less accumulated depreciation and impairment, at the end of the period. |  |
| `disposal_gain_loss` | number(18,2) | attribute | Gain (positive) or loss (negative) on disposal in the period. |  |
| `is_disposed_in_period` | boolean | attribute | True when the asset was disposed of in the period. |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(100) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_bank_transaction

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `bank_transaction_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `bank_account_key` | varchar | link | FK to DIM_BANK_ACCOUNT; -1 when unknown. |  |
| `legal_entity_key` | varchar | link | FK to REFERENCE_DATA.DIM_LEGAL_ENTITY; -1 when unknown. |  |
| `currency_key` | varchar | link | FK to REFERENCE_DATA.DIM_CURRENCY; -1 when unknown. |  |
| `transaction_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `value_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `reconciled_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `is_reconciled` | expression | calculated | True when the feed reports the line as matched. |  |
| `has_unresolved_link` | boolean | flag | True while a linked record has not arrived; the row is read again until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `bank_transaction_id` | varchar | business key | Business identifier; part of the key of the bank transaction. | must be filled |
| `bank_account_id` | varchar | link source | Business identifier of the bank account; used to find `bank_account_key`. |  |
| `legal_entity_id` | varchar | link source | Business identifier of the legal entity; used to find `legal_entity_key`. |  |
| `currency_id` | varchar | link source | Business identifier of the currency; used to find `currency_key`. |  |
| `transaction_date` | date | attribute | TODO: describe |  |
| `value_date` | date | attribute | TODO: describe |  |
| `transaction_type` | varchar(50) | attribute | TODO: describe |  |
| `transaction_amount` | number(18,2) | attribute | Signed amount in the account's currency: money in is positive, money out negative. |  |
| `amount_reporting_currency` | number(18,2) | attribute | TODO: describe |  |
| `exchange_rate` | number(18,10) | attribute | TODO: describe |  |
| `counterparty_name` | varchar(255) | attribute | TODO: describe |  |
| `bank_reference` | varchar(255) | attribute | TODO: describe |  |
| `transaction_description` | varchar | attribute | TODO: describe |  |
| `reconciliation_status` | varchar(50) | attribute | TODO: describe |  |
| `reconciled_date` | date | attribute | TODO: describe |  |
| `matched_journal_entry_id` | varchar | attribute | TODO: describe |  |
| `matched_payment_id` | varchar | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_corporate_spend

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `spend_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `vendor_key` | varchar | link | FK to REFERENCE_DATA.DIM_VENDOR Text hash in the composite models; -1 when unknown. |  |
| `employee_key` | varchar | link | FK to REFERENCE_DATA.DIM_EMPLOYEE (Spender) Text hash in the composite models; -1 when unknown. |  |
| `gl_account_key` | varchar | link | FK to FINANCE.DIM_GL_ACCOUNT Text hash in the composite models; -1 when unknown. |  |
| `currency_key` | varchar | link | FK to REFERENCE_DATA.DIM_CURRENCY Text hash in the composite models; -1 when unknown. |  |
| `approved_by_employee_key` | varchar | link | FK to REFERENCE_DATA.DIM_EMPLOYEE (Approver) Text hash in the composite models; -1 when unknown. |  |
| `transaction_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `transaction_id` | varchar | business key | Source transaction ID | must be filled |
| `vendor_id` | varchar | link source | Business identifier of the vendor; used to find `vendor_key`. |  |
| `employee_id` | varchar | link source | Business identifier of the employee; used to find `employee_key`. |  |
| `gl_account_id` | varchar | link source | Business identifier of the gl account; used to find `gl_account_key`. |  |
| `currency_id` | varchar | link source | Business identifier of the currency; used to find `currency_key`. |  |
| `transaction_date` | date | attribute | Date of transaction |  |
| `merchant_name` | varchar(255) | attribute | Raw merchant name from source |  |
| `expense_category` | varchar(100) | attribute | Expense category (Travel, Meals, Software, Legal) |  |
| `description` | varchar | attribute | Transaction description/memo |  |
| `transaction_amount` | number(18,2) | attribute | Amount in original currency |  |
| `tax_amount` | number(18,2) | attribute | Tax amount |  |
| `tip_amount` | number(18,2) | attribute | Tip amount |  |
| `amount_reporting_currency` | number(18,2) | attribute | Amount converted to USD |  |
| `exchange_rate` | number(18,10) | attribute | Exchange rate applied |  |
| `approval_status` | varchar(50) | attribute | Status (Pending, Approved, Rejected) |  |
| `approved_by_employee_id` | varchar | link source | Business identifier of the employee; used to find `approved_by_employee_key`. |  |
| `approved_date` | timestamp_ntz | attribute | Date approved |  |
| `receipt_url` | varchar(500) | attribute | Link to receipt image |  |
| `has_receipt` | boolean | attribute | True if receipt attached |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(50) | load metadata | Source system (card, expense or legal spend platform) |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_general_ledger

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `gl_transaction_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `gl_account_key` | varchar | link | FK to FINANCE.DIM_GL_ACCOUNT Text hash in the composite models; -1 when unknown. |  |
| `customer_key` | varchar | link | FK to REFERENCE_DATA.DIM_CUSTOMER (nullable) Text hash in the composite models; -1 when unknown. |  |
| `vendor_key` | varchar | link | FK to REFERENCE_DATA.DIM_VENDOR (nullable) Text hash in the composite models; -1 when unknown. |  |
| `employee_key` | varchar | link | FK to REFERENCE_DATA.DIM_EMPLOYEE (nullable) Text hash in the composite models; -1 when unknown. |  |
| `location_key` | varchar | link | FK to REFERENCE_DATA.DIM_LOCATION (nullable) Text hash in the composite models; -1 when unknown. |  |
| `currency_key` | varchar | link | FK to REFERENCE_DATA.DIM_CURRENCY Text hash in the composite models; -1 when unknown. |  |
| `approved_by_key` | varchar | link | FK to DIM_EMPLOYEE (approver) Text hash in the composite models; -1 when unknown. |  |
| `created_by_key` | varchar | link | FK to DIM_EMPLOYEE (creator) Text hash in the composite models; -1 when unknown. |  |
| `legal_entity_key` | varchar | link | Key of the legal entity this row refers to; -1 when the record has not arrived. |  |
| `cost_center_key` | varchar | link | Key of the cost centre this row refers to; -1 when the record has not arrived. |  |
| `intercompany_legal_entity_key` | varchar | link | Key of the legal entity this row refers to; -1 when the record has not arrived. |  |
| `transaction_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE (transaction date) |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `journal_entry_id` | varchar | business key | Journal entry ID | must be filled |
| `journal_entry_number` | varchar(100) | attribute | User-facing JE number |  |
| `line_number` | number(5,0) | business key | Line number within journal entry | must be filled |
| `transaction_timestamp` | timestamp_ntz | attribute | Transaction timestamp | not in the future |
| `posting_date_key` | number(8,0) | attribute | FK to REFERENCE_DATA.DIM_DATE (posting date) |  |
| `period_name` | varchar(50) | attribute | Accounting period (e.g., "2025-11", "Q4 2025") |  |
| `fiscal_year` | number(4,0) | attribute | Fiscal year |  |
| `fiscal_quarter` | number(1,0) | attribute | Fiscal quarter (1-4) |  |
| `fiscal_month` | number(2,0) | attribute | Fiscal month (1-12) |  |
| `gl_account_id` | varchar | link source | Business identifier of the gl account; used to find `gl_account_key`. |  |
| `customer_id` | varchar | link source | Business identifier of the customer; used to find `customer_key`. |  |
| `vendor_id` | varchar | link source | Business identifier of the vendor; used to find `vendor_key`. |  |
| `employee_id` | varchar | link source | Business identifier of the employee; used to find `employee_key`. |  |
| `location_id` | varchar | link source | Business identifier of the location; used to find `location_key`. |  |
| `department_name` | varchar(255) | attribute | Department (if not in location) |  |
| `class_name` | varchar(255) | attribute | Class/division for segment reporting |  |
| `legal_entity_id` | varchar | link source | Entity whose books the line is in. |  |
| `cost_center_id` | varchar | link source | Cost centre the line is charged to. |  |
| `intercompany_legal_entity_id` | varchar | link source | Trading partner entity for an intercompany line; empty otherwise. |  |
| `project_id` | varchar | attribute | Project the line is charged to, if any. |  |
| `posted_timestamp` | timestamp_ntz | attribute | When the line was posted to the ledger, as opposed to the date it is dated (transaction_timestamp). |  |
| `debit_amount` | number(18,2) | attribute | Debit amount (NULL or 0 if credit) |  |
| `credit_amount` | number(18,2) | attribute | Credit amount (NULL or 0 if debit) |  |
| `net_amount` | number(18,2) | attribute | Net amount (debit - credit, can be negative) |  |
| `currency_code` | varchar(3) | attribute | Transaction currency |  |
| `currency_id` | varchar | link source | Business identifier of the currency; used to find `currency_key`. |  |
| `exchange_rate` | number(18,10) | attribute | Exchange rate to base currency |  |
| `base_currency_debit` | number(18,2) | attribute | Debit in base currency |  |
| `base_currency_credit` | number(18,2) | attribute | Credit in base currency |  |
| `base_currency_net` | number(18,2) | attribute | Net in base currency |  |
| `quantity` | number(18,4) | attribute | Quantity (for inventory accounts) | zero or more |
| `unit_of_measure` | varchar(20) | attribute | Unit of measure |  |
| `transaction_type` | varchar(50) | attribute | Type (Journal Entry, Invoice, Bill, Payment, Adjustment) |  |
| `transaction_source` | varchar(100) | attribute | Source module (AP, AR, Payroll, Inventory, Manual) |  |
| `is_manual_entry` | boolean | attribute | True if manual journal entry |  |
| `is_system_generated` | boolean | attribute | True if auto-generated |  |
| `is_adjustment` | boolean | attribute | True if adjustment entry |  |
| `is_recurring` | boolean | attribute | True if from recurring template |  |
| `is_closing_entry` | boolean | attribute | True if period/year-end closing |  |
| `line_description` | varchar | attribute | Line item description |  |
| `memo` | varchar | attribute | Transaction memo |  |
| `is_reversing` | boolean | attribute | True if reversing entry |  |
| `reversal_date` | date | attribute | Date entry will reverse |  |
| `original_transaction_id` | varchar | attribute | Original transaction ID (if reverse) |  |
| `is_posted` | boolean | attribute | True if posted to GL |  |
| `is_approved` | boolean | attribute | True if approved |  |
| `approved_by_id` | varchar | link source | Business identifier of the employee; used to find `approved_by_key`. |  |
| `approved_date` | date | attribute | Approval date |  |
| `created_by_id` | varchar | link source | Business identifier of the employee; used to find `created_by_key`. |  |
| `is_reconciled` | boolean | attribute | True if reconciled |  |
| `reconciliation_date` | date | attribute | Reconciliation date |  |
| `reconciliation_id` | varchar | attribute | Reconciliation batch ID |  |
| `source_document_type` | varchar(100) | attribute | Source document type (Invoice, Bill, Payment, etc.) |  |
| `source_document_id` | varchar | attribute | Source document ID |  |
| `source_document_number` | varchar(100) | attribute | Source document number |  |
| `journal_batch_number` | varchar(50) | attribute | Journal batch number |  |
| `loaded_timestamp` | timestamp_ntz | attribute | ETL load timestamp |  |
| `source_system` | varchar(50) | load metadata | Source accounting system |  |
| `source_record_id` | varchar | attribute | ID of the record in the system it came from (source_system), when that differs from the business ID; for tracing a row back to the ERP or app. |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_gl_period_balance

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `gl_period_balance_key` | varchar | key | Key of the gl period balance: a hash, not a number. | must be filled |
| `legal_entity_key` | varchar | link | Key of the legal entity this row refers to; -1 when the record has not arrived. |  |
| `gl_account_key` | varchar | link | Key of the gl account this row refers to; -1 when the record has not arrived. |  |
| `cost_center_key` | varchar | link | Key of the cost centre this row refers to; -1 when the record has not arrived. |  |
| `accounting_period_key` | varchar | link | Key of the accounting period this row refers to; -1 when the record has not arrived. |  |
| `intercompany_legal_entity_key` | varchar | link | Key of the legal entity this row refers to; -1 when the record has not arrived. |  |
| `currency_key` | varchar | link | Key of the currency this row refers to; -1 when the record has not arrived. |  |
| `period_end_date_key` | integer | date key | Joins to dim_date.date_key. |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `legal_entity_id` | varchar | business key | Entity whose books hold the balance. | must be filled |
| `gl_account_id` | varchar | business key | Account number of the general ledger account. | must be filled |
| `cost_center_id` | varchar | business key | Cost centre of the balance; empty when the ledger does not split by cost centre. |  |
| `fiscal_year` | number(4,0) | business key | Fiscal year. | must be filled |
| `fiscal_period` | number(2,0) | business key | Fiscal period within the year. | must be filled |
| `scenario` | varchar(50) | business key | Actual, Budget, Forecast or another plan version's category. | must be filled |
| `scenario_version` | varchar(100) | business key | Plan version, for example Budget 2026 v2 or Q2 Reforecast; empty for actuals. |  |
| `intercompany_legal_entity_id` | varchar | business key | Trading partner entity for intercompany balances; empty otherwise. |  |
| `period_end_date` | date | attribute | Last day of the period. |  |
| `functional_currency_code` | varchar(3) | link source | Currency of the amounts: the entity's functional currency. |  |
| `opening_balance` | number(18,2) | attribute | Balance at the start of the period. Debits positive, credits negative. |  |
| `period_debit` | number(18,2) | attribute | Debits posted in the period. | zero or more |
| `period_credit` | number(18,2) | attribute | Credits posted in the period, as a positive number. | zero or more |
| `period_net` | number(18,2) | attribute | Debits less credits in the period. |  |
| `closing_balance` | number(18,2) | attribute | Balance at the end of the period: opening plus net. Debits positive, credits negative. |  |
| `statistical_quantity` | number(18,4) | attribute | Non-financial quantity held against the account (headcount, square metres, units), if the ledger keeps one. |  |
| `project_id` | varchar | attribute | Project the balance belongs to, if the ledger splits by project. |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(100) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_intercompany

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `intercompany_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `from_legal_entity_key` | varchar | link | FK to DIM_LEGAL_ENTITY; -1 when unknown. |  |
| `to_legal_entity_key` | varchar | link | FK to DIM_LEGAL_ENTITY; -1 when unknown. |  |
| `currency_key` | varchar | link | FK to DIM_CURRENCY; -1 when unknown. |  |
| `transaction_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `has_unresolved_link` | boolean | flag | True while a linked record has not arrived; the row is read again until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `intercompany_id` | varchar | business key | Business identifier; part of the key of the intercompany. | must be filled |
| `from_legal_entity_id` | varchar | link source | Business identifier of the legal entity; used to find `from_legal_entity_key`. |  |
| `to_legal_entity_id` | varchar | link source | Business identifier of the legal entity; used to find `to_legal_entity_key`. |  |
| `currency_id` | varchar | link source | Business identifier of the currency; used to find `currency_key`. |  |
| `transaction_date` | date | attribute | TODO: describe |  |
| `transaction_type` | varchar(50) | attribute | TODO: describe |  |
| `intercompany_amount` | number(18,2) | attribute | TODO: describe |  |
| `matched_intercompany_id` | varchar | attribute | TODO: describe |  |
| `is_eliminated` | boolean | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_lease_schedule

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `lease_schedule_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `lease_key` | varchar | link | FK to DIM_LEASE; -1 when unknown. |  |
| `currency_key` | varchar | link | FK to DIM_CURRENCY; -1 when unknown. |  |
| `period_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `has_unresolved_link` | boolean | flag | True while a linked record has not arrived; the row is read again until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `lease_schedule_id` | varchar | business key | Business identifier; part of the key of the lease schedule. | must be filled |
| `lease_id` | varchar | link source | Business identifier of the lease; used to find `lease_key`. |  |
| `currency_id` | varchar | link source | Business identifier of the currency; used to find `currency_key`. |  |
| `period_date` | date | attribute | TODO: describe |  |
| `payment_amount` | number(18,2) | attribute | TODO: describe |  |
| `interest_amount` | number(18,2) | attribute | TODO: describe |  |
| `principal_amount` | number(18,2) | attribute | TODO: describe |  |
| `liability_balance` | number(18,2) | attribute | Liability at the end of the period: not added across periods. |  |
| `right_of_use_value` | number(18,2) | attribute | TODO: describe |  |
| `depreciation_amount` | number(18,2) | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_loan_schedule

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `loan_schedule_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `loan_key` | varchar | link | FK to DIM_LOAN; -1 when unknown. |  |
| `currency_key` | varchar | link | FK to DIM_CURRENCY; -1 when unknown. |  |
| `period_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `has_unresolved_link` | boolean | flag | True while a linked record has not arrived; the row is read again until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `loan_schedule_id` | varchar | business key | Business identifier; part of the key of the loan schedule. | must be filled |
| `loan_id` | varchar | link source | Business identifier of the loan; used to find `loan_key`. |  |
| `currency_id` | varchar | link source | Business identifier of the currency; used to find `currency_key`. |  |
| `period_date` | date | attribute | TODO: describe |  |
| `repayment_amount` | number(18,2) | attribute | TODO: describe |  |
| `interest_amount` | number(18,2) | attribute | TODO: describe |  |
| `balance_outstanding` | number(18,2) | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_revenue_schedule

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `revenue_schedule_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `customer_key` | varchar | link | FK to DIM_CUSTOMER; -1 when unknown. |  |
| `product_key` | varchar | link | FK to PRODUCTS.DIM_PRODUCT; -1 when unknown. |  |
| `gl_account_key` | varchar | link | FK to DIM_GL_ACCOUNT; -1 when unknown. |  |
| `legal_entity_key` | varchar | link | FK to REFERENCE_DATA.DIM_LEGAL_ENTITY; -1 when unknown. |  |
| `currency_key` | varchar | link | FK to REFERENCE_DATA.DIM_CURRENCY; -1 when unknown. |  |
| `recognition_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `service_start_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `service_end_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `recognised_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `is_recognised` | expression | calculated | True when the source reports the line as recognised; otherwise it is deferred. |  |
| `has_unresolved_link` | boolean | flag | True while a linked record has not arrived; the row is read again until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `revenue_schedule_id` | varchar | business key | Business identifier; part of the key of the revenue schedule. | must be filled |
| `invoice_id` | varchar | attribute | TODO: describe |  |
| `invoice_line_number` | number(9,0) | attribute | TODO: describe |  |
| `contract_id` | varchar | attribute | TODO: describe |  |
| `customer_id` | varchar | link source | Business identifier of the customer; used to find `customer_key`. |  |
| `product_id` | varchar | link source | Business identifier of the product; used to find `product_key`. |  |
| `gl_account_id` | varchar | link source | Business identifier of the gl account; used to find `gl_account_key`. |  |
| `legal_entity_id` | varchar | link source | Business identifier of the legal entity; used to find `legal_entity_key`. |  |
| `currency_id` | varchar | link source | Business identifier of the currency; used to find `currency_key`. |  |
| `recognition_date` | date | attribute | TODO: describe |  |
| `service_start_date` | date | attribute | TODO: describe |  |
| `service_end_date` | date | attribute | TODO: describe |  |
| `scheduled_amount` | number(18,2) | attribute | TODO: describe |  |
| `amount_reporting_currency` | number(18,2) | attribute | TODO: describe |  |
| `recognition_status` | varchar(50) | attribute | TODO: describe |  |
| `recognised_date` | date | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_tax_transaction

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `tax_transaction_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `tax_code_key` | varchar | link | FK to DIM_TAX_CODE; -1 when unknown. |  |
| `legal_entity_key` | varchar | link | FK to REFERENCE_DATA.DIM_LEGAL_ENTITY; -1 when unknown. |  |
| `currency_key` | varchar | link | FK to REFERENCE_DATA.DIM_CURRENCY; -1 when unknown. |  |
| `tax_point_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `filed_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `has_unresolved_link` | boolean | flag | True while a linked record has not arrived; the row is read again until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `tax_transaction_id` | varchar | business key | Business identifier; part of the key of the tax transaction. | must be filled |
| `tax_code_id` | varchar | link source | Business identifier of the tax code; used to find `tax_code_key`. |  |
| `legal_entity_id` | varchar | link source | Business identifier of the legal entity; used to find `legal_entity_key`. |  |
| `currency_id` | varchar | link source | Business identifier of the currency; used to find `currency_key`. |  |
| `source_document_type` | varchar(50) | attribute | TODO: describe |  |
| `source_document_id` | varchar | attribute | TODO: describe |  |
| `tax_point_date` | date | attribute | TODO: describe |  |
| `tax_direction` | varchar(50) | attribute | Output (charged on sales) or input (paid on purchases). Amounts are positive for both. |  |
| `net_amount` | number(18,2) | attribute | TODO: describe |  |
| `tax_amount` | number(18,2) | attribute | TODO: describe |  |
| `tax_amount_reporting_currency` | number(18,2) | attribute | TODO: describe |  |
| `return_period` | varchar(50) | attribute | TODO: describe |  |
| `filing_status` | varchar(50) | attribute | TODO: describe |  |
| `filed_date` | date | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |
