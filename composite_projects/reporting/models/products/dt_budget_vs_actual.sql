-- From sql_scripts/30_MODELS_DB/PRODUCTS/V033__dynamic_tables_wave1/V01389__DT_BUDGET_VS_ACTUAL.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('products' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='4 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    d.year,
    d.quarter_number,
    d.month_number,
    d.month_name,
    l.location_key,
    l.location_name,
    l.region,
    f.category                                                                    AS budget_category,
    COUNT(f.budget_daily_key)                                                     AS reporting_days,
    SUM(f.target_revenue)                                                         AS total_target_revenue,
    SUM(f.target_cost)                                                            AS total_target_cost,
    SUM(f.target_margin)                                                          AS total_target_margin,
    AVG(f.target_revenue)                                                         AS avg_daily_target_revenue,
    AVG(f.target_cost)                                                            AS avg_daily_target_cost,
    CASE
        WHEN SUM(f.target_revenue) > 0
            THEN SUM(f.target_cost) / SUM(f.target_revenue)
    END                                                                           AS planned_cost_pct,
    CASE
        WHEN SUM(f.target_revenue) > 0
            THEN SUM(f.target_margin) / SUM(f.target_revenue)
    END                                                                           AS planned_margin_pct
FROM {{ current_keys('fact_budget_daily') }} AS f
INNER JOIN {{ source('pub_reference_data', 'dim_date') }} AS d
    ON f.date_key = d.date_key
INNER JOIN {{ as_now('dim_location', 'location_key') }} AS l
    ON
        f.location_key = l.version_key
        AND l.is_current = TRUE
GROUP BY
    d.year,
    d.quarter_number,
    d.month_number,
    d.month_name,
    l.location_key,
    l.location_name,
    l.region,
    f.category
