-- From sql_scripts/30_MODELS_DB/CUSTOMERS/V033__dynamic_tables_wave1/V00712__DT_CUSTOMER_LIFETIME_VALUE.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('customer' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    C.CUSTOMER_KEY,
    C.CUSTOMER_ID,
    C.FULL_NAME,
    C.CUSTOMER_SEGMENT,
    C.LIFECYCLE_STAGE,

    C.TOTAL_LIFETIME_VALUE AS CLV,
    C.TOTAL_ORDERS,
    C.AVERAGE_ORDER_VALUE AS AOV,

    C.LAST_ORDER_DATE,
    C.RECENCY_DAYS,
    C.FREQUENCY_SCORE,
    C.MONETARY_SCORE,
    C.RFM_SEGMENT,

    CASE
        WHEN C.RECENCY_DAYS <= 30 THEN 'Active'
        WHEN C.RECENCY_DAYS <= 90 THEN 'Lapsing'
        ELSE 'Churned'
    END AS CHURN_RISK_STATUS,

    DIV0(C.TOTAL_LIFETIME_VALUE, GREATEST(DATEDIFF('year', C.CUSTOMER_SINCE_DATE, CURRENT_DATE()), 1)) AS ANNUAL_VALUE

FROM {{ live('dim_customer') }} AS C
WHERE
    C.IS_CURRENT = TRUE
    AND C.CUSTOMER_KEY <> '-1'  -- the unknown member is not a customer
