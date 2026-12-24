-- From sql_scripts/40_ANALYTICS_DB/V033__dynamic_tables_wave1/V01280__DT_CUSTOMER_LOYALTY_DAILY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('customers' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

-- tiers are ordered by the rank held on the membership, not alphabetically
WITH TIER_RANKS AS (
    SELECT
        MEMBERSHIP_TIER,
        MAX(TIER_RANK) AS TIER_RANK
    FROM {{ source('pub_customers', 'dim_membership') }}
    GROUP BY 1
),

DAILY_LOYALTY AS (
    SELECT
        TO_DATE(TO_CHAR(A.DATE_KEY), 'YYYYMMDD')                              AS REPORT_DATE,
        SUM(A.POINTS_EARNED)                                                  AS TOTAL_POINTS_EARNED,
        SUM(A.POINTS_REDEEMED)                                                AS TOTAL_POINTS_REDEEMED,
        SUM(A.QUALIFYING_SPEND_AMOUNT)                                        AS TOTAL_QUALIFYING_SPEND,
        SUM(A.ACTIVITY_VALUE_AMOUNT)                                          AS TOTAL_ACTIVITY_VALUE,
        COUNT_IF(
            A.TIER_NAME_AFTER != A.TIER_NAME_BEFORE
            AND A.TIER_NAME_BEFORE IS NOT NULL
            AND A.ACTIVITY_TYPE = 'Tier Evaluation'
        )                   AS TIER_CHANGE_COUNT,
        COUNT_IF(
            RA.TIER_RANK > RB.TIER_RANK
            AND A.ACTIVITY_TYPE = 'Tier Evaluation'
        )                   AS TIER_UPGRADE_COUNT,
        COUNT_IF(
            RA.TIER_RANK < RB.TIER_RANK
            AND A.ACTIVITY_TYPE = 'Tier Evaluation'
        )                   AS TIER_DOWNGRADE_COUNT,
        COUNT(DISTINCT CASE WHEN A.CUSTOMER_KEY != '-1' THEN A.CUSTOMER_KEY END) AS ACTIVE_LOYALTY_CUSTOMERS
    FROM {{ current_keys('fact_membership_activity') }} AS A
    LEFT JOIN TIER_RANKS AS RA ON RA.MEMBERSHIP_TIER = A.TIER_NAME_AFTER
    LEFT JOIN TIER_RANKS AS RB ON RB.MEMBERSHIP_TIER = A.TIER_NAME_BEFORE
    GROUP BY 1
),

DAILY_CHURN_SCORES AS (
    SELECT
        SCORE_DATE                                                          AS REPORT_DATE,
        COUNT(DISTINCT CASE WHEN CUSTOMER_KEY != '-1' THEN CUSTOMER_KEY END) AS SCORED_CUSTOMERS,
        COUNT_IF(SCORE_BUCKET = 'High')                                     AS HIGH_CHURN_RISK_COUNT,
        COUNT_IF(SCORE_BUCKET = 'Medium')                                   AS MEDIUM_CHURN_RISK_COUNT,
        COUNT_IF(SCORE_BUCKET = 'Low')                                      AS LOW_CHURN_RISK_COUNT,
        COUNT_IF(IS_ACTIONABLE = TRUE)                                      AS ACTIONABLE_CUSTOMERS,
        AVG(SCORE_VALUE)                                                    AS AVG_CHURN_SCORE
    FROM {{ current_keys('fact_customer_score') }}
    WHERE
        SCORE_TYPE = 'Churn'
        AND CUSTOMER_KEY != '-1'
    GROUP BY 1
)

SELECT
    COALESCE(L.REPORT_DATE, C.REPORT_DATE)                                  AS REPORT_DATE,

    ZEROIFNULL(L.TOTAL_POINTS_EARNED)                                       AS TOTAL_POINTS_EARNED,
    ZEROIFNULL(L.TOTAL_POINTS_REDEEMED)                                     AS TOTAL_POINTS_REDEEMED,
    ZEROIFNULL(L.TOTAL_POINTS_EARNED)
    - ZEROIFNULL(L.TOTAL_POINTS_REDEEMED)                              AS NET_POINTS_ISSUED,
    ZEROIFNULL(L.TOTAL_QUALIFYING_SPEND)                                    AS TOTAL_QUALIFYING_SPEND,
    ZEROIFNULL(L.TOTAL_ACTIVITY_VALUE)                                      AS TOTAL_ACTIVITY_VALUE,
    ZEROIFNULL(L.ACTIVE_LOYALTY_CUSTOMERS)                                  AS ACTIVE_LOYALTY_CUSTOMERS,

    ZEROIFNULL(L.TIER_CHANGE_COUNT)                                         AS TIER_CHANGE_COUNT,
    ZEROIFNULL(L.TIER_UPGRADE_COUNT)                                        AS TIER_UPGRADE_COUNT,
    ZEROIFNULL(L.TIER_DOWNGRADE_COUNT)                                      AS TIER_DOWNGRADE_COUNT,

    ZEROIFNULL(C.SCORED_CUSTOMERS)                                          AS CHURN_SCORED_CUSTOMERS,
    ZEROIFNULL(C.HIGH_CHURN_RISK_COUNT)                                     AS HIGH_CHURN_RISK_COUNT,
    ZEROIFNULL(C.MEDIUM_CHURN_RISK_COUNT)                                   AS MEDIUM_CHURN_RISK_COUNT,
    ZEROIFNULL(C.LOW_CHURN_RISK_COUNT)                                      AS LOW_CHURN_RISK_COUNT,
    ZEROIFNULL(C.ACTIONABLE_CUSTOMERS)                                      AS ACTIONABLE_CUSTOMERS,
    C.AVG_CHURN_SCORE,

    DIV0(C.HIGH_CHURN_RISK_COUNT, C.SCORED_CUSTOMERS)                      AS HIGH_CHURN_RISK_RATE,
    DIV0(L.TOTAL_POINTS_REDEEMED, L.TOTAL_POINTS_EARNED)                   AS POINTS_REDEMPTION_RATE

FROM DAILY_LOYALTY      AS L
FULL OUTER JOIN DAILY_CHURN_SCORES AS C ON L.REPORT_DATE = C.REPORT_DATE
