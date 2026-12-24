-- New report: balance sheet by legal entity and period from the actual period balances, in the
-- functional currency and in the reporting currency at the closing rate.
-- depends_on: {{ source('pub_reference_data', 'fact_fx_rate_daily') }}
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('finance' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    b.legal_entity_key,
    e.legal_entity_name,
    b.fiscal_year,
    b.fiscal_period,
    b.period_end_date,
    a.financial_statement_section,
    a.account_type,
    a.account_sub_type,
    a.group_account_number,
    b.functional_currency_code,
    SUM(b.opening_balance)                                          AS opening_balance,
    SUM(b.period_net)                                               AS period_movement,
    SUM(b.closing_balance)                                          AS closing_balance,
    -- liabilities and equity are credits; shown as positive figures
    SUM(CASE
        WHEN a.account_type IN ('Liability', 'Equity') THEN -b.closing_balance
        ELSE b.closing_balance
    END)                            AS presented_balance,
    {{ reporting_currency() }}                                      AS reporting_currency_code,
    MAX({{ fx_rate('fx', 'b.FUNCTIONAL_CURRENCY_CODE') }})          AS closing_rate,
    SUM(b.closing_balance * {{ fx_rate('fx', 'b.FUNCTIONAL_CURRENCY_CODE') }}) AS closing_balance_reporting,
    COUNT(DISTINCT b.gl_account_key)                                AS account_count
FROM {{ current_keys('fact_gl_period_balance') }} AS b
INNER JOIN {{ source('pub_finance', 'dim_gl_account') }} AS a
    ON b.gl_account_key = a.gl_account_key
LEFT JOIN {{ current_keys('dim_legal_entity') }} AS e
    ON b.legal_entity_key = e.legal_entity_key
{{ fx_join('fx', 'b.FUNCTIONAL_CURRENCY_CODE', 'b.PERIOD_END_DATE', 'Closing') }}
WHERE
    b.scenario = 'Actual'
    AND (a.financial_statement ILIKE '%balance%' OR a.account_type IN ('Asset', 'Liability', 'Equity'))
GROUP BY
    b.legal_entity_key,
    e.legal_entity_name,
    b.fiscal_year,
    b.fiscal_period,
    b.period_end_date,
    a.financial_statement_section,
    a.account_type,
    a.account_sub_type,
    a.group_account_number,
    b.functional_currency_code
