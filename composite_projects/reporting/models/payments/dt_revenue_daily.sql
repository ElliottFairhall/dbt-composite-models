-- From sql_scripts/30_MODELS_DB/PAYMENTS/V033__dynamic_tables_wave1/V01376__DT_REVENUE_DAILY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('payments' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='30 minutes',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    d.date_key,
    d.full_date,
    f.payment_status,
    f.payment_method_code,
    f.currency_code,
    f.is_refund,
    COUNT(f.payment_key)     AS payment_count,
    SUM(f.payment_amount)    AS total_revenue,
    AVG(f.payment_amount)    AS avg_payment_value
FROM {{ current_keys('fact_payment') }} AS f
INNER JOIN {{ source('pub_reference_data', 'dim_date') }} AS d
    ON f.date_key = d.date_key
GROUP BY
    d.date_key,
    d.full_date,
    f.payment_status,
    f.payment_method_code,
    f.currency_code,
    f.is_refund
