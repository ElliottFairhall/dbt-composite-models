-- From sql_scripts/30_MODELS_DB/SUPPLY_CHAIN/V033__dynamic_tables_wave1/V01379__DT_INVENTORY_VS_ORDERS.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('products' in var('domains') and 'reference_data' in var('domains') and 'supply_chain' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

-- Each place's latest count, whichever day that was, against what is still to arrive: the ordered
-- quantity less what has come in (accepted or rejected) on lines not cancelled or closed.
WITH current_inventory AS (
    SELECT
        i.product_key,
        i.location_key,
        i.ending_inventory_qty          AS quantity_on_hand,
        0                               AS quantity_allocated,
        i.ending_inventory_qty          AS quantity_available,
        i.reorder_point                 AS reorder_level,
        i.days_of_supply                AS days_supply
    FROM {{ current_keys('fact_inventory') }} AS i
    QUALIFY ROW_NUMBER() OVER (PARTITION BY i.product_key, i.location_key ORDER BY i.date_key DESC) = 1
),

received AS (
    SELECT
        purchase_order_id,
        purchase_order_line_number,
        SUM(received_quantity) + SUM(quantity_rejected) AS arrived_qty
    FROM {{ current_keys('fact_receiving') }}
    GROUP BY purchase_order_id, purchase_order_line_number
),

inbound_po AS (
    SELECT
        f.product_key,
        f.location_key,
        SUM(GREATEST(f.order_quantity - COALESCE(r.arrived_qty, 0), 0)) AS inbound_quantity
    FROM {{ current_keys('fact_purchase_order') }} AS f
    LEFT JOIN received AS r
        ON
            r.purchase_order_id = f.purchase_order_id
            AND r.purchase_order_line_number = f.purchase_order_line_number
    WHERE f.status NOT IN ('Cancelled', 'Closed')
    GROUP BY f.product_key, f.location_key
)

SELECT
    ci.product_key,
    COALESCE(p.product_name, 'Unknown product') AS product_name,
    p.category_level_1                     AS category,
    ci.location_key,
    COALESCE(l.location_name, 'Unknown location') AS location_name,
    l.location_type,
    ci.quantity_on_hand,
    ci.quantity_allocated,
    ci.quantity_available,
    ci.reorder_level,
    ci.days_supply,
    COALESCE(po.inbound_quantity, 0)                     AS inbound_quantity,
    ci.quantity_available + COALESCE(po.inbound_quantity, 0) AS total_available
FROM current_inventory AS ci
LEFT JOIN {{ source('pub_products', 'dim_product') }} AS p
    ON ci.product_key = p.product_key
LEFT JOIN {{ current_keys('dim_location') }} AS l
    ON ci.location_key = l.location_key
LEFT JOIN inbound_po AS po
    ON
        ci.product_key = po.product_key
        AND ci.location_key = po.location_key
