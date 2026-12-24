-- From sql_scripts/30_MODELS_DB/FINANCE/V033__dynamic_tables_wave1/V01369__DT_AP_AGING_SUMMARY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('finance' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

-- Amounts are in the reporting currency at today's closing rate; the days overdue come from the due
-- date and today, not from the figure the feed carried when it was loaded. A vendor we cannot
-- identify is still owed, so is kept.
WITH LINES AS (
    SELECT
        F.AP_BILL_KEY,
        F.VENDOR_KEY,
        F.PAYMENT_STATUS,
        F.BILL_TOTAL * {{ fx_rate('FX', "COALESCE(f.CURRENCY_CODE, " ~ reporting_currency() ~ ")") }}  AS BILL_TOTAL,
        F.AMOUNT_DUE * {{ fx_rate('FX', "COALESCE(f.CURRENCY_CODE, " ~ reporting_currency() ~ ")") }}  AS AMOUNT_DUE,
        DATEDIFF('day', F.DUE_DATE, CURRENT_DATE()) AS DAYS_OVERDUE
    FROM {{ document_heads('fact_ap_bill', 'bill_id') }} AS F
    {{ fx_join('FX', "COALESCE(f.CURRENCY_CODE, " ~ reporting_currency() ~ ")", 'CURRENT_DATE()', 'Closing') }}
)

SELECT
    L.VENDOR_KEY,
    V.VENDOR_NAME,
    V.VENDOR_TYPE,
    V.COUNTRY_CODE,
    L.PAYMENT_STATUS,
    COUNT(L.AP_BILL_KEY)                                                            AS BILL_COUNT,
    SUM(L.BILL_TOTAL)                                                               AS TOTAL_BILL_AMOUNT,
    SUM(L.AMOUNT_DUE)                                                               AS TOTAL_OUTSTANDING,
    SUM(CASE WHEN L.DAYS_OVERDUE <= 30 THEN L.AMOUNT_DUE ELSE 0 END)               AS AGING_0_30,
    SUM(CASE WHEN L.DAYS_OVERDUE BETWEEN 31 AND 60 THEN L.AMOUNT_DUE ELSE 0 END)   AS AGING_31_60,
    SUM(CASE WHEN L.DAYS_OVERDUE BETWEEN 61 AND 90 THEN L.AMOUNT_DUE ELSE 0 END)   AS AGING_61_90,
    SUM(CASE WHEN L.DAYS_OVERDUE > 90 THEN L.AMOUNT_DUE ELSE 0 END)               AS AGING_90_PLUS
FROM LINES AS L
LEFT JOIN {{ as_now('dim_vendor', 'vendor_key') }} AS V
    ON
        L.VENDOR_KEY = V.VERSION_KEY
        AND V.IS_CURRENT = TRUE
GROUP BY
    L.VENDOR_KEY,
    V.VENDOR_NAME,
    V.VENDOR_TYPE,
    V.COUNTRY_CODE,
    L.PAYMENT_STATUS
