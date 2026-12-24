-- From sql_scripts/30_MODELS_DB/PAYMENTS/V033__dynamic_tables_wave1/V01375__DT_CHARGEBACK_SUMMARY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('payments' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH dispute_dates AS (
    SELECT
        f.dispute_key,
        f.payment_transaction_key,
        f.dispute_amount,
        f.dispute_reason_code,
        f.dispute_status,
        pt.currency_code,
        d_open.date_key                                    AS open_date_key,
        d_open.full_date                                   AS open_date,
        f.resolution_date                                  AS close_date
    FROM {{ current_keys('fact_payment_dispute') }} AS f
    INNER JOIN {{ source('pub_reference_data', 'dim_date') }} AS d_open
        ON f.dispute_date_key = d_open.date_key
    LEFT JOIN {{ current_keys('fact_payment_transaction') }} AS pt
        ON f.payment_transaction_key = pt.payment_transaction_key
)

SELECT
    open_date_key,
    open_date,
    dispute_reason_code,
    dispute_status,
    currency_code,
    COUNT(dispute_key)                               AS dispute_count,
    SUM(dispute_amount)                                      AS total_dispute_amount,
    SUM(CASE WHEN LOWER(dispute_status) = 'won' THEN 1 ELSE 0 END) AS won_count,
    DIV0(SUM(CASE WHEN LOWER(dispute_status) = 'won' THEN 1 ELSE 0 END), COUNT(dispute_key)) AS win_rate,
    AVG(DATEDIFF('day', open_date, COALESCE(close_date, CURRENT_DATE()))) AS avg_days_to_resolve
FROM dispute_dates
GROUP BY
    open_date_key,
    open_date,
    dispute_reason_code,
    dispute_status,
    currency_code
