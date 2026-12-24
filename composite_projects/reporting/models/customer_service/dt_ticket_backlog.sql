-- From sql_scripts/30_MODELS_DB/CUSTOMER_SERVICE/V033__dynamic_tables_wave1/V01373__DT_TICKET_BACKLOG.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('customer_service' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='30 minutes',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    f.support_ticket_key,
    f.ticket_id,
    f.customer_key,
    f.assigned_agent_key,
    f.category_key,
    f.created_date_key,
    d.full_date                          AS open_date,
    f.status,
    f.priority,
    f.channel,
    f.is_escalated,
    f.csat_score,
    DATEDIFF('day', d.full_date, CURRENT_DATE()) AS days_open
FROM {{ current_keys('fact_support_ticket') }} AS f
INNER JOIN {{ source('pub_reference_data', 'dim_date') }} AS d
    ON f.created_date_key = d.date_key
WHERE f.status NOT IN ('Closed', 'Resolved')
