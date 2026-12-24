-- Every journal entry must balance: debits equal credits in the base currency. A warning, not a failure.
{{ config(severity='warn', enabled=(var('domains', none) is none or 'finance' in var('domains'))) }}
select
    journal_entry_id,
    sum(coalesce(base_currency_debit, debit_amount, 0)) as debits,
    sum(coalesce(base_currency_credit, credit_amount, 0)) as credits
from {{ source('pub_finance', 'fact_general_ledger') }}
group by journal_entry_id
having abs(sum(coalesce(base_currency_debit, debit_amount, 0)) - sum(coalesce(base_currency_credit, credit_amount, 0))) > 0.01
