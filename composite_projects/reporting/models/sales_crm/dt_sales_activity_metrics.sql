-- From sql_scripts/30_MODELS_DB/SALES_CRM/V033__dynamic_tables_wave1/V00718__DT_SALES_ACTIVITY_METRICS.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('reference_data' in var('domains') and 'sales_crm' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

-- A rep is listed for a week with activities, with won deals, or both. A deal is won in the week it
-- closed, not the week it was expected to, and its amount is in the reporting currency at the
-- average rate of that day.
WITH WEEKLY_ACTIVITY AS (
    SELECT
        DATE_TRUNC('WEEK', ACTIVITY_TIMESTAMP) AS REPORT_WEEK,
        OWNER_KEY AS EMPLOYEE_KEY,
        COUNT(CASE WHEN ACTIVITY_TYPE = 'Call' THEN 1 END) AS CALL_COUNT,
        COUNT(CASE WHEN ACTIVITY_TYPE = 'Email' THEN 1 END) AS EMAIL_COUNT,
        COUNT(CASE WHEN ACTIVITY_TYPE = 'Meeting' THEN 1 END) AS MEETING_COUNT,
        COUNT(*) AS TOTAL_ACTIVITIES
    FROM {{ keyed_today(current_keys('fact_sales_activity'), 'owner_key', 'dim_employee', 'employee_key') }}
    GROUP BY 1, 2
),

WON_DEALS AS (
    SELECT
        DATE_TRUNC('WEEK', COALESCE(O.CLOSED_DATE, O.CLOSE_DATE)) AS REPORT_WEEK,
        O.OWNER_KEY AS EMPLOYEE_KEY,
        COUNT(*) AS WON_DEAL_COUNT,
        SUM(O.AMOUNT * {{ fx_rate('FX', "COALESCE(O.CURRENCY_CODE, " ~ reporting_currency() ~ ")") }}) AS WON_REVENUE
    FROM {{ keyed_today(current_keys('dim_opportunity'), 'owner_key', 'dim_employee', 'employee_key') }} AS O
    {{ fx_join('FX', "COALESCE(O.CURRENCY_CODE, " ~ reporting_currency() ~ ")", 'COALESCE(O.CLOSED_DATE, O.CLOSE_DATE)', 'Average') }}
    WHERE
        O.IS_WON = TRUE
        AND O.IS_CURRENT = TRUE
    GROUP BY 1, 2
),

KEYS AS (
    SELECT
        REPORT_WEEK,
        EMPLOYEE_KEY
    FROM WEEKLY_ACTIVITY
    UNION DISTINCT
    SELECT
        REPORT_WEEK,
        EMPLOYEE_KEY
    FROM WON_DEALS
)

SELECT
    K.REPORT_WEEK,
    COALESCE(E.FULL_NAME, 'Unassigned') AS REP_NAME,
    E.DEPARTMENT,
    ZEROIFNULL(A.CALL_COUNT) AS CALL_COUNT,
    ZEROIFNULL(A.EMAIL_COUNT) AS EMAIL_COUNT,
    ZEROIFNULL(A.MEETING_COUNT) AS MEETING_COUNT,
    ZEROIFNULL(A.TOTAL_ACTIVITIES) AS TOTAL_ACTIVITIES,
    ZEROIFNULL(W.WON_DEAL_COUNT) AS WON_DEAL_COUNT,
    ZEROIFNULL(W.WON_REVENUE) AS WON_REVENUE,
    ZEROIFNULL(A.TOTAL_ACTIVITIES) / NULLIF(W.WON_DEAL_COUNT, 0) AS ACTIVITIES_PER_WON_DEAL
FROM KEYS AS K
LEFT JOIN WEEKLY_ACTIVITY AS A ON A.REPORT_WEEK = K.REPORT_WEEK AND A.EMPLOYEE_KEY = K.EMPLOYEE_KEY
LEFT JOIN WON_DEALS AS W ON W.REPORT_WEEK = K.REPORT_WEEK AND W.EMPLOYEE_KEY = K.EMPLOYEE_KEY
LEFT JOIN {{ current_keys('dim_employee') }} AS E ON K.EMPLOYEE_KEY = E.EMPLOYEE_KEY
