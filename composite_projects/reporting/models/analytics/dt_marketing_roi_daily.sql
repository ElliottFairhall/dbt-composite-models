-- From sql_scripts/40_ANALYTICS_DB/V033__dynamic_tables_wave1/V00702__DT_MARKETING_ROI_DAILY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('marketing' in var('domains') and 'orders' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH DAILY_SPEND AS (
    SELECT
        F.PERFORMANCE_DATE AS REPORT_DATE,
        SUM(F.SPEND_AMOUNT * {{ fx_rate('FX', "COALESCE(F.CURRENCY_CODE, " ~ reporting_currency() ~ ")") }}) AS TOTAL_SPEND,
        SUM(F.REVENUE_AMOUNT * {{ fx_rate('FX', "COALESCE(F.CURRENCY_CODE, " ~ reporting_currency() ~ ")") }}) AS ATTRIBUTED_REVENUE,
        SUM(F.CONVERSIONS) AS TOTAL_CONVERSIONS
    FROM {{ current_keys('fact_ad_performance_daily__marketing') }} AS F
    {{ fx_join('FX', "COALESCE(F.CURRENCY_CODE, " ~ reporting_currency() ~ ")", 'F.PERFORMANCE_DATE', 'Average') }}
    GROUP BY 1
),

DAILY_NEW_CUSTOMERS AS (
    SELECT
        TO_DATE(ORDER_TIMESTAMP) AS REPORT_DATE,
        COUNT(DISTINCT CUSTOMER_KEY) AS NEW_CUSTOMERS
    FROM {{ not_cancelled(current_keys('fact_order')) }}
    WHERE
        IS_FIRST_ORDER = TRUE
        AND CUSTOMER_KEY <> '-1'  -- an unknown customer is not a new one
    GROUP BY 1
)

SELECT
    COALESCE(S.REPORT_DATE, C.REPORT_DATE) AS REPORT_DATE,

    ZEROIFNULL(S.TOTAL_SPEND) AS TOTAL_SPEND,
    ZEROIFNULL(S.ATTRIBUTED_REVENUE) AS ATTRIBUTED_REVENUE,

    ZEROIFNULL(C.NEW_CUSTOMERS) AS NEW_CUSTOMERS,
    ZEROIFNULL(S.TOTAL_CONVERSIONS) AS TOTAL_CONVERSIONS,

    DIV0(S.TOTAL_SPEND, C.NEW_CUSTOMERS) AS CAC,
    DIV0(S.ATTRIBUTED_REVENUE, S.TOTAL_SPEND) AS ROAS,
    DIV0(S.TOTAL_SPEND, S.TOTAL_CONVERSIONS) AS CPA

FROM DAILY_SPEND AS S
FULL OUTER JOIN DAILY_NEW_CUSTOMERS AS C ON S.REPORT_DATE = C.REPORT_DATE
