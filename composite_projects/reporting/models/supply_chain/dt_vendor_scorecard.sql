-- From sql_scripts/30_MODELS_DB/SUPPLY_CHAIN/V033__dynamic_tables_wave1/V01378__DT_VENDOR_SCORECARD.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('reference_data' in var('domains') and 'supply_chain' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='4 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

-- A vendor's standing over every month reported. Rates are weighted by the orders in each month, so a
-- month of 30 orders counts for more than a month of 3.
SELECT
    COALESCE(v.vendor_key, f.vendor_key)                       AS vendor_key,
    COALESCE(v.vendor_name, 'Unknown vendor')                  AS vendor_name,
    v.vendor_type,
    v.country_code,
    SUM(f.on_time_orders) / NULLIF(SUM(f.total_orders), 0)     AS avg_on_time_delivery_rate,
    SUM(f.quality_score * f.total_orders) / NULLIF(SUM(f.total_orders), 0) AS avg_quality_score,
    SUM(f.total_orders)                                        AS total_orders,
    MAX(f.month_start_date)                                    AS latest_report_month_date_key,
    COUNT(f.performance_key)                                   AS reporting_months
FROM {{ current_keys('fact_vendor_performance_monthly') }} AS f
LEFT JOIN {{ as_now('dim_vendor', 'vendor_key') }} AS v
    ON
        f.vendor_key = v.version_key
        AND v.is_current = TRUE
GROUP BY
    COALESCE(v.vendor_key, f.vendor_key),
    COALESCE(v.vendor_name, 'Unknown vendor'),
    v.vendor_type,
    v.country_code
