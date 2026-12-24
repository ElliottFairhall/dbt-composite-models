-- Money expected in and out by week from open invoices and bills, as of one date (var
-- forecast_as_of_date, today when unset): overdue, then each of the 13 cash weeks by due date, then
-- anything later or without a due date. Amounts are in the document's currency.
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('finance' in var('domains'))),
    materialized='view'
) }}

WITH anchor AS (
    {{ forecast_anchor() }}
),

open_items AS (
    SELECT
        legal_entity_key,
        currency_code,
        CAST(due_date AS DATE) AS due_date,
        amount_due AS receipts,
        0 AS payments
    FROM {{ document_heads('fact_ar_invoice', 'invoice_id') }} AS i
    WHERE amount_due <> 0 AND NOT COALESCE(is_written_off, FALSE)
    UNION ALL
    SELECT
        legal_entity_key,
        currency_code,
        CAST(due_date AS DATE),
        0,
        amount_due
    FROM {{ document_heads('fact_ap_bill', 'bill_id') }} AS b
    WHERE amount_due <> 0
),

weeks AS (
    SELECT
        period_number,
        start_date,
        end_date
    FROM {{ ref('vw_forecast_period') }}
    WHERE series_code = 'CASH_13_WEEKS'
),

bucketed AS (
    SELECT
        o.legal_entity_key,
        o.currency_code,
        o.receipts,
        o.payments,
        CASE
            WHEN o.due_date < a.as_of_date THEN 0
            ELSE COALESCE(w.period_number, 14)
        END AS bucket_number,
        w.start_date,
        w.end_date,
        a.as_of_date
    FROM open_items AS o
    CROSS JOIN anchor AS a
    LEFT JOIN weeks AS w
        ON
            o.due_date >= a.as_of_date
            AND o.due_date BETWEEN w.start_date AND w.end_date
)

SELECT
    b.legal_entity_key,
    e.legal_entity_name,
    b.currency_code,
    b.as_of_date,
    b.bucket_number,
    CASE b.bucket_number
        WHEN 0 THEN 'overdue'
        WHEN 14 THEN 'later or no due date'
        ELSE 'week'
    END AS bucket_type,
    MAX(b.start_date) AS week_start_date,
    MAX(b.end_date) AS week_end_date,
    SUM(b.receipts) AS expected_receipts,
    SUM(b.payments) AS expected_payments,
    SUM(b.receipts) - SUM(b.payments) AS net_cash
FROM bucketed AS b
LEFT JOIN {{ current_keys('dim_legal_entity') }} AS e
    ON e.legal_entity_key = b.legal_entity_key
GROUP BY 1, 2, 3, 4, 5, 6
