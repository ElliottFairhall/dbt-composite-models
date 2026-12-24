-- From sql_scripts/30_MODELS_DB/WORKFORCE/V033__dynamic_tables_wave1/V00719__DT_EMPLOYEE_ENGAGEMENT_QUARTERLY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('reference_data' in var('domains') and 'workforce' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 day',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

-- Survey results by quarter: people who answered (once each, however many times they answered) and the
-- average over every answer, with the answers counted so quarters can be added up.
WITH QUARTERLY_SURVEYS AS (
    SELECT
        DATE_TRUNC('QUARTER', D.FULL_DATE) AS REPORT_QUARTER,
        FE.SURVEY_KEY,
        COUNT(DISTINCT FE.EMPLOYEE_KEY) AS RESPONDENTS,
        COUNT(*) AS RESPONSE_COUNT,
        AVG(FE.SENTIMENT_SCORE) AS AVG_SENTIMENT,
        AVG(FE.RESPONSE_VALUE_NUMERIC) AS AVG_RESPONSE_VALUE
    FROM {{ current_keys('fact_employee_sentiment') }} AS FE
    INNER JOIN {{ source('pub_reference_data', 'dim_date') }} AS D
        ON FE.DATE_KEY = D.DATE_KEY
    GROUP BY 1, 2
)

SELECT
    Q.REPORT_QUARTER,
    COALESCE(S.SURVEY_NAME, 'Unknown survey') AS SURVEY_NAME,
    Q.RESPONDENTS,
    Q.RESPONSE_COUNT,
    Q.AVG_SENTIMENT,
    Q.AVG_RESPONSE_VALUE
FROM QUARTERLY_SURVEYS AS Q
LEFT JOIN {{ source('pub_workforce', 'dim_survey') }} AS S ON Q.SURVEY_KEY = S.SURVEY_KEY
