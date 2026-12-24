-- New report: fixed asset roll-forward by legal entity, depreciation book, period and asset class:
-- cost, depreciation charge, accumulated depreciation, impairment, net book value and disposals.
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('finance' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    f.legal_entity_key,
    e.legal_entity_name,
    f.depreciation_book,
    f.fiscal_year,
    f.fiscal_period,
    f.period_end_date,
    a.asset_class,
    f.currency_code,
    COUNT(DISTINCT a.fixed_asset_durable_key)                                  AS asset_count,
    SUM(f.cost_basis)                                                          AS cost_basis,
    SUM(f.depreciation_amount)                                                 AS depreciation_charge,
    SUM(f.accumulated_depreciation)                                            AS accumulated_depreciation,
    SUM(f.impairment_amount)                                                   AS impairment,
    SUM(f.revaluation_amount)                                                  AS revaluation,
    SUM(f.net_book_value)                                                      AS net_book_value,
    SUM(CASE WHEN f.is_disposed_in_period THEN 1 ELSE 0 END)                   AS disposal_count,
    SUM(f.disposal_gain_loss)                                                  AS disposal_gain_loss,
    SUM(CASE WHEN f.net_book_value <= COALESCE(a.salvage_value, 0) THEN 1 ELSE 0 END) AS fully_depreciated_count
FROM {{ current_keys('fact_asset_depreciation') }} AS f
INNER JOIN {{ current_keys('dim_fixed_asset') }} AS a
    ON f.fixed_asset_key = a.fixed_asset_key
LEFT JOIN {{ current_keys('dim_legal_entity') }} AS e
    ON f.legal_entity_key = e.legal_entity_key
GROUP BY
    f.legal_entity_key,
    e.legal_entity_name,
    f.depreciation_book,
    f.fiscal_year,
    f.fiscal_period,
    f.period_end_date,
    a.asset_class,
    f.currency_code
