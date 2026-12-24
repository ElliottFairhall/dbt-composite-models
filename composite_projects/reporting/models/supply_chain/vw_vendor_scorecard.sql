-- From sql_scripts/30_MODELS_DB/SUPPLY_CHAIN/V039__views_wave1/V00332__VW_VENDOR_SCORECARD.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('products' in var('domains') and 'reference_data' in var('domains') and 'supply_chain' in var('domains'))),
    materialized='view'
) }}

-- A vendor's month by market. Lead times and rates are worked from totals, not averaged from daily
-- averages: on time is out of the lines delivered, rejection is out of everything that arrived.
SELECT
    VENDOR_NAME,
    VENDOR_TYPE,
    MARKET,
    DATE_TRUNC('MONTH', METRIC_DATE) AS MONTH_START_DATE,
    SUM(PO_COST) AS PO_COST,
    SUM(ORDERED_QUANTITY) AS ORDERED_QUANTITY,
    SUM(RECEIVED_QUANTITY) AS RECEIVED_QUANTITY,
    SUM(REJECTED_QUANTITY) AS REJECTED_QUANTITY,
    SUM(RECEIVED_COST) AS RECEIVED_COST,
    SUM(PO_LINE_COUNT) AS PO_LINE_COUNT,
    SUM(ON_TIME_LINE_COUNT) AS ON_TIME_LINE_COUNT,
    SUM(DELIVERED_LINE_COUNT) AS DELIVERED_LINE_COUNT,
    SUM(PLANNED_LEAD_DAYS_TOTAL) / NULLIF(SUM(PO_LINE_COUNT), 0) AS AVG_PLANNED_LEAD_DAYS,
    SUM(ACTUAL_LEAD_DAYS_TOTAL) / NULLIF(SUM(DELIVERED_LINE_COUNT), 0) AS AVG_ACTUAL_LEAD_DAYS,
    SUM(ON_TIME_LINE_COUNT) / NULLIF(SUM(DELIVERED_LINE_COUNT), 0) AS ON_TIME_RATE,
    SUM(REJECTED_QUANTITY) / NULLIF(SUM(RECEIVED_QUANTITY) + SUM(REJECTED_QUANTITY), 0) AS REJECTION_RATE
FROM {{ ref('dt_vendor_performance') }}
GROUP BY
    DATE_TRUNC('MONTH', METRIC_DATE),
    VENDOR_NAME,
    VENDOR_TYPE,
    MARKET
