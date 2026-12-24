{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('sales_crm' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    T.TERRITORY_NAME,
    T.REGION,
    O.CURRENCY_CODE,
    SUM(CASE WHEN O.IS_CLOSED THEN 0 ELSE 1 END)        AS OPEN_COUNT,
    SUM(CASE WHEN O.IS_CLOSED THEN 0 ELSE O.AMOUNT END) AS OPEN_AMOUNT,
    SUM(CASE WHEN O.IS_WON THEN O.AMOUNT ELSE 0 END)    AS WON_AMOUNT
FROM {{ pub('dim_opportunity') }} AS O
LEFT JOIN {{ as_now('dim_account', 'account_key') }} AS A
    ON O.ACCOUNT_KEY = A.VERSION_KEY
LEFT JOIN {{ as_now('dim_territory', 'territory_key') }} AS T
    ON A.TERRITORY_KEY = T.VERSION_KEY
WHERE O.IS_CURRENT AND O.OPPORTUNITY_KEY <> '-1' AND NOT O.IS_DELETED
GROUP BY 1, 2, 3
