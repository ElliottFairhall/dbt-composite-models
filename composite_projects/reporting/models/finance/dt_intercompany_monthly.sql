{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('finance' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    CAST(DATE_TRUNC('MONTH', F.TRANSACTION_DATE) AS DATE) AS MONTH_START_DATE,
    D0.LEGAL_ENTITY_NAME,
    D1.CURRENCY_CODE,
    SUM(F.INTERCOMPANY_AMOUNT) AS INTERCOMPANY_AMOUNT,
    SUM(CASE WHEN F.IS_ELIMINATED THEN 0 ELSE F.INTERCOMPANY_AMOUNT END) AS NOT_ELIMINATED_AMOUNT
FROM {{ current_keys('fact_intercompany') }} AS F
LEFT JOIN {{ as_now('dim_legal_entity', 'legal_entity_key') }} AS D0
    ON F.FROM_LEGAL_ENTITY_KEY = D0.VERSION_KEY
LEFT JOIN {{ as_now('dim_currency', 'currency_key') }} AS D1
    ON F.CURRENCY_KEY = D1.VERSION_KEY
GROUP BY 1, 2, 3
