{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('sustainability' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    CAST(DATE_TRUNC('MONTH', F.PERIOD_START_DATE) AS DATE)  AS MONTH_START_DATE,
    L.LOCATION_NAME,
    F.EMISSION_SCOPE,
    SUM(F.ENERGY_KWH)           AS ENERGY_KWH,
    SUM(F.EMISSIONS_TCO2E)      AS EMISSIONS_TCO2E,
    SUM(CASE WHEN F.IS_ESTIMATED THEN F.EMISSIONS_TCO2E ELSE 0 END) AS ESTIMATED_TCO2E
FROM {{ current_keys('fact_emission') }} AS F
LEFT JOIN {{ as_now('dim_location', 'location_key') }} AS L
    ON F.LOCATION_KEY = L.VERSION_KEY
GROUP BY 1, 2, 3
