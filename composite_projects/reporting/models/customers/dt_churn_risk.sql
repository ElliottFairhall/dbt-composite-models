-- From sql_scripts/30_MODELS_DB/CUSTOMERS/V033__dynamic_tables_wave1/V01392__DT_CHURN_RISK.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('customers' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='4 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH latest_churn_scores AS (
    SELECT
        cs.customer_key,
        cs.score_value,
        cs.score_percentile,
        cs.score_bucket,
        cs.score_date,
        cs.model_version,
        cs.next_best_action,
        cs.is_actionable
    FROM {{ keyed_today(current_keys('fact_customer_score'), 'customer_key', 'dim_customer', 'customer_key') }} AS cs
    WHERE cs.score_type = 'Churn'
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY cs.customer_key
        ORDER BY cs.score_date DESC, cs.customer_score_key ASC
    ) = 1
)

SELECT
    lcs.score_bucket                                                                 AS risk_segment,
    lcs.next_best_action,
    lcs.model_version,
    lcs.score_date,
    COUNT(lcs.customer_key)                                                          AS customer_count,
    AVG(lcs.score_value)                                                             AS avg_churn_score,
    MIN(lcs.score_value)                                                             AS min_churn_score,
    MAX(lcs.score_value)                                                             AS max_churn_score,
    AVG(lcs.score_percentile)                                                        AS avg_percentile,
    SUM(CASE WHEN lcs.is_actionable = TRUE THEN 1 ELSE 0 END)                       AS actionable_customer_count,
    SUM(CASE WHEN lcs.is_actionable = TRUE THEN 1 ELSE 0 END)::FLOAT
    / NULLIF(COUNT(lcs.customer_key), 0)                                         AS actionable_rate
FROM latest_churn_scores AS lcs
GROUP BY
    lcs.score_bucket,
    lcs.next_best_action,
    lcs.model_version,
    lcs.score_date
