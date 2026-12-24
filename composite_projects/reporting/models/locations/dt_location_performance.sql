-- From sql_scripts/30_MODELS_DB/LOCATIONS/V033__dynamic_tables_wave1/V01390__DT_LOCATION_PERFORMANCE.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('locations' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    l.location_key,
    l.location_name,
    l.region,
    l.location_type,
    d.year,
    d.month_number,
    d.month_name,
    d.quarter_number,
    f.target_type,
    f.target_subtype,
    f.target_currency_code,
    COUNT(f.location_target_key)        AS target_record_count,
    SUM(f.target_value)                 AS total_target_value,
    AVG(f.target_value)                 AS avg_target_value,
    MIN(f.target_value)                 AS min_target_value,
    MAX(f.target_value)                 AS max_target_value,
    MIN(f.threshold_lower)              AS threshold_lower,
    MAX(f.threshold_upper)              AS threshold_upper,
    MIN(f.effective_start_date)         AS earliest_effective_date,
    MAX(COALESCE(f.effective_end_date, '9999-12-31'))   AS latest_effective_date
FROM {{ current_keys('fact_location_target') }} AS f
INNER JOIN {{ as_now('dim_location', 'location_key') }} AS l
    ON
        f.location_key = l.version_key
        AND l.is_current = TRUE
INNER JOIN {{ source('pub_reference_data', 'dim_date') }} AS d
    ON f.date_key = d.date_key
GROUP BY
    l.location_key,
    l.location_name,
    l.region,
    l.location_type,
    d.year,
    d.month_number,
    d.month_name,
    d.quarter_number,
    f.target_type,
    f.target_subtype,
    f.target_currency_code
