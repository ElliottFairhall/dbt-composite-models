-- From sql_scripts/30_MODELS_DB/CUSTOMERS/V033__dynamic_tables_wave1/V00266__DT_MEMBERSHIP_STATUS_SNAPSHOT.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('customers' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='2 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    DM.PROGRAM_NAME,
    DM.MEMBERSHIP_TIER,
    DM.MEMBERSHIP_STATUS,
    DATE_TRUNC('DAY', COALESCE(DM.RECORD_UPDATED_TIMESTAMP, DM.RECORD_CREATED_TIMESTAMP))
        AS SNAPSHOT_DATE,
    COUNT(DISTINCT DM.MEMBERSHIP_KEY) AS MEMBER_COUNT,
    SUM(DM.POINTS_BALANCE) AS TOTAL_POINTS_BALANCE,
    AVG(DM.POINTS_BALANCE) AS AVG_POINTS_BALANCE,
    SUM(DM.MEMBER_LIFETIME_VALUE) AS TOTAL_MEMBER_LTV,
    AVG(DM.MEMBER_LIFETIME_VALUE) AS AVG_MEMBER_LTV,
    SUM(CASE WHEN DM.AUTO_RENEW THEN 1 ELSE 0 END) AS AUTO_RENEW_MEMBERS,
    SUM(CASE WHEN DM.IS_PAID_MEMBERSHIP THEN 1 ELSE 0 END) AS PAID_MEMBER_COUNT,
    SUM(CASE WHEN DM.MEMBERSHIP_STATUS = 'Active' THEN 1 ELSE 0 END)
        AS ACTIVE_MEMBER_COUNT
FROM {{ current_keys('dim_membership') }} AS DM
WHERE
    DM.IS_CURRENT
    AND DM.MEMBERSHIP_KEY <> '-1'  -- the unknown member
GROUP BY
    DATE_TRUNC('DAY', COALESCE(DM.RECORD_UPDATED_TIMESTAMP, DM.RECORD_CREATED_TIMESTAMP)),
    DM.PROGRAM_NAME,
    DM.MEMBERSHIP_TIER,
    DM.MEMBERSHIP_STATUS
