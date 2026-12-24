{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('workforce' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    CAST(DATE_TRUNC('MONTH', F.EFFECTIVE_DATE) AS DATE)                             AS MONTH_START_DATE,
    CASE
        WHEN LOWER(F.CHANGE_TYPE) = 'leaver' THEN F.PREVIOUS_DEPARTMENT
        ELSE F.NEW_DEPARTMENT
    END                                                                             AS DEPARTMENT,
    SUM(CASE WHEN LOWER(F.CHANGE_TYPE) = 'joiner' THEN 1 ELSE 0 END)                AS JOINER_COUNT,
    SUM(CASE WHEN LOWER(F.CHANGE_TYPE) = 'leaver' THEN 1 ELSE 0 END)                AS LEAVER_COUNT,
    SUM(CASE WHEN LOWER(F.CHANGE_TYPE) = 'leaver' AND F.IS_VOLUNTARY THEN 1 ELSE 0 END)
        AS VOLUNTARY_LEAVER_COUNT,
    SUM(CASE WHEN LOWER(F.CHANGE_TYPE) = 'promotion' THEN 1 ELSE 0 END)             AS PROMOTION_COUNT,
    SUM(CASE WHEN LOWER(F.CHANGE_TYPE) = 'transfer' THEN 1 ELSE 0 END)              AS TRANSFER_COUNT
FROM {{ current_keys('fact_employee_change') }} AS F
GROUP BY 1, 2
