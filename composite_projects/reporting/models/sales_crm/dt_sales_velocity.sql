-- From sql_scripts/30_MODELS_DB/SALES_CRM/V033__dynamic_tables_wave1/V01385__DT_SALES_VELOCITY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('reference_data' in var('domains') and 'sales_crm' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    d.year,
    d.month_number,
    d.month_name,
    COALESCE(s_from.stage_name, '(new)')            AS from_stage,
    COALESCE(s_to.stage_name, 'Unknown stage')      AS to_stage,
    COUNT(f.stage_change_key)    AS transition_count,
    AVG(f.days_in_previous_stage)         AS avg_days_in_stage,
    MIN(f.days_in_previous_stage)         AS min_days_in_stage,
    MAX(f.days_in_previous_stage)         AS max_days_in_stage
FROM {{ current_keys('fact_opportunity_stage_change') }} AS f
INNER JOIN {{ source('pub_reference_data', 'dim_date') }} AS d
    ON f.change_date_key = d.date_key
-- the first move of an opportunity has no stage before it, and is still a move
LEFT JOIN {{ source('pub_sales_crm', 'dim_opportunity_stage') }} AS s_from
    ON f.from_stage_key = s_from.opportunity_stage_key
LEFT JOIN {{ source('pub_sales_crm', 'dim_opportunity_stage') }} AS s_to
    ON f.to_stage_key = s_to.opportunity_stage_key
GROUP BY
    d.year,
    d.month_number,
    d.month_name,
    COALESCE(s_from.stage_name, '(new)'),
    COALESCE(s_to.stage_name, 'Unknown stage')
