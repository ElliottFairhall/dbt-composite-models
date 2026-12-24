{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('marketing' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    CAST(DATE_TRUNC('MONTH', F.PERFORMANCE_DATE) AS DATE) AS MONTH_START_DATE,
    F.ORGANIC_CHANNEL_TYPE,
    F.PLATFORM,
    SUM(F.IMPRESSIONS) AS IMPRESSIONS,
    SUM(F.CLICKS) AS CLICKS,
    SUM(F.ENGAGEMENTS) AS ENGAGEMENTS
FROM {{ current_keys('fact_organic_performance') }} AS F
GROUP BY 1, 2, 3
