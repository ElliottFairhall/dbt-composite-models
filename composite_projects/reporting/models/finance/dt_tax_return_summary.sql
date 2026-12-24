{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('finance' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    F.RETURN_PERIOD,
    E.LEGAL_ENTITY_NAME,
    T.JURISDICTION,
    C.CURRENCY_CODE,
    SUM(CASE WHEN LOWER(F.TAX_DIRECTION) = 'output' THEN F.TAX_AMOUNT ELSE 0 END) AS OUTPUT_TAX,
    SUM(CASE WHEN LOWER(F.TAX_DIRECTION) = 'input' THEN F.TAX_AMOUNT ELSE 0 END)  AS INPUT_TAX,
    SUM(CASE WHEN LOWER(F.TAX_DIRECTION) = 'output' THEN F.TAX_AMOUNT ELSE 0 END)
    - SUM(CASE WHEN LOWER(F.TAX_DIRECTION) = 'input' THEN F.TAX_AMOUNT ELSE 0 END) AS TAX_OWED
FROM {{ current_keys('fact_tax_transaction') }} AS F
LEFT JOIN {{ as_now('dim_tax_code', 'tax_code_key') }} AS T
    ON F.TAX_CODE_KEY = T.VERSION_KEY
LEFT JOIN {{ as_now('dim_legal_entity', 'legal_entity_key') }} AS E
    ON F.LEGAL_ENTITY_KEY = E.VERSION_KEY
LEFT JOIN {{ as_now('dim_currency', 'currency_key') }} AS C
    ON F.CURRENCY_KEY = C.VERSION_KEY
GROUP BY 1, 2, 3, 4
