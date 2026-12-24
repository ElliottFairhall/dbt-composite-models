-- From sql_scripts/30_MODELS_DB/WORKFORCE/V033__dynamic_tables_wave1/V01382__DT_EMPLOYEE_PERFORMANCE.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('reference_data' in var('domains') and 'workforce' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='4 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

-- Every review of every person, so ratings can be followed over time. The latest review of each person
-- is flagged, and each review shows the rating before it and the change.
WITH REVIEWS AS (
    SELECT
        F.PERFORMANCE_REVIEW_KEY,
        F.EMPLOYEE_KEY,
        E.FIRST_NAME,
        E.LAST_NAME,
        E.DEPARTMENT,
        F.REVIEW_DATE_KEY,
        D.FULL_DATE            AS REVIEW_DATE,
        F.OVERALL_RATING,
        F.GOAL_COMPLETION_PCT,
        F.COMPETENCY_RATING,
        F.REVIEW_TYPE
    FROM {{ current_keys('fact_performance_review') }} AS F
    INNER JOIN {{ source('pub_reference_data', 'dim_date') }} AS D
        ON F.REVIEW_DATE_KEY = D.DATE_KEY
    LEFT JOIN {{ as_now('dim_employee', 'employee_key') }} AS E
        ON
            F.EMPLOYEE_KEY = E.VERSION_KEY
            AND E.IS_CURRENT = TRUE
)

SELECT
    R.*,
    LAG(R.OVERALL_RATING) OVER (
        PARTITION BY R.EMPLOYEE_KEY ORDER BY R.REVIEW_DATE_KEY, R.PERFORMANCE_REVIEW_KEY
    ) AS PREVIOUS_OVERALL_RATING,
    R.OVERALL_RATING - LAG(R.OVERALL_RATING) OVER (
        PARTITION BY R.EMPLOYEE_KEY ORDER BY R.REVIEW_DATE_KEY, R.PERFORMANCE_REVIEW_KEY
    ) AS RATING_CHANGE,
    ROW_NUMBER() OVER (
        PARTITION BY R.EMPLOYEE_KEY ORDER BY R.REVIEW_DATE_KEY DESC, R.PERFORMANCE_REVIEW_KEY ASC
    ) = 1 AS IS_LATEST_REVIEW
FROM REVIEWS AS R
