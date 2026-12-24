# finance

The general ledger and everything around it: accounts, cost centres and periods, payables and receivables, bank transactions, tax, fixed assets, leases, loans, intercompany balances and revenue schedules.

**How it is used.** Used by the finance team and auditors. Money columns keep their own currency; conversion to the reporting currency is done in the reports.

## At a glance

- **Models:** 36 SQL files, 22 with their columns described
- **Build order:** 16 of 31, after the projects it reads
- **Reads from:** `products`, `reference_data`, `shared`
- **Read by:** `orders`, `reporting`, `supply_chain`

## Models

| Model | Kind | What it holds | Key or grain | Reads |
| --- | --- | --- | --- | --- |
| `dim_accounting_period` | Type 1 dimension | Accounting periods of each legal entity with their dates and close status (open, closed, locked), for period-close tracking and postings after close. | key: legal_entity_id, fiscal_year, fiscal_period | `dim_employee`, `dim_legal_entity` |
| `dim_bank_account` | Type 2 dimension | Bank account dimension: one row per version of each bank account, with an unknown member. | key: bank_account_id | `dim_gl_account`, `dim_legal_entity`, `ods_bank_account` |
| `dim_cost_center` | Type 2 dimension | Cost centres (departments, teams, sites or budget holders) that costs and revenue are charged to, with their hierarchy, function and owner. | key: cost_center_id | `dim_business_unit`, `dim_employee`, `dim_legal_entity`, `dim_location`, `ods_cost_center` |
| `dim_fixed_asset` | Type 2 dimension | Fixed asset register: each asset's class, cost, life, depreciation method, accounts, owner, site and status. | key: asset_id | `dim_cost_center`, `dim_employee`, `dim_gl_account`, `dim_legal_entity`, `dim_location`, `dim_vendor` ... |
| `dim_gl_account` | Type 2 dimension | General Ledger chart of accounts dimension with hierarchical structure. | key: account_number | `ods_gl_account` |
| `dim_lease` | Type 2 dimension | Lease dimension: one row per version of each lease, with an unknown member. | key: lease_id | `dim_legal_entity`, `dim_vendor`, `ods_lease` |
| `dim_loan` | Type 2 dimension | Loan dimension: one row per version of each loan, with an unknown member. | key: loan_id | `dim_legal_entity`, `ods_loan` |
| `dim_tax_code` | Type 2 dimension | Tax code dimension: one row per version of each tax code, with an unknown member. | key: tax_code_id | `ods_tax_code` |
| `fact_ap_bill` | Fact | Accounts Payable bill/vendor invoice fact at line item grain from the accounting system. | grain: bill_id, line_number | `dim_cost_center`, `dim_currency`, `dim_employee`, `dim_gl_account`, `dim_legal_entity`, `dim_location` ... |
| `fact_ap_payment` | Fact | Payments made to suppliers and the bills each paid, with early-payment discounts offered and taken. | grain: payment_id, application_line_number | `dim_currency`, `dim_employee`, `dim_gl_account`, `dim_legal_entity`, `dim_vendor` |
| `fact_ar_invoice` | Fact | Accounts Receivable invoice fact at line item grain from the accounting system. | grain: invoice_id, line_number | `dim_currency`, `dim_customer`, `dim_gl_account`, `dim_legal_entity`, `dim_location`, `dim_product` |
| `fact_ar_receipt` | Fact | Customer payments received and how each was applied to invoices (cash application), with discounts, write-offs and reversals. | grain: receipt_id, application_line_number | `dim_currency`, `dim_customer`, `dim_gl_account`, `dim_legal_entity` |
| `fact_asset_depreciation` | Fact | Depreciation of each fixed asset by period and depreciation book: charge, accumulated depreciation, impairment and net book value. | grain: asset_id, depreciation_book, fiscal_year, fiscal_period | `dim_accounting_period`, `dim_currency`, `dim_fixed_asset`, `dim_legal_entity` |
| `fact_bank_transaction` | Fact | One row per line on a bank statement, with whether it has been matched to the ledger or a payment. | grain: bank_transaction_id | `dim_bank_account`, `dim_currency`, `dim_legal_entity` |
| `fact_corporate_spend` | Fact | Corporate spend fact table integrating card, expense and legal spend systems. | grain: transaction_id | `dim_currency`, `dim_employee`, `dim_gl_account`, `dim_vendor` |
| `fact_general_ledger` | Fact | General Ledger fact table at journal entry line grain from the accounting system. | grain: journal_entry_id, line_number | `dim_cost_center`, `dim_currency`, `dim_customer`, `dim_employee`, `dim_gl_account`, `dim_legal_entity` ... |
| `fact_gl_period_balance` | Fact | General ledger balances by entity, account, cost centre and period for actuals, budgets and forecasts (the trial balance an ERP exports). | grain: legal_entity_id, gl_account_id, cost_center_id, fiscal_year, fiscal_period, scenario, scenario_version, intercompany_legal_entity_id | `dim_accounting_period`, `dim_cost_center`, `dim_currency`, `dim_gl_account`, `dim_legal_entity` |
| `fact_intercompany` | Fact | One row per charge from one legal entity to another. | grain: intercompany_id | `dim_currency`, `dim_legal_entity` |
| `fact_lease_schedule` | Fact | One row per lease and period from the schedule the source supplies. | grain: lease_schedule_id | `dim_currency`, `dim_lease` |
| `fact_loan_schedule` | Fact | One row per loan and repayment date. | grain: loan_schedule_id | `dim_currency`, `dim_loan` |
| `fact_revenue_schedule` | Fact | One row per line of the revenue schedule the source system supplies: what is earned, and when. | grain: revenue_schedule_id | `dim_currency`, `dim_customer`, `dim_gl_account`, `dim_legal_entity`, `dim_product` |
| `fact_tax_transaction` | Fact | One row per tax amount on a sale or purchase, with the return period it belongs to. | grain: tax_transaction_id | `dim_currency`, `dim_legal_entity`, `dim_tax_code` |
| `ods_bank_account` | History table | History of the bank account: every version of each record, kept by the SCD2 materialisation. |  | `stg_bank_account` |
| `ods_cost_center` | History table | History of the cost centre: every version of each record, kept by the SCD2 materialisation and never rebuilt. |  | `stg_cost_center` |
| `ods_fixed_asset` | History table | History of the fixed asset: every version of each record, kept by the SCD2 materialisation and never rebuilt. |  | `stg_fixed_asset` |
| `ods_gl_account` | History table | History of the gl account: every version of each record, kept by the SCD2 materialisation and never rebuilt. |  | `stg_gl_account` |
| `ods_lease` | History table | History of the lease: every version of each record, kept by the SCD2 materialisation. |  | `stg_lease` |
| `ods_loan` | History table | History of the loan: every version of each record, kept by the SCD2 materialisation. |  | `stg_loan` |
| `ods_tax_code` | History table | History of the tax code: every version of each record, kept by the SCD2 materialisation. |  | `stg_tax_code` |

7 staging views (`stg_*`) read the feeds and give the models above clean, typed input; they are not listed.

## Build and test

From `solutions/dbt_composite`, with the dbt environment active and the Snowflake connection variables set (see operations):

```bash
dbt build --project-dir ../composite_projects/finance --profiles-dir .
```

The whole platform is built in dependency order by `python tools/dbt_pipeline.py deploy`; see [operations](../../dbt_composite/docs/operations.md) for the options and the variables.

## Read more

- [Definitions](../../dbt_composite/docs/definitions.md): what each figure means and what checks it
- [Architecture](../../dbt_composite/docs/architecture.md): how keys, links and history work
- [Glossary](../../dbt_composite/docs/glossary-business.md): business terms
- [Every column of every model in this project](../../dbt_composite/docs/models/finance.md)
- [Data dictionary](../../dbt_composite/docs/dictionary/README.md): types, roles and descriptions as CSV

Generated by `generate_project_docs.py` from `docs/projects.yml` and the models. Edit those, not this file.
