-- From sql_scripts/30_MODELS_DB/CUSTOMER_SERVICE/V033__dynamic_tables_wave1/V01372__DT_AGENT_PERFORMANCE.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('customer_service' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    a.agent_key,
    a.agent_name,
    a.team_name,
    a.agent_tier,
    COUNT(f.support_ticket_key)          AS total_tickets,
    SUM(f.is_solved::INT)              AS resolved_tickets,
    SUM(f.is_escalated::INT)             AS escalated_tickets,
    AVG(f.total_handle_time_minutes)           AS avg_handle_time_minutes,
    AVG(f.time_to_first_response_minutes)          AS avg_first_response_minutes,
    AVG(f.csat_score)                    AS avg_csat_score,
    SUM(f.is_solved::INT)::FLOAT
    / NULLIF(COUNT(f.support_ticket_key), 0) AS resolution_rate,
    SUM(f.is_escalated::INT)::FLOAT
    / NULLIF(COUNT(f.support_ticket_key), 0) AS escalation_rate
FROM {{ current_keys('fact_support_ticket') }} AS f
INNER JOIN {{ as_now('dim_agent', 'agent_key') }} AS a
    ON
        f.assigned_agent_key = a.version_key
        AND a.is_current = TRUE
        AND a.agent_key <> '-1'  -- unassigned tickets are no agent's
GROUP BY
    a.agent_key,
    a.agent_name,
    a.team_name,
    a.agent_tier
