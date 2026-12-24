-- From sql_scripts/30_MODELS_DB/REFERENCE_DATA/V033__dynamic_tables_wave1/V00324__DT_CUSTOMER_VALUE_SEGMENTS.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('customer' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='4 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    DC.CUSTOMER_KEY,
    DC.CUSTOMER_ID,
    DC.CUSTOMER_STATUS,
    DC.LIFECYCLE_STAGE,
    DC.CUSTOMER_SEGMENT,
    DC.RFM_SEGMENT,
    DC.RECENCY_DAYS,
    DC.FREQUENCY_SCORE,
    DC.MONETARY_SCORE,
    DC.TOTAL_LIFETIME_VALUE,
    DC.PREFERRED_LANGUAGE,
    DC.PREFERRED_CONTACT_METHOD,
    DC.TIME_ZONE,
    DC.RECORD_UPDATED_TIMESTAMP,
    CASE
        WHEN DC.TOTAL_LIFETIME_VALUE IS NULL THEN 'Unknown'
        WHEN DC.TOTAL_LIFETIME_VALUE >= 1000 THEN 'High'
        WHEN DC.TOTAL_LIFETIME_VALUE >= 250 THEN 'Medium'
        ELSE 'Low'
    END AS VALUE_BUCKET,
    CASE
        WHEN DC.RECENCY_DAYS IS NULL THEN 'Unknown'
        WHEN DC.RECENCY_DAYS <= 30 THEN 'Active (<=30d)'
        WHEN DC.RECENCY_DAYS <= 90 THEN 'Warm (31-90d)'
        WHEN DC.RECENCY_DAYS <= 180 THEN 'Cooling (91-180d)'
        ELSE 'Dormant (>180d)'
    END AS RECENCY_BUCKET,
    CASE
        WHEN DC.FREQUENCY_SCORE >= 8 AND DC.MONETARY_SCORE >= 8 THEN 'Champions'
        WHEN DC.FREQUENCY_SCORE >= 5 AND DC.MONETARY_SCORE >= 5 THEN 'Loyal'
        WHEN DC.FREQUENCY_SCORE <= 3 AND DC.MONETARY_SCORE <= 3 THEN 'At Risk'
        ELSE 'Neutral'
    END AS ENGAGEMENT_CLASS,
    CASE
        WHEN COALESCE(DC.EMAIL_OPT_IN, FALSE) THEN 1 ELSE 0
    END AS EMAIL_OPT_IN_FLAG,
    CASE
        WHEN COALESCE(DC.SMS_OPT_IN, FALSE) THEN 1 ELSE 0
    END AS SMS_OPT_IN_FLAG,
    CASE
        WHEN COALESCE(DC.PHONE_OPT_IN, FALSE) THEN 1 ELSE 0
    END AS PHONE_OPT_IN_FLAG,
    CASE
        WHEN COALESCE(DC.PUSH_NOTIFICATION_OPT_IN, FALSE) THEN 1 ELSE 0
    END AS PUSH_OPT_IN_FLAG,
    CASE
        WHEN DC.LIFECYCLE_STAGE IN ('At-Risk', 'Churned') THEN 1 ELSE 0
    END AS IS_CHURN_RISK
FROM {{ live('dim_customer') }} AS DC
WHERE
    DC.IS_CURRENT
    AND DC.CUSTOMER_KEY <> '-1'  -- the unknown member is not a customer
    AND NOT COALESCE(DC.IS_TEST_ACCOUNT, FALSE)  -- nor is a test account
