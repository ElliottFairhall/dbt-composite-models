-- From sql_scripts/30_MODELS_DB/CUSTOMER_SERVICE/V033__dynamic_tables_wave1/V01371__DT_TICKET_METRICS_DAILY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('customer_service' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    d.full_date                                     AS report_date,
    f.created_date_key,
    f.channel,
    f.priority,
    COUNT(DISTINCT f.support_ticket_key)            AS tickets_created,
    SUM(f.is_solved::INT)                           AS tickets_solved,
    SUM(f.is_closed::INT)                           AS tickets_closed,
    SUM(f.is_escalated::INT)                        AS tickets_escalated,
    AVG(f.time_to_first_response_minutes)           AS avg_first_response_minutes,
    AVG(f.time_to_resolution_hours)                 AS avg_resolution_hours,
    AVG(f.csat_score)                               AS avg_csat_score,
    SUM(f.first_response_sla_breached::INT)         AS sla_breaches_first_response,
    SUM(f.resolution_sla_breached::INT)             AS sla_breaches_resolution,
    SUM(f.reopen_count)                             AS total_reopens
FROM {{ current_keys('fact_support_ticket') }} AS f
INNER JOIN {{ source('pub_reference_data', 'dim_date') }} AS d
    ON f.created_date_key = d.date_key
GROUP BY
    d.full_date,
    f.created_date_key,
    f.channel,
    f.priority
