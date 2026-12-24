{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('subscriptions' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    CAST(DATE_TRUNC('MONTH', F.USAGE_DATE) AS DATE) AS MONTH_START_DATE,
    F.METRIC_NAME,
    F.CURRENCY                                      AS CURRENCY_CODE,
    COUNT(DISTINCT F.SUBSCRIPTION_KEY)              AS SUBSCRIPTION_COUNT,
    SUM(F.USAGE_QUANTITY)                           AS USAGE_QUANTITY,
    SUM(F.USAGE_AMOUNT)                             AS USAGE_AMOUNT
FROM {{ current_keys('fact_usage_record') }} AS F
GROUP BY 1, 2, 3
