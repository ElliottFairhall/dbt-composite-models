-- New report: working capital by legal entity and period from the actual period balances: days sales
-- outstanding, days payable outstanding, days inventory outstanding, the cash conversion cycle and
-- the current and quick ratios. Accounts are recognised by their type, sub-type and statement
-- section (Accounts Receivable, Accounts Payable, Inventory, Cost of Sales, Current Assets and
-- Current Liabilities), so those labels must be used in the chart of accounts feed.
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('finance' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

{%- set days -%}
    COALESCE(DATEDIFF('day', d.PERIOD_START_DATE, d.PERIOD_END_DATE) + 1, EXTRACT(DAY FROM d.PERIOD_END_DATE))
{%- endset %}

WITH figures AS (
    SELECT
        b.legal_entity_key,
        b.fiscal_year,
        b.fiscal_period,
        b.period_end_date,
        b.functional_currency_code,
        MAX(p.period_start_date)                                                       AS period_start_date,
        SUM(CASE WHEN a.account_sub_type ILIKE '%receivable%' THEN b.closing_balance ELSE 0 END) AS trade_receivables,
        -SUM(CASE WHEN a.account_sub_type ILIKE '%payable%' THEN b.closing_balance ELSE 0 END)   AS trade_payables,
        SUM(CASE WHEN a.account_sub_type ILIKE '%inventor%' THEN b.closing_balance ELSE 0 END)   AS inventory,
        SUM(CASE WHEN a.is_bank_account THEN b.closing_balance ELSE 0 END)                      AS cash,
        -SUM(CASE WHEN a.account_type IN ('Revenue', 'Income') THEN b.period_net ELSE 0 END)     AS revenue,
        SUM(CASE
            WHEN
                a.account_type = 'Cost of Sales'
                OR a.account_sub_type ILIKE '%cost of%'
                OR a.account_category ILIKE '%cost of%' THEN b.period_net
            ELSE 0
        END)        AS cost_of_sales,
        SUM(CASE
            WHEN
                a.financial_statement_section ILIKE '%current asset%'
                AND a.financial_statement_section NOT ILIKE '%non%current%' THEN b.closing_balance
            ELSE 0
        END) AS current_assets,
        -SUM(CASE
            WHEN
                a.financial_statement_section ILIKE '%current liabilit%'
                AND a.financial_statement_section NOT ILIKE '%non%current%' THEN b.closing_balance
            ELSE 0
        END) AS current_liabilities
    FROM {{ current_keys('fact_gl_period_balance') }} AS b
    INNER JOIN {{ source('pub_finance', 'dim_gl_account') }} AS a
        ON b.gl_account_key = a.gl_account_key
    LEFT JOIN {{ current_keys('dim_accounting_period') }} AS p
        ON b.accounting_period_key = p.accounting_period_key
    WHERE b.scenario = 'Actual'
    GROUP BY
        b.legal_entity_key,
        b.fiscal_year,
        b.fiscal_period,
        b.period_end_date,
        b.functional_currency_code
)

SELECT
    d.legal_entity_key,
    e.legal_entity_name,
    d.fiscal_year,
    d.fiscal_period,
    d.period_end_date,
    {{ days }}                                                                          AS days_in_period,
    d.functional_currency_code,
    d.trade_receivables,
    d.trade_payables,
    d.inventory,
    d.cash,
    d.revenue,
    d.cost_of_sales,
    d.current_assets,
    d.current_liabilities,
    d.current_assets - d.current_liabilities                                           AS net_working_capital,
    CASE WHEN d.revenue <> 0 THEN d.trade_receivables / d.revenue * {{ days }} END AS days_sales_outstanding,
    CASE WHEN d.cost_of_sales <> 0 THEN d.trade_payables / d.cost_of_sales * {{ days }} END AS days_payable_outstanding,
    CASE WHEN d.cost_of_sales <> 0 THEN d.inventory / d.cost_of_sales * {{ days }} END AS days_inventory_outstanding,
    CASE
        WHEN d.revenue <> 0 AND d.cost_of_sales <> 0
            THEN (
                d.trade_receivables / d.revenue + d.inventory / d.cost_of_sales
                - d.trade_payables / d.cost_of_sales
            ) * {{ days }}
    END             AS cash_conversion_cycle_days,
    CASE WHEN d.current_liabilities <> 0 THEN d.current_assets / d.current_liabilities END AS current_ratio,
    CASE
        WHEN d.current_liabilities <> 0
            THEN (d.current_assets - d.inventory) / d.current_liabilities
    END              AS quick_ratio
FROM figures AS d
LEFT JOIN {{ current_keys('dim_legal_entity') }} AS e
    ON d.legal_entity_key = e.legal_entity_key
