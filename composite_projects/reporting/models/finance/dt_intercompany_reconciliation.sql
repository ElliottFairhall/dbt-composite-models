-- New report: intercompany reconciliation. Each entity's actual balance with a partner entity is set
-- against the partner's balance with it, both converted to the reporting currency at the closing
-- rate. A receivable on one side and a payable on the other add up to zero when they agree;
-- IS_MATCHED allows intercompany_tolerance of difference.
-- depends_on: {{ source('pub_reference_data', 'fact_fx_rate_daily') }}
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('finance' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH sides AS (
    SELECT
        b.legal_entity_id,
        b.intercompany_legal_entity_id,
        b.fiscal_year,
        b.fiscal_period,
        MAX(b.period_end_date)                                                       AS period_end_date,
        MAX(b.functional_currency_code)                                              AS functional_currency_code,
        SUM(b.closing_balance)                                                       AS closing_balance,
        SUM(b.closing_balance * {{ fx_rate('fx', 'b.FUNCTIONAL_CURRENCY_CODE') }})   AS closing_balance_reporting
    FROM {{ current_keys('fact_gl_period_balance') }} AS b
    {{ fx_join('fx', 'b.FUNCTIONAL_CURRENCY_CODE', 'b.PERIOD_END_DATE', 'Closing') }}
    WHERE
        b.scenario = 'Actual'
        AND b.intercompany_legal_entity_id IS NOT NULL
    GROUP BY
        b.legal_entity_id,
        b.intercompany_legal_entity_id,
        b.fiscal_year,
        b.fiscal_period
),

paired AS (
    SELECT
        COALESCE(s.legal_entity_id, m.intercompany_legal_entity_id)       AS legal_entity_id,
        COALESCE(s.intercompany_legal_entity_id, m.legal_entity_id)       AS partner_legal_entity_id,
        COALESCE(s.fiscal_year, m.fiscal_year)                            AS fiscal_year,
        COALESCE(s.fiscal_period, m.fiscal_period)                        AS fiscal_period,
        COALESCE(s.period_end_date, m.period_end_date)                    AS period_end_date,
        s.functional_currency_code,
        s.closing_balance,
        s.closing_balance_reporting,
        m.functional_currency_code                                        AS partner_functional_currency_code,
        m.closing_balance                                                 AS partner_closing_balance,
        m.closing_balance_reporting                                       AS partner_closing_balance_reporting
    FROM sides AS s
    FULL OUTER JOIN sides AS m
        ON
            m.legal_entity_id = s.intercompany_legal_entity_id
            AND m.intercompany_legal_entity_id = s.legal_entity_id
            AND m.fiscal_year = s.fiscal_year
            AND m.fiscal_period = s.fiscal_period
)

SELECT
    p.legal_entity_id,
    p.partner_legal_entity_id,
    p.fiscal_year,
    p.fiscal_period,
    p.period_end_date,
    p.functional_currency_code,
    p.closing_balance,
    p.partner_functional_currency_code,
    p.partner_closing_balance,
    {{ reporting_currency() }}                                                    AS reporting_currency_code,
    p.closing_balance_reporting,
    p.partner_closing_balance_reporting,
    COALESCE(p.closing_balance_reporting, 0) + COALESCE(p.partner_closing_balance_reporting, 0) AS difference_reporting,
    p.closing_balance IS NOT NULL AND p.partner_closing_balance IS NOT NULL
    AND ABS(COALESCE(p.closing_balance_reporting, 0) + COALESCE(p.partner_closing_balance_reporting, 0))
    <= {{ var('intercompany_tolerance', 1) }}                             AS is_matched,
    p.partner_closing_balance IS NULL                                             AS is_missing_on_partner
FROM paired AS p
