{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('sales_crm' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    CAST(DATE_TRUNC('MONTH', L.CREATED_DATE) AS DATE)                   AS MONTH_START_DATE,
    L.LEAD_SOURCE,
    COUNT(*)                                                            AS LEAD_COUNT,
    SUM(CASE WHEN L.QUALIFIED_DATE IS NOT NULL THEN 1 ELSE 0 END)       AS QUALIFIED_COUNT,
    SUM(CASE WHEN L.CONVERTED_DATE IS NOT NULL THEN 1 ELSE 0 END)       AS CONVERTED_COUNT
FROM {{ pub('dim_lead') }} AS L
WHERE L.IS_CURRENT AND L.LEAD_KEY <> '-1' AND NOT L.IS_DELETED
GROUP BY 1, 2
