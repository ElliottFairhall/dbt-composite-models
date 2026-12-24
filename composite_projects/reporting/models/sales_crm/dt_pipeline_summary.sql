-- From sql_scripts/30_MODELS_DB/SALES_CRM/V033__dynamic_tables_wave1/V01384__DT_PIPELINE_SUMMARY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('sales_crm' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='30 minutes',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

-- Amounts are in the reporting currency at the average rate of the snapshot day.
WITH latest_snapshot AS (
    SELECT MAX(snapshot_date_key) AS max_date_key
    FROM {{ current_keys('fact_pipeline_snapshot_daily') }}
),

latest AS (
    SELECT
        f.snapshot_key,
        f.stage_key,
        f.amount * {{ fx_rate('FX', "COALESCE(f.CURRENCY_CODE, " ~ reporting_currency() ~ ")") }}          AS amount,
        f.weighted_amount * {{ fx_rate('FX', "COALESCE(f.CURRENCY_CODE, " ~ reporting_currency() ~ ")") }} AS weighted_amount
    FROM {{ current_keys('fact_pipeline_snapshot_daily') }} AS f
    INNER JOIN latest_snapshot AS ls
        ON f.snapshot_date_key = ls.max_date_key
    {{ fx_join('FX', "COALESCE(f.CURRENCY_CODE, " ~ reporting_currency() ~ ")", 'f.SNAPSHOT_DATE', 'Average') }}
)

SELECT
    f.stage_key,
    COALESCE(s.stage_name, 'Unknown stage') AS stage_name,
    s.stage_order,
    s.default_probability_pct,
    COUNT(f.snapshot_key)      AS opportunity_count,
    SUM(f.amount)              AS total_amount,
    SUM(f.weighted_amount)     AS total_weighted_amount,
    AVG(f.amount)              AS avg_amount_per_opportunity
FROM latest AS f
-- an opportunity at a stage we do not know is still in the pipeline
LEFT JOIN {{ source('pub_sales_crm', 'dim_opportunity_stage') }} AS s
    ON f.stage_key = s.opportunity_stage_key
GROUP BY
    f.stage_key,
    COALESCE(s.stage_name, 'Unknown stage'),
    s.stage_order,
    s.default_probability_pct
