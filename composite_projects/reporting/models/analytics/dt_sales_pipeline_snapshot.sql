-- From sql_scripts/40_ANALYTICS_DB/V033__dynamic_tables_wave1/V00703__DT_SALES_PIPELINE_SNAPSHOT.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('sales_crm' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH DAILY_PIPELINE AS (
    SELECT
        F.SNAPSHOT_DATE AS REPORT_DATE,
        SUM(CASE WHEN F.IS_OPEN = TRUE THEN F.AMOUNT * {{ fx_rate('FX', "COALESCE(F.CURRENCY_CODE, " ~ reporting_currency() ~ ")") }} ELSE 0 END)
            AS OPEN_PIPELINE_VALUE,
        COUNT(CASE WHEN F.IS_OPEN = TRUE THEN 1 END) AS OPEN_OPPORTUNITY_COUNT,
        SUM(CASE WHEN F.IS_WON = TRUE THEN F.AMOUNT * {{ fx_rate('FX', "COALESCE(F.CURRENCY_CODE, " ~ reporting_currency() ~ ")") }} ELSE 0 END)
            AS WON_REVENUE_CUMULATIVE,
        COUNT(CASE WHEN F.IS_WON = TRUE THEN 1 END) AS WON_DEALS_CUMULATIVE,
        COUNT(CASE WHEN F.IS_CLOSED = TRUE THEN 1 END) AS CLOSED_DEALS_CUMULATIVE
    FROM {{ current_keys('fact_pipeline_snapshot_daily') }} AS F
    {{ fx_join('FX', "COALESCE(F.CURRENCY_CODE, " ~ reporting_currency() ~ ")", 'F.SNAPSHOT_DATE', 'Average') }}
    GROUP BY 1
)

SELECT
    REPORT_DATE,
    OPEN_PIPELINE_VALUE,
    OPEN_OPPORTUNITY_COUNT,
    DIV0(OPEN_PIPELINE_VALUE, OPEN_OPPORTUNITY_COUNT) AS AVG_OPEN_DEAL_SIZE,

    DIV0(WON_DEALS_CUMULATIVE, CLOSED_DEALS_CUMULATIVE) AS CUMULATIVE_WIN_RATE,

    DIV0(OPEN_PIPELINE_VALUE, 1000000) AS PIPELINE_COVERAGE_RATIO_VS_1M_TARGET

FROM DAILY_PIPELINE
