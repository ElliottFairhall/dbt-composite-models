-- From sql_scripts/40_ANALYTICS_DB/V033__dynamic_tables_wave1/V01281__DT_SUPPORT_METRICS_DAILY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('customer_service' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    TO_DATE(CREATED_TIMESTAMP)                                              AS REPORT_DATE,

    COUNT(SUPPORT_TICKET_KEY)                                               AS TICKETS_CREATED,
    COUNT_IF(IS_OPEN = TRUE)                                             AS TICKETS_OPEN,
    COUNT_IF(IS_SOLVED = TRUE)                                             AS TICKETS_SOLVED,
    COUNT_IF(IS_CLOSED = TRUE)                                             AS TICKETS_CLOSED,
    COUNT_IF(IS_PENDING = TRUE)                                             AS TICKETS_PENDING,

    COUNT_IF(PRIORITY = 'Urgent')                                           AS URGENT_TICKETS,
    COUNT_IF(PRIORITY = 'High')                                             AS HIGH_PRIORITY_TICKETS,
    COUNT_IF(PRIORITY = 'Medium')                                           AS MEDIUM_PRIORITY_TICKETS,
    COUNT_IF(PRIORITY = 'Low')                                              AS LOW_PRIORITY_TICKETS,

    COUNT_IF(IS_FIRST_TICKET = TRUE)                                        AS NEW_CUSTOMERS_CONTACTING,
    COUNT_IF(IS_ESCALATED = TRUE)                                        AS TICKETS_ESCALATED,
    COUNT_IF(IS_REOPENED = TRUE)                                        AS TICKETS_REOPENED,
    COUNT_IF(IS_MERGED = TRUE)                                        AS TICKETS_MERGED,

    AVG(TIME_TO_FIRST_RESPONSE_MINUTES)                                     AS AVG_FIRST_RESPONSE_MINUTES,
    AVG(CASE WHEN IS_SOLVED THEN TIME_TO_RESOLUTION_HOURS END)              AS AVG_RESOLUTION_HOURS,
    MEDIAN(CASE WHEN IS_SOLVED THEN TIME_TO_RESOLUTION_HOURS END)           AS MEDIAN_RESOLUTION_HOURS,
    AVG(CASE WHEN IS_SOLVED THEN TOTAL_HANDLE_TIME_MINUTES END)             AS AVG_HANDLE_TIME_MINUTES,

    COUNT_IF(FIRST_RESPONSE_SLA_BREACHED = TRUE)                            AS FIRST_RESPONSE_SLA_BREACHES,
    COUNT_IF(RESOLUTION_SLA_BREACHED = TRUE)                            AS RESOLUTION_SLA_BREACHES,
    DIV0(
        COUNT_IF(
            FIRST_RESPONSE_SLA_BREACHED = FALSE
            AND FIRST_RESPONSE_TIMESTAMP IS NOT NULL
        ),
        COUNT_IF(FIRST_RESPONSE_TIMESTAMP IS NOT NULL)
    )                                                                       AS FIRST_RESPONSE_SLA_COMPLIANCE_RATE,
    DIV0(
        COUNT_IF(RESOLUTION_SLA_BREACHED = FALSE AND IS_SOLVED = TRUE),
        COUNT_IF(IS_SOLVED = TRUE)
    )                                                                       AS RESOLUTION_SLA_COMPLIANCE_RATE,

    COUNT_IF(CSAT_SCORE IS NOT NULL)                                        AS CSAT_RESPONSES,
    AVG(CSAT_SCORE)                                                         AS AVG_CSAT_SCORE,
    COUNT_IF(CSAT_SCORE >= 4)                                               AS CSAT_POSITIVE_COUNT,
    COUNT_IF(CSAT_SCORE <= 2)                                               AS CSAT_NEGATIVE_COUNT,
    DIV0(
        COUNT_IF(CSAT_SCORE IS NOT NULL),
        COUNT(SUPPORT_TICKET_KEY)
    )                                         AS CSAT_RESPONSE_RATE,

    DIV0(
        COUNT_IF(IS_ESCALATED = TRUE),
        COUNT(SUPPORT_TICKET_KEY)
    )                                         AS ESCALATION_RATE,
    DIV0(
        COUNT_IF(IS_REOPENED = TRUE),
        COUNT(SUPPORT_TICKET_KEY)
    )                                         AS REOPEN_RATE,
    AVG(REOPEN_COUNT)                                                       AS AVG_REOPEN_COUNT,
    AVG(AGENT_TOUCH_COUNT)                                                  AS AVG_AGENT_TOUCHES

FROM {{ current_keys('fact_support_ticket') }}
GROUP BY 1
