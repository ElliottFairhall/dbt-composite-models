{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('products' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    F.PRICE_LIST_ID,
    F.PRICE_LIST_NAME,
    P.PRODUCT_NAME,
    F.MINIMUM_QUANTITY,
    C.CURRENCY_CODE,
    F.UNIT_PRICE,
    F.VALID_FROM_DATE,
    F.VALID_TO_DATE
FROM {{ current_keys('fact_price') }} AS F
LEFT JOIN {{ as_now('dim_product', 'product_key') }} AS P
    ON F.PRODUCT_KEY = P.VERSION_KEY
LEFT JOIN {{ as_now('dim_currency', 'currency_key') }} AS C
    ON F.CURRENCY_KEY = C.VERSION_KEY
WHERE
    F.VALID_FROM_DATE <= CURRENT_DATE()
    AND COALESCE(F.VALID_TO_DATE, CAST('9999-12-31' AS DATE)) >= CURRENT_DATE()
