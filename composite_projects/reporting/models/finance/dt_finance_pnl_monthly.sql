-- From sql_scripts/30_MODELS_DB/FINANCE/V033__dynamic_tables_wave1/V01370__DT_FINANCE_PNL_MONTHLY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('finance' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='4 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    d.year,
    d.month_number,
    d.month_name,
    a.account_type,
    a.account_category,
    SUM(f.base_currency_net)    AS net_amount,
    SUM(f.base_currency_debit)  AS total_debits,
    SUM(f.base_currency_credit) AS total_credits,
    COUNT(f.gl_transaction_key) AS transaction_count
FROM {{ current_keys('fact_general_ledger') }} AS f
INNER JOIN {{ source('pub_reference_data', 'dim_date') }} AS d
    ON f.transaction_date_key = d.date_key
INNER JOIN {{ as_now('dim_gl_account', 'gl_account_key') }} AS a
    ON
        f.gl_account_key = a.version_key
        AND a.is_current = TRUE
-- a closing entry moves a year's result to equity; left in, it would zero the income and costs
WHERE
    NOT (
        COALESCE(f.is_closing_entry, FALSE)
        AND a.account_type IN ('Revenue', 'Income', 'Cost of Sales', 'Expense')
    )
GROUP BY
    d.year,
    d.month_number,
    d.month_name,
    a.account_type,
    a.account_category
