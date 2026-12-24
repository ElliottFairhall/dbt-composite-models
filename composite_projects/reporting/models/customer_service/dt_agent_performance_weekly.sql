-- From sql_scripts/30_MODELS_DB/CUSTOMER_SERVICE/V033__dynamic_tables_wave1/V00710__DT_AGENT_PERFORMANCE_WEEKLY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('customer_service' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH WEEKLY_TICKETS AS (
    SELECT
        DATE_TRUNC('WEEK', CREATED_TIMESTAMP) AS REPORT_WEEK,
        ASSIGNED_AGENT_KEY,
        COUNT(DISTINCT SUPPORT_TICKET_KEY) AS TICKETS_ASSIGNED,
        COUNT(CASE WHEN IS_SOLVED = TRUE THEN 1 END) AS TICKETS_SOLVED,
        AVG(TIME_TO_FIRST_RESPONSE_MINUTES) AS AVG_FIRST_RESPONSE_MINUTES,
        AVG(TIME_TO_RESOLUTION_HOURS) AS AVG_RESOLUTION_HOURS,
        AVG(CSAT_SCORE) AS AVG_CSAT_SCORE,
        SUM(CASE WHEN FIRST_RESPONSE_SLA_BREACHED = TRUE THEN 1 ELSE 0 END) AS SLA_BREACHES
    FROM {{ current_keys('fact_support_ticket') }}
    WHERE ASSIGNED_AGENT_KEY <> '-1'  -- unassigned
    GROUP BY 1, 2
)

SELECT
    T.REPORT_WEEK,
    A.AGENT_NAME,
    A.TEAM_NAME,
    T.TICKETS_ASSIGNED,
    T.TICKETS_SOLVED,
    DIV0(T.TICKETS_SOLVED, T.TICKETS_ASSIGNED) AS RESOLUTION_RATE,
    T.AVG_FIRST_RESPONSE_MINUTES,
    T.AVG_RESOLUTION_HOURS,
    T.AVG_CSAT_SCORE,
    T.SLA_BREACHES
FROM WEEKLY_TICKETS AS T
INNER JOIN {{ current_keys('dim_agent') }} AS A ON T.ASSIGNED_AGENT_KEY = A.AGENT_KEY
