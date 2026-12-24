-- From sql_scripts/30_MODELS_DB/FINANCE/V033__dynamic_tables_wave1/V01367__DT_GL_TRIAL_BALANCE.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('finance' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    a.gl_account_key,
    a.account_number,
    a.account_name,
    a.account_type,
    a.account_sub_type,
    a.account_category,
    CURRENT_DATE()              AS report_date,
    SUM(f.base_currency_debit)  AS total_debits,
    SUM(f.base_currency_credit) AS total_credits,
    SUM(f.base_currency_net)    AS net_balance,
    COUNT(f.gl_transaction_key) AS transaction_count
FROM {{ current_keys('fact_general_ledger') }} AS f
INNER JOIN {{ as_now('dim_gl_account', 'gl_account_key') }} AS a
    ON
        f.gl_account_key = a.version_key
        AND a.is_current = TRUE
GROUP BY
    a.gl_account_key,
    a.account_number,
    a.account_name,
    a.account_type,
    a.account_sub_type,
    a.account_category
