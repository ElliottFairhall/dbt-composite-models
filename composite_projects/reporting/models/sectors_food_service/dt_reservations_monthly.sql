{{ config(
    enabled=var('reporting', true)
        and (var('sectors', none) is none or 'food_service' in var('sectors'))
        and (var('domains', none) is none or ('orders' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    CAST(DATE_TRUNC('MONTH', F.RESERVED_AT) AS DATE) AS MONTH_START_DATE,
    D0.LOCATION_NAME,
    F.BOOKING_CHANNEL,
    COUNT(*) AS RESERVATION_COUNT,
    SUM(F.PARTY_SIZE) AS PARTY_SIZE,
    SUM(CASE WHEN LOWER(F.RESERVATION_STATUS) = 'no_show' THEN 1 ELSE 0 END) AS NO_SHOW_COUNT
FROM {{ current_keys('fact_table_reservation') }} AS F
LEFT JOIN {{ as_now('dim_location', 'location_key') }} AS D0
    ON F.LOCATION_KEY = D0.VERSION_KEY
GROUP BY 1, 2, 3
