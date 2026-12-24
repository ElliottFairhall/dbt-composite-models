-- New report: order-to-cash collections by legal entity and month: invoiced, collected, discounts,
-- write-offs, unapplied cash, reversed receipts, and days to pay weighted by the amount applied.
-- Amounts are in each document's own currency; one currency per entity is assumed.
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('finance' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH invoiced AS (
    SELECT
        i.legal_entity_key,
        CAST(DATE_TRUNC('month', i.invoice_date) AS DATE)                      AS month_start_date,
        COUNT(DISTINCT i.invoice_id)                                           AS invoice_count,
        SUM(CASE WHEN i.is_credit_memo THEN -ABS(i.line_total) ELSE i.line_total END) AS invoiced_amount,
        SUM(COALESCE(i.write_off_amount, 0))                                   AS invoice_write_off_amount
    FROM {{ current_keys('fact_ar_invoice') }} AS i
    GROUP BY
        i.legal_entity_key,
        CAST(DATE_TRUNC('month', i.invoice_date) AS DATE)
),

collected AS (
    SELECT
        r.legal_entity_key,
        CAST(DATE_TRUNC('month', r.receipt_date) AS DATE)                      AS month_start_date,
        COUNT(DISTINCT r.receipt_id)                                           AS receipt_count,
        SUM(CASE WHEN r.is_reversed THEN 0 ELSE r.receipt_amount END)          AS collected_amount,
        SUM(CASE WHEN r.is_reversed THEN 0 ELSE r.applied_amount END)          AS applied_amount,
        SUM(CASE WHEN r.is_reversed THEN 0 ELSE r.unapplied_amount END)        AS unapplied_amount,
        SUM(COALESCE(r.discount_taken_amount, 0))                              AS discount_taken_amount,
        SUM(COALESCE(r.write_off_amount, 0))                                   AS receipt_write_off_amount,
        SUM(CASE WHEN r.is_reversed THEN 1 ELSE 0 END)                         AS reversed_receipt_count,
        SUM(CASE
            WHEN NOT r.is_reversed
                THEN
                    r.applied_amount
                    * DATEDIFF('day', r.invoice_date, r.receipt_date)
        END)        AS days_x_amount,
        SUM(CASE
            WHEN NOT r.is_reversed AND r.invoice_date IS NOT NULL
                THEN r.applied_amount
        END)                                    AS dated_applied_amount,
        SUM(CASE
            WHEN NOT r.is_reversed AND r.receipt_date > r.invoice_due_date
                THEN r.applied_amount
            ELSE 0
        END)                             AS paid_late_amount
    FROM {{ current_keys('fact_ar_receipt') }} AS r
    GROUP BY
        r.legal_entity_key,
        CAST(DATE_TRUNC('month', r.receipt_date) AS DATE)
),

months AS (
    SELECT
        i.legal_entity_key,
        i.month_start_date
    FROM invoiced AS i
    UNION DISTINCT
    SELECT
        c.legal_entity_key,
        c.month_start_date
    FROM collected AS c
)

SELECT
    m.legal_entity_key,
    e.legal_entity_name,
    m.month_start_date,
    COALESCE(i.invoice_count, 0)                                               AS invoice_count,
    COALESCE(i.invoiced_amount, 0)                                             AS invoiced_amount,
    COALESCE(c.receipt_count, 0)                                               AS receipt_count,
    COALESCE(c.collected_amount, 0)                                            AS collected_amount,
    COALESCE(c.applied_amount, 0)                                              AS applied_amount,
    COALESCE(c.unapplied_amount, 0)                                            AS unapplied_amount,
    COALESCE(c.discount_taken_amount, 0)                                       AS discount_taken_amount,
    COALESCE(c.receipt_write_off_amount, 0) + COALESCE(i.invoice_write_off_amount, 0) AS write_off_amount,
    COALESCE(c.reversed_receipt_count, 0)                                      AS reversed_receipt_count,
    CASE
        WHEN c.dated_applied_amount <> 0
            THEN c.days_x_amount / c.dated_applied_amount
    END                     AS average_days_to_pay,
    CASE
        WHEN c.applied_amount <> 0
            THEN c.paid_late_amount / c.applied_amount
    END                        AS paid_late_share,
    CASE
        WHEN i.invoiced_amount <> 0
            THEN c.collected_amount / i.invoiced_amount
    END                       AS collected_to_invoiced_ratio
FROM months AS m
LEFT JOIN invoiced AS i
    ON
        i.legal_entity_key = m.legal_entity_key
        AND i.month_start_date = m.month_start_date
LEFT JOIN collected AS c
    ON
        c.legal_entity_key = m.legal_entity_key
        AND c.month_start_date = m.month_start_date
LEFT JOIN {{ current_keys('dim_legal_entity') }} AS e
    ON m.legal_entity_key = e.legal_entity_key
