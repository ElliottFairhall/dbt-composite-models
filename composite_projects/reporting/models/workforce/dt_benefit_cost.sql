{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('workforce' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    D0.CURRENCY_CODE,
    F.BENEFIT_TYPE,
    SUM(CASE WHEN F.ENDED_DATE IS NULL THEN 1 ELSE 0 END) AS MEMBER_COUNT,
    SUM(CASE WHEN F.ENDED_DATE IS NULL THEN F.EMPLOYEE_CONTRIBUTION END) AS EMPLOYEE_CONTRIBUTION,
    SUM(CASE WHEN F.ENDED_DATE IS NULL THEN F.EMPLOYER_CONTRIBUTION END) AS EMPLOYER_CONTRIBUTION
FROM {{ current_keys('fact_benefit_enrolment') }} AS F
LEFT JOIN {{ as_now('dim_currency', 'currency_key') }} AS D0
    ON F.CURRENCY_KEY = D0.VERSION_KEY
GROUP BY 1, 2
