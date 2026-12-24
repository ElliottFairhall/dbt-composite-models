-- From sql_scripts/30_MODELS_DB/PRODUCTS/V033__dynamic_tables_wave1/V01388__DT_INVENTORY_STATUS.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('products' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

-- each shop's latest count of each product, not only those counted on the latest day of all
WITH latest_count AS (
    SELECT *
    FROM {{ current_keys('fact_inventory') }}
    QUALIFY ROW_NUMBER() OVER (PARTITION BY product_key, location_key ORDER BY date_key DESC, inventory_key ASC) = 1
)

SELECT
    p.product_key,
    p.product_id,
    p.product_name,
    p.category_level_1,
    p.product_type,
    p.is_active                                AS product_is_active,
    l.location_key,
    l.location_name,
    l.region,
    i.snapshot_date,
    i.stock_status,
    i.ending_inventory_qty                     AS current_quantity,
    i.ending_inventory_value                   AS current_value,
    i.unit_cost,
    i.reorder_point,
    i.reorder_quantity,
    i.is_below_reorder_point,
    i.is_out_of_stock,
    i.days_of_supply,
    i.sold_qty                                 AS last_day_sold_qty,
    i.waste_qty                                AS last_day_waste_qty,
    i.received_qty                             AS last_day_received_qty
FROM latest_count AS i
INNER JOIN {{ as_now('dim_product', 'product_key') }} AS p
    ON
        i.product_key = p.version_key
        AND p.is_current = TRUE
INNER JOIN {{ as_now('dim_location', 'location_key') }} AS l
    ON
        i.location_key = l.version_key
        AND l.is_current = TRUE
