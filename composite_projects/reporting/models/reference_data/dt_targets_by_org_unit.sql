{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    F.MEASURE_CATEGORY,
    F.MEASURE_NAME,
    O.ORG_UNIT_NAME,
    O.ORG_UNIT_TYPE,
    P.ORG_UNIT_NAME                AS PARENT_ORG_UNIT_NAME,
    F.PERIOD_TYPE,
    F.PERIOD_START_DATE,
    F.PERIOD_END_DATE,
    F.TARGET_VALUE,
    F.UNIT_OF_MEASURE,
    F.TARGET_DIRECTION
FROM {{ current_keys('fact_target') }} AS F
LEFT JOIN {{ as_now('dim_org_unit', 'org_unit_key') }} AS O
    ON F.ORG_UNIT_KEY = O.VERSION_KEY
LEFT JOIN {{ pub('dim_org_unit') }} AS P
    ON O.PARENT_ORG_UNIT_KEY = P.ORG_UNIT_DURABLE_KEY AND P.IS_CURRENT
