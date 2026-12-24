-- From sql_scripts/30_MODELS_DB/CUSTOMERS/V033__dynamic_tables_wave1/V01391__DT_LOYALTY_SUMMARY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('customers' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    m.program_name,
    m.program_type,
    m.membership_tier,
    d.year,
    d.month_number,
    d.month_name,
    COUNT(DISTINCT f.membership_key)                                                 AS active_members,
    SUM(f.points_earned)                                                             AS total_points_earned,
    SUM(f.points_redeemed)                                                           AS total_points_redeemed,
    SUM(f.points_earned) - SUM(f.points_redeemed)                                   AS net_points_issued,
    SUM(f.qualifying_spend_amount)                                                   AS total_qualifying_spend,
    SUM(f.activity_value_amount)                                                     AS total_activity_value,
    COUNT(f.membership_activity_key)                                                 AS total_activity_events,
    SUM(CASE WHEN f.activity_type = 'Earn' THEN 1 ELSE 0 END)                       AS earn_event_count,
    SUM(CASE WHEN f.activity_type = 'Redeem' THEN 1 ELSE 0 END)                     AS redeem_event_count,
    SUM(CASE WHEN f.activity_type = 'Tier Evaluation' THEN 1 ELSE 0 END)            AS tier_evaluation_count,
    SUM(CASE WHEN f.activity_type = 'Bonus' THEN 1 ELSE 0 END)                      AS bonus_event_count,
    AVG(CASE WHEN f.activity_type = 'Earn' THEN f.points_earned END)      AS avg_points_per_earn,
    AVG(CASE WHEN f.activity_type = 'Redeem' THEN f.points_redeemed END)  AS avg_points_per_redeem
FROM {{ current_keys('fact_membership_activity') }} AS f
INNER JOIN {{ as_now('dim_membership', 'membership_key') }} AS m
    ON
        f.membership_key = m.version_key
        AND m.is_current = TRUE
INNER JOIN {{ source('pub_reference_data', 'dim_date') }} AS d
    ON f.date_key = d.date_key
GROUP BY
    m.program_name,
    m.program_type,
    m.membership_tier,
    d.year,
    d.month_number,
    d.month_name
