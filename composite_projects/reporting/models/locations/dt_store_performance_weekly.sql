-- From sql_scripts/30_MODELS_DB/LOCATIONS/V033__dynamic_tables_wave1/V00714__DT_STORE_PERFORMANCE_WEEKLY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('orders' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH WEEKLY_SALES AS (
    SELECT
        DATE_TRUNC('WEEK', ORDER_TIMESTAMP) AS REPORT_WEEK,
        LOCATION_KEY,
        SUM(SALES_AMOUNT) AS TOTAL_REVENUE,
        COUNT(DISTINCT ORDER_ID) AS TRANSACTION_COUNT,
        SUM(QUANTITY) AS UNITS_SOLD
    FROM {{ sales_lines(not_cancelled(current_keys('fact_order'))) }}
    WHERE ORDER_CHANNEL = 'POS'
    GROUP BY 1, 2
)

SELECT
    S.REPORT_WEEK,
    L.LOCATION_NAME,
    L.CITY,
    L.REGION,
    L.SQUARE_FOOTAGE,

    S.TOTAL_REVENUE,
    S.TRANSACTION_COUNT,
    S.UNITS_SOLD,

    DIV0(S.TOTAL_REVENUE, L.SQUARE_FOOTAGE) AS REVENUE_PER_SQFT,
    DIV0(S.TOTAL_REVENUE, S.TRANSACTION_COUNT) AS AVG_TRANSACTION_VALUE

FROM WEEKLY_SALES AS S
INNER JOIN {{ current_keys('dim_location') }} AS L ON S.LOCATION_KEY = L.LOCATION_KEY
