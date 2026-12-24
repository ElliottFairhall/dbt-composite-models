-- From sql_scripts/40_ANALYTICS_DB/V033__dynamic_tables_wave1/V00700__DT_SAAS_METRICS_DAILY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('payments' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH RECURRING_TXNS AS (
    SELECT
        CUSTOMER_KEY,
        TRANSACTION_TIMESTAMP,
        AMOUNT_REPORTING_CURRENCY
    FROM {{ current_keys('fact_payment_transaction') }}
    WHERE
        IS_RECURRING = TRUE
        AND IS_SUCCESS = TRUE
        AND CUSTOMER_KEY <> '-1'  -- a payment we cannot tie to a customer is not a subscriber
        AND TRANSACTION_TIMESTAMP >= DATEADD('day', -29, {{ history_start('day') }})
),

DAILY_CALENDAR AS (
    SELECT
        DATE_KEY,
        FULL_DATE
    FROM {{ source('pub_reference_data', 'dim_date') }}
    WHERE FULL_DATE BETWEEN {{ history_start('day') }} AND CURRENT_DATE()
),

ACTIVE_SUBSCRIPTIONS AS (
    SELECT
        D.FULL_DATE AS REPORT_DATE,
        T.CUSTOMER_KEY,
        -- a customer's monthly amount is their latest payment in the window: a retry or an upgrade replaces the
        -- earlier payment, it does not add to it
        MAX_BY(T.AMOUNT_REPORTING_CURRENCY, T.TRANSACTION_TIMESTAMP) AS MONTHLY_AMOUNT
    FROM DAILY_CALENDAR AS D
    INNER JOIN RECURRING_TXNS AS T
        -- a payment counts on the day it was made and the 29 days after
        ON CAST(T.TRANSACTION_TIMESTAMP AS DATE) BETWEEN DATEADD('day', -29, D.FULL_DATE) AND D.FULL_DATE
    GROUP BY 1, 2
)

SELECT
    REPORT_DATE,
    COUNT(DISTINCT CUSTOMER_KEY) AS ACTIVE_SUBSCRIBERS,
    SUM(MONTHLY_AMOUNT) AS MRR,
    SUM(MONTHLY_AMOUNT) * 12 AS ARR,
    DIV0(SUM(MONTHLY_AMOUNT), COUNT(DISTINCT CUSTOMER_KEY)) AS ARPU
FROM ACTIVE_SUBSCRIPTIONS
GROUP BY 1
