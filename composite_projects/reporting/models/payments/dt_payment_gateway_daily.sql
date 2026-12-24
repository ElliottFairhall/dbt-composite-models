-- From sql_scripts/30_MODELS_DB/PAYMENTS/V033__dynamic_tables_wave1/V01374__DT_PAYMENT_GATEWAY_DAILY.sql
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
    f.payment_gateway,
    f.transaction_type,
    f.status,
    f.currency_code,
    COUNT(f.payment_transaction_key)         AS transaction_count,
    SUM(f.transaction_amount)                AS total_transaction_amount,
    SUM(f.total_fees)                    AS total_processing_fees,
    AVG(f.total_fees)                    AS avg_processing_fee,
    SUM(f.total_fees)
    / NULLIF(SUM(f.transaction_amount), 0) AS effective_fee_rate
FROM {{ current_keys('fact_payment_transaction') }} AS f
INNER JOIN {{ source('pub_reference_data', 'dim_date') }} AS d
    ON f.transaction_date_key = d.date_key
GROUP BY
    d.date_key,
    d.full_date,
    f.payment_gateway,
    f.transaction_type,
    f.status,
    f.currency_code
