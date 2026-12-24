{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('sales_crm' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    D0.TERRITORY_NAME,
    D1.CURRENCY_CODE,
    F.PERIOD_START_DATE,
    F.SUBMITTED_DATE,
    F.FORECAST_CATEGORY,
    SUM(F.FORECAST_AMOUNT) AS FORECAST_AMOUNT
FROM {{ current_keys('fact_forecast_submission') }} AS F
LEFT JOIN {{ as_now('dim_territory', 'territory_key') }} AS D0
    ON F.TERRITORY_KEY = D0.VERSION_KEY
LEFT JOIN {{ as_now('dim_currency', 'currency_key') }} AS D1
    ON F.CURRENCY_KEY = D1.VERSION_KEY
GROUP BY 1, 2, 3, 4, 5
