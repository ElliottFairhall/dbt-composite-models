-- New report: cash flow by legal entity, month and cash flow category, direct method, from the ledger.
-- In a balanced journal that touches a bank account, the other lines add up to the cash movement
-- with the opposite sign, so each of those lines' amount (negated) is cash in or out for its
-- account's cash_flow_category (Operating, Investing, Financing). Journals with only bank lines are
-- transfers between cash accounts. Amounts are in the functional currency (BASE_CURRENCY_NET).
{#- Full refresh: Snowflake fails to load this one incrementally (internal error, December 2026). -#}
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('finance' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode='FULL',
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH lines AS (
    SELECT
        f.journal_entry_id,
        f.legal_entity_key,
        CAST(DATE_TRUNC('month', f.transaction_timestamp) AS DATE) AS month_start_date,
        COALESCE(f.base_currency_net, f.net_amount)               AS amount,
        COALESCE(a.is_bank_account, FALSE)                        AS is_cash,
        a.cash_flow_category
    FROM {{ current_keys('fact_general_ledger') }} AS f
    INNER JOIN {{ source('pub_finance', 'dim_gl_account') }} AS a
        ON f.gl_account_key = a.gl_account_key
),

journals AS (
    SELECT
        l.journal_entry_id,
        MAX(CASE WHEN l.is_cash THEN 1 ELSE 0 END)     AS has_cash,
        MAX(CASE WHEN l.is_cash THEN 0 ELSE 1 END)     AS has_other
    FROM lines AS l
    GROUP BY l.journal_entry_id
),

flows AS (
    -- cash effect of the non-cash lines of journals that move cash
    SELECT
        l.journal_entry_id,
        l.legal_entity_key,
        l.month_start_date,
        COALESCE(l.cash_flow_category, 'Unclassified') AS cash_flow_category,
        -l.amount                                      AS cash_effect
    FROM lines AS l
    INNER JOIN journals AS j
        ON l.journal_entry_id = j.journal_entry_id
    WHERE
        j.has_cash = 1
        AND NOT l.is_cash
    UNION ALL
    -- journals between cash accounts only
    SELECT
        l.journal_entry_id,
        l.legal_entity_key,
        l.month_start_date,
        'Transfer between cash accounts',
        l.amount
    FROM lines AS l
    INNER JOIN journals AS j
        ON l.journal_entry_id = j.journal_entry_id
    WHERE
        j.has_cash = 1
        AND j.has_other = 0
)

SELECT
    w.legal_entity_key,
    e.legal_entity_name,
    e.functional_currency_code,
    w.month_start_date,
    w.cash_flow_category,
    SUM(CASE WHEN w.cash_effect > 0 THEN w.cash_effect ELSE 0 END)  AS cash_inflow,
    SUM(CASE WHEN w.cash_effect < 0 THEN -w.cash_effect ELSE 0 END) AS cash_outflow,
    SUM(w.cash_effect)                                              AS net_cash_flow,
    COUNT(DISTINCT w.journal_entry_id)                              AS journal_count
FROM flows AS w
LEFT JOIN {{ current_keys('dim_legal_entity') }} AS e
    ON w.legal_entity_key = e.legal_entity_key
GROUP BY
    w.legal_entity_key,
    e.legal_entity_name,
    e.functional_currency_code,
    w.month_start_date,
    w.cash_flow_category
