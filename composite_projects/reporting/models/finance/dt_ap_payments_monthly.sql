-- New report: procure-to-pay payments by legal entity and month: bills received, payments made,
-- days to pay, the share paid on time and early, and early-payment discounts taken and missed.
-- Amounts are in each document's own currency; one currency per entity is assumed.
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('finance' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH billed AS (
    SELECT
        b.legal_entity_key,
        CAST(DATE_TRUNC('month', b.bill_date) AS DATE)                          AS month_start_date,
        COUNT(DISTINCT b.bill_id)                                               AS bill_count,
        SUM(CASE WHEN b.is_credit_note THEN -ABS(b.line_total) ELSE b.line_total END) AS billed_amount,
        COUNT(DISTINCT CASE WHEN b.is_from_po THEN b.bill_id END)               AS bills_with_po_count
    FROM {{ current_keys('fact_ap_bill') }} AS b
    GROUP BY
        b.legal_entity_key,
        CAST(DATE_TRUNC('month', b.bill_date) AS DATE)
),

paid AS (
    SELECT
        p.legal_entity_key,
        CAST(DATE_TRUNC('month', p.payment_date) AS DATE)                       AS month_start_date,
        COUNT(DISTINCT p.payment_id)                                            AS payment_count,
        SUM(CASE WHEN p.is_void THEN 0 ELSE p.payment_amount END)               AS paid_amount,
        SUM(CASE WHEN p.is_void THEN 1 ELSE 0 END)                              AS void_payment_count,
        SUM(CASE
            WHEN NOT p.is_void
                THEN
                    p.payment_amount
                    * DATEDIFF('day', p.bill_date, p.payment_date)
        END)            AS days_x_amount,
        SUM(CASE WHEN NOT p.is_void AND p.bill_date IS NOT NULL THEN p.payment_amount END) AS dated_paid_amount,
        SUM(CASE WHEN NOT p.is_void AND p.payment_date <= p.bill_due_date THEN p.payment_amount ELSE 0 END) AS paid_on_time_amount,
        SUM(CASE
            WHEN NOT p.is_void AND p.payment_date < DATEADD('day', -5, p.bill_due_date)
                THEN p.payment_amount
            ELSE 0
        END)                              AS paid_early_amount,
        SUM(COALESCE(p.discount_available_amount, 0))                           AS discount_available_amount,
        SUM(COALESCE(p.discount_taken_amount, 0))                               AS discount_taken_amount
    FROM {{ current_keys('fact_ap_payment') }} AS p
    GROUP BY
        p.legal_entity_key,
        CAST(DATE_TRUNC('month', p.payment_date) AS DATE)
),

months AS (
    SELECT
        b.legal_entity_key,
        b.month_start_date
    FROM billed AS b
    UNION DISTINCT
    SELECT
        p.legal_entity_key,
        p.month_start_date
    FROM paid AS p
)

SELECT
    m.legal_entity_key,
    e.legal_entity_name,
    m.month_start_date,
    COALESCE(b.bill_count, 0)                                                  AS bill_count,
    COALESCE(b.billed_amount, 0)                                               AS billed_amount,
    CASE WHEN b.bill_count <> 0 THEN b.bills_with_po_count / b.bill_count END  AS po_backed_bill_share,
    COALESCE(p.payment_count, 0)                                               AS payment_count,
    COALESCE(p.paid_amount, 0)                                                 AS paid_amount,
    COALESCE(p.void_payment_count, 0)                                          AS void_payment_count,
    CASE WHEN p.dated_paid_amount <> 0 THEN p.days_x_amount / p.dated_paid_amount END AS average_days_to_pay,
    CASE WHEN p.paid_amount <> 0 THEN p.paid_on_time_amount / p.paid_amount END AS paid_on_time_share,
    CASE WHEN p.paid_amount <> 0 THEN p.paid_early_amount / p.paid_amount END  AS paid_early_share,
    COALESCE(p.discount_available_amount, 0)                                   AS discount_available_amount,
    COALESCE(p.discount_taken_amount, 0)                                       AS discount_taken_amount,
    COALESCE(p.discount_available_amount, 0) - COALESCE(p.discount_taken_amount, 0) AS discount_missed_amount
FROM months AS m
LEFT JOIN billed AS b
    ON
        b.legal_entity_key = m.legal_entity_key
        AND b.month_start_date = m.month_start_date
LEFT JOIN paid AS p
    ON
        p.legal_entity_key = m.legal_entity_key
        AND p.month_start_date = m.month_start_date
LEFT JOIN {{ current_keys('dim_legal_entity') }} AS e
    ON m.legal_entity_key = e.legal_entity_key
