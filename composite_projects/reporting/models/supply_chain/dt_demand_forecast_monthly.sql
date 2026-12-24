{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('supply_chain' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    CAST(DATE_TRUNC('MONTH', F.PERIOD_START_DATE) AS DATE) AS MONTH_START_DATE,
    D0.PRODUCT_NAME,
    F.FORECAST_VERSION,
    SUM(F.FORECAST_QUANTITY) AS FORECAST_QUANTITY
FROM {{ current_keys('fact_demand_forecast') }} AS F
LEFT JOIN {{ as_now('dim_product', 'product_key') }} AS D0
    ON F.PRODUCT_KEY = D0.VERSION_KEY
GROUP BY 1, 2, 3
