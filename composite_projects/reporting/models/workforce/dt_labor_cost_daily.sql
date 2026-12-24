-- From sql_scripts/30_MODELS_DB/WORKFORCE/V033__dynamic_tables_wave1/V01380__DT_LABOR_COST_DAILY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('reference_data' in var('domains') and 'workforce' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='30 minutes',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

-- A day's labour by place: hours, overtime and wage cost, with the cost of an hour worked. A shift at a
-- place we do not know is still money paid.
SELECT
    d.date_key,
    d.full_date,
    COALESCE(l.location_key, f.location_key)                AS location_key,
    COALESCE(l.location_name, 'Unknown location')           AS location_name,
    l.location_type,
    COUNT(f.shift_labor_key)    AS shift_count,
    ZEROIFNULL(SUM(f.hours_scheduled))      AS total_hours_scheduled,
    ZEROIFNULL(SUM(f.hours_worked))         AS total_hours_worked,
    ZEROIFNULL(SUM(f.overtime_hours))       AS total_hours_overtime,
    ZEROIFNULL(SUM(f.wage_cost))            AS total_labor_cost,
    SUM(f.wage_cost) / NULLIF(SUM(f.hours_worked), 0)       AS labor_cost_per_hour_worked
FROM {{ current_keys('fact_shift_labor') }} AS f
INNER JOIN {{ source('pub_reference_data', 'dim_date') }} AS d
    ON f.date_key = d.date_key
LEFT JOIN {{ as_now('dim_location', 'location_key') }} AS l
    ON
        f.location_key = l.version_key
        AND l.is_current = TRUE
GROUP BY
    d.date_key,
    d.full_date,
    COALESCE(l.location_key, f.location_key),
    COALESCE(l.location_name, 'Unknown location'),
    l.location_type
