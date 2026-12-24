-- From sql_scripts/40_ANALYTICS_DB/V033__dynamic_tables_wave1/V01282__DT_LOCATION_TARGETS_MONTHLY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('locations' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH MONTHLY_TARGETS AS (
    SELECT
        DATE_TRUNC('MONTH', EFFECTIVE_START_DATE)                           AS TARGET_MONTH,
        LOCATION_KEY,
        TARGET_TYPE,
        SUM(TARGET_VALUE)                                                   AS TOTAL_TARGET_VALUE,
        AVG(THRESHOLD_LOWER)                                                AS AVG_THRESHOLD_LOWER,
        AVG(THRESHOLD_UPPER)                                                AS AVG_THRESHOLD_UPPER,
        COUNT(LOCATION_TARGET_KEY)                                          AS ACTIVE_TARGET_COUNT,
        MAX(TARGET_CURRENCY_CODE)                                           AS CURRENCY_CODE
    FROM {{ current_keys('fact_location_target') }}
    -- every month's target is kept, past ones too, so that months can be compared and trended
    WHERE TARGET_SUBTYPE = 'Monthly'
    GROUP BY 1, 2, 3
)

SELECT
    MT.TARGET_MONTH,
    MT.LOCATION_KEY,
    DL.LOCATION_ID,
    DL.LOCATION_NAME,
    DL.LOCATION_TYPE,
    DL.BRAND,
    DL.CITY,
    DL.STATE_PROVINCE,
    DL.COUNTRY_CODE,
    DL.REGION,
    DL.DISTRICT,
    DL.LOCATION_TIER,
    DL.IS_ACTIVE                                                            AS LOCATION_IS_ACTIVE,
    DL.ANNUAL_REVENUE_TARGET                                                AS LOCATION_ANNUAL_REVENUE_TARGET,
    MT.TARGET_TYPE,
    MT.TOTAL_TARGET_VALUE,
    MT.AVG_THRESHOLD_LOWER,
    MT.AVG_THRESHOLD_UPPER,
    MT.ACTIVE_TARGET_COUNT,
    MT.CURRENCY_CODE,

    DIV0(
        MT.AVG_THRESHOLD_UPPER - MT.AVG_THRESHOLD_LOWER,
        MT.TOTAL_TARGET_VALUE
    )                                             AS THRESHOLD_BAND_PCT

FROM MONTHLY_TARGETS AS MT
LEFT JOIN {{ as_now('dim_location', 'location_key') }} AS DL
    ON
        MT.LOCATION_KEY = DL.VERSION_KEY
        AND DL.IS_CURRENT = TRUE
