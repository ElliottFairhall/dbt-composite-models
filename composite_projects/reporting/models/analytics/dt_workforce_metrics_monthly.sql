-- From sql_scripts/40_ANALYTICS_DB/V033__dynamic_tables_wave1/V00705__DT_WORKFORCE_METRICS_MONTHLY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('reference_data' in var('domains') and 'workforce' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH MONTH_END_DATES AS (
    SELECT DISTINCT LAST_DAY(FULL_DATE, 'MONTH') AS REPORT_MONTH
    FROM {{ source('pub_reference_data', 'dim_date') }}
    WHERE FULL_DATE BETWEEN DATEADD('year', -2, CURRENT_DATE()) AND CURRENT_DATE()
),

-- From hire and leaving dates: a record's versions start when first loaded, not when it was true.
MONTHLY_HEADCOUNT AS (
    SELECT
        M.REPORT_MONTH,
        COUNT(DISTINCT E.EMPLOYEE_KEY) AS HEADCOUNT
    FROM MONTH_END_DATES AS M
    INNER JOIN {{ current_keys('dim_employee') }} AS E
        -- the current month is counted as of today
        ON
            E.HIRE_DATE <= LEAST(M.REPORT_MONTH, CURRENT_DATE())
            AND (E.TERMINATION_DATE IS NULL OR E.TERMINATION_DATE > LEAST(M.REPORT_MONTH, CURRENT_DATE()))
    WHERE E.IS_CURRENT = TRUE
    GROUP BY 1
),

MONTHLY_TERMINATIONS AS (
    SELECT
        DATE_TRUNC('MONTH', TERMINATION_DATE) AS REPORT_MONTH,
        COUNT(DISTINCT EMPLOYEE_KEY) AS TERMINATIONS
    FROM {{ current_keys('dim_employee') }}
    WHERE
        TERMINATION_DATE IS NOT NULL
        AND IS_CURRENT = TRUE
    GROUP BY 1
),

MONTHLY_PAYROLL AS (
    SELECT
        DATE_TRUNC('MONTH', PAY_PERIOD_END_DATE) AS REPORT_MONTH,
        SUM(GROSS_PAY) AS TOTAL_GROSS_PAY,
        SUM(TOTAL_TAXES) AS TOTAL_TAXES,
        SUM(BENEFITS_DEDUCTION) AS TOTAL_BENEFITS
    FROM {{ current_keys('fact_payroll_summary') }}
    GROUP BY 1
)

SELECT
    H.REPORT_MONTH,

    ZEROIFNULL(H.HEADCOUNT) AS HEADCOUNT,
    ZEROIFNULL(T.TERMINATIONS) AS TERMINATIONS,
    DIV0(ZEROIFNULL(T.TERMINATIONS), ZEROIFNULL(H.HEADCOUNT)) AS TURNOVER_RATE,

    ZEROIFNULL(P.TOTAL_GROSS_PAY) AS TOTAL_GROSS_PAY,
    ZEROIFNULL(P.TOTAL_TAXES) AS TOTAL_TAXES,
    ZEROIFNULL(P.TOTAL_BENEFITS) AS TOTAL_BENEFITS,
    (ZEROIFNULL(P.TOTAL_GROSS_PAY) + ZEROIFNULL(P.TOTAL_TAXES) + ZEROIFNULL(P.TOTAL_BENEFITS)) AS TOTAL_LABOR_COST,

    DIV0(
        (ZEROIFNULL(P.TOTAL_GROSS_PAY) + ZEROIFNULL(P.TOTAL_TAXES) + ZEROIFNULL(P.TOTAL_BENEFITS)),
        ZEROIFNULL(H.HEADCOUNT)
    ) AS COST_PER_EMPLOYEE

FROM MONTHLY_HEADCOUNT AS H
LEFT JOIN MONTHLY_TERMINATIONS AS T ON H.REPORT_MONTH = T.REPORT_MONTH
LEFT JOIN MONTHLY_PAYROLL AS P ON H.REPORT_MONTH = P.REPORT_MONTH
