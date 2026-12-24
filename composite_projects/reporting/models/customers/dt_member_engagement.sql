-- From sql_scripts/30_MODELS_DB/CUSTOMERS/V033__dynamic_tables_wave1/V00264__DT_MEMBER_ENGAGEMENT.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('customers' in var('domains') and 'orders' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='60 minutes',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

-- An order's total is repeated on each of its lines, and a member can have several events in a day, so
-- orders and events are each reduced to one row a day before they meet.
WITH ORDERS AS (
    SELECT
        FO.CUSTOMER_KEY,
        FO.DATE_KEY,
        FO.ORDER_ID,
        MAX(FO.ORDER_TOTAL_AMOUNT) AS ORDER_TOTAL_AMOUNT,
        SUM(FO.LOYALTY_POINTS_EARNED) AS LOYALTY_POINTS_EARNED,
        SUM(FO.LOYALTY_POINTS_REDEEMED) AS LOYALTY_POINTS_REDEEMED
    FROM {{ sales_lines(not_cancelled(keyed_today(current_keys('fact_order'), 'customer_key', 'dim_customer', 'customer_key'))) }} AS FO
    WHERE FO.CUSTOMER_KEY <> '-1'  -- orders with no known customer belong to no member
    GROUP BY FO.CUSTOMER_KEY, FO.DATE_KEY, FO.ORDER_ID
),

ORDER_VALUE AS (
    SELECT
        CUSTOMER_KEY,
        DATE_KEY,
        SUM(ORDER_TOTAL_AMOUNT) AS MEMBER_SPEND,
        SUM(LOYALTY_POINTS_EARNED) AS POINTS_EARNED_ORDER,
        SUM(LOYALTY_POINTS_REDEEMED) AS POINTS_REDEEMED_ORDER
    FROM ORDERS
    GROUP BY CUSTOMER_KEY, DATE_KEY
),

ACTIVITY AS (
    SELECT
        FMA.DATE_KEY,
        FMA.MEMBERSHIP_KEY,
        SUM(FMA.POINTS_EARNED) AS POINTS_EARNED,
        SUM(FMA.POINTS_REDEEMED) AS POINTS_REDEEMED,
        SUM(FMA.QUALIFYING_SPEND_AMOUNT) AS QUALIFYING_SPEND,
        SUM(FMA.ACTIVITY_VALUE_AMOUNT) AS ACTIVITY_VALUE_AMOUNT,
        SUM(CASE WHEN FMA.ACTIVITY_TYPE = 'Redeem' THEN 1 ELSE 0 END) AS REDEMPTION_EVENTS,
        SUM(CASE WHEN FMA.ACTIVITY_TYPE = 'Earn' THEN 1 ELSE 0 END) AS EARNING_EVENTS,
        SUM(CASE WHEN FMA.TIER_NAME_BEFORE <> FMA.TIER_NAME_AFTER THEN 1 ELSE 0 END) AS TIER_CHANGES
    FROM {{ current_keys('fact_membership_activity') }} AS FMA
    GROUP BY FMA.DATE_KEY, FMA.MEMBERSHIP_KEY
)

SELECT
    FMA.DATE_KEY,
    DD.FULL_DATE AS ACTIVITY_DATE,
    FMA.MEMBERSHIP_KEY,
    DM.PROGRAM_NAME,
    DM.MEMBERSHIP_TIER,
    DM.MEMBERSHIP_STATUS,
    DM.IS_PAID_MEMBERSHIP,
    FMA.POINTS_EARNED,
    FMA.POINTS_REDEEMED,
    FMA.QUALIFYING_SPEND,
    FMA.ACTIVITY_VALUE_AMOUNT,
    FMA.REDEMPTION_EVENTS,
    FMA.EARNING_EVENTS,
    FMA.TIER_CHANGES,
    OV.MEMBER_SPEND,
    OV.POINTS_EARNED_ORDER AS ORDER_POINTS_EARNED,
    OV.POINTS_REDEEMED_ORDER AS ORDER_POINTS_REDEEMED
FROM ACTIVITY AS FMA
INNER JOIN {{ source('pub_reference_data', 'dim_date') }} AS DD
    ON FMA.DATE_KEY = DD.DATE_KEY
INNER JOIN {{ keyed_today(as_now('dim_membership', 'membership_key'), 'customer_key', 'dim_customer', 'customer_key') }} AS DM
    ON FMA.MEMBERSHIP_KEY = DM.VERSION_KEY
LEFT JOIN ORDER_VALUE AS OV
    ON
        DM.CUSTOMER_KEY = OV.CUSTOMER_KEY
        AND FMA.DATE_KEY = OV.DATE_KEY
