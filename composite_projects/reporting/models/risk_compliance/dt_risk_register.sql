{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('risk_compliance' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH LATEST AS (
    SELECT
        RISK_KEY,
        TEST_RESULT,
        TEST_DATE
    FROM {{ current_keys('fact_control_test') }} AS T
    QUALIFY ROW_NUMBER() OVER (PARTITION BY RISK_KEY ORDER BY TEST_DATE DESC) = 1
)

SELECT
    R.RISK_ID,
    R.RISK_TITLE,
    R.RISK_CATEGORY,
    R.LIKELIHOOD_SCORE,
    R.IMPACT_SCORE,
    R.RESIDUAL_SCORE,
    R.RISK_STATUS,
    R.NEXT_REVIEW_DATE,
    L.TEST_DATE   AS LAST_TEST_DATE,
    L.TEST_RESULT AS LAST_TEST_RESULT
FROM {{ pub('dim_risk') }} AS R
LEFT JOIN LATEST AS L
    ON R.RISK_KEY = L.RISK_KEY
WHERE R.IS_CURRENT AND R.RISK_KEY <> '-1' AND NOT R.IS_DELETED
