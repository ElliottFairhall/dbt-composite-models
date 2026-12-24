-- From sql_scripts/40_ANALYTICS_DB/V033__dynamic_tables_wave1/V01441__DT_BILLING_HEALTH_DAILY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('subscriptions' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH invoice_daily AS (
    SELECT
        fi.period_start::DATE                                       AS report_date,
        fi.currency,
        fi.status,
        fi.dunning_status,
        fi.amount_due,
        fi.amount_paid,
        fi.is_paid,
        fi.is_overdue,
        fi.attempt_count,
        fi.invoice_id
    FROM {{ current_keys('fact_invoice') }} AS fi
    WHERE fi.period_start >= {{ history_start('day') }}
),

daily_agg AS (
    SELECT
        report_date,
        currency,
        COUNT(DISTINCT invoice_id)                                  AS total_invoices,
        SUM(CASE WHEN status <> 'void' THEN amount_due END)          AS total_amount_due,
        SUM(amount_paid)                                            AS total_amount_collected,
        COUNT(DISTINCT CASE WHEN is_paid THEN invoice_id END)  AS paid_invoices,
        COUNT(DISTINCT CASE WHEN is_overdue THEN invoice_id END)  AS overdue_invoices,
        COUNT(DISTINCT CASE WHEN status = 'void' THEN invoice_id END) AS voided_invoices,
        COUNT(DISTINCT CASE WHEN status = 'uncollectible' THEN invoice_id END) AS uncollectible_invoices,
        COUNT(DISTINCT CASE WHEN dunning_status = 'in_progress' THEN invoice_id END) AS in_dunning,
        COUNT(DISTINCT CASE WHEN dunning_status = 'recovered' THEN invoice_id END) AS dunning_recovered,
        COUNT(DISTINCT CASE WHEN dunning_status = 'failed' THEN invoice_id END) AS dunning_failed,
        SUM(CASE
            WHEN status NOT IN ('void', 'uncollectible')
                THEN amount_due - amount_paid
        END)                  AS outstanding_amount,
        COUNT(DISTINCT CASE WHEN status <> 'void' THEN invoice_id END) AS payable_invoices,
        AVG(attempt_count)                                          AS avg_payment_attempts,
        MAX(attempt_count)                                          AS max_payment_attempts
    FROM invoice_daily
    GROUP BY report_date, currency
)

SELECT
    report_date,
    currency,
    total_invoices,
    total_amount_due,
    total_amount_collected,
    outstanding_amount                                              AS total_outstanding,
    paid_invoices,
    overdue_invoices,
    voided_invoices,
    uncollectible_invoices,
    in_dunning,
    dunning_recovered,
    dunning_failed,
    avg_payment_attempts,
    max_payment_attempts,
    DIV0(paid_invoices, NULLIF(payable_invoices, 0))                  AS payment_success_rate,
    DIV0(overdue_invoices, NULLIF(payable_invoices, 0))               AS overdue_rate,
    DIV0(dunning_recovered, NULLIF(in_dunning + dunning_recovered + dunning_failed, 0)) AS dunning_recovery_rate,
    ROUND(DIV0(paid_invoices, NULLIF(payable_invoices, 0)) * 100, 2)  AS payment_success_rate_pct,
    ROUND(DIV0(overdue_invoices, NULLIF(payable_invoices, 0)) * 100, 2) AS overdue_rate_pct,
    ROUND(DIV0(dunning_recovered, NULLIF(in_dunning + dunning_recovered + dunning_failed, 0)) * 100, 2) AS dunning_recovery_rate_pct
FROM daily_agg
ORDER BY report_date DESC, currency ASC
