-- From sql_scripts/30_MODELS_DB/ORDERS/V033__dynamic_tables_wave1/V00716__DT_FULFILLMENT_PERFORMANCE.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('orders' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    DATE_TRUNC('WEEK', ORDER_TIMESTAMP) AS REPORT_WEEK,
    FULFILLMENT_STATUS,
    CARRIER_NAME AS CARRIER,

    COUNT(DISTINCT ORDER_ID) AS TOTAL_ORDERS,

    AVG(DATEDIFF('hour', ORDER_TIMESTAMP, FULFILLED_TIMESTAMP)) AS AVG_HOURS_TO_FULFILL,

    DIV0(
        COUNT(DISTINCT CASE WHEN DATEDIFF('hour', ORDER_TIMESTAMP, FULFILLED_TIMESTAMP) <= 24 THEN ORDER_ID END),
        COUNT(DISTINCT ORDER_ID)
    ) AS FULFILLED_WITHIN_24H_RATE,

    -- orders, not lines: the fact has one row per order line
    COUNT(DISTINCT CASE WHEN ORDER_STATUS = 'Cancelled' THEN ORDER_ID END) AS CANCELLED_ORDERS

FROM {{ current_keys('fact_order') }}
WHERE REQUIRES_SHIPPING = TRUE
GROUP BY 1, 2, 3
