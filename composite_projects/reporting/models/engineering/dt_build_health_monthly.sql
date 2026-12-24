{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('engineering' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    CAST(DATE_TRUNC('MONTH', F.RUN_STARTED_AT) AS DATE) AS MONTH_START_DATE,
    D0.REPO_NAME,
    COUNT(*) AS RUN_COUNT,
    SUM(CASE WHEN LOWER(F.BUILD_RESULT) = 'failed' THEN 1 ELSE 0 END) AS FAILED_RUN_COUNT,
    SUM(F.FAILED_TEST_COUNT) AS FAILED_TEST_COUNT
FROM {{ current_keys('fact_build_run') }} AS F
LEFT JOIN {{ pub('dim_repository') }} AS D0
    ON F.REPO_KEY = D0.REPO_KEY
GROUP BY 1, 2
