-- One row per order: the campaign click that takes the credit (the last within the window before the
-- order) and the first in that window. An order with no known customer or no click stays
-- unattributed; buying while a campaign ran earns it nothing.
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('marketing' in var('domains') and 'orders' in var('domains') and 'reference_data' in var('domains'))),
    materialized='view'
) }}

WITH orders AS (
    SELECT
        order_id,
        MAX(customer_id) AS customer_id,
        MIN(order_timestamp) AS ordered_at,
        MAX(currency_code) AS currency_code,
        COALESCE(SUM(line_total_amount - COALESCE(line_tax_amount, 0)), 0) AS revenue
    FROM {{ not_cancelled(live('fact_order')) }} AS o
    GROUP BY order_id
),

clicks AS (
    SELECT
        unified_customer_id,
        session_start_timestamp AS clicked_at,
        campaign_id,
        link_method
    FROM {{ ref('vw_session_customer') }}
    WHERE campaign_id IS NOT NULL AND unified_customer_id IS NOT NULL
    UNION ALL
    SELECT
        ids.unified_customer_id,
        t.touchpoint_timestamp,
        t.campaign_id,
        'touchpoint'
    FROM {{ live('fact_attribution_touchpoint') }} AS t
    INNER JOIN {{ unified_customers_by_id() }} AS ids ON ids.customer_id = t.customer_id
    WHERE t.campaign_id IS NOT NULL AND LOWER(t.interaction_type) = 'click'
),

in_window AS (
    SELECT
        o.order_id,
        k.clicked_at,
        k.campaign_id,
        k.link_method,
        ROW_NUMBER() OVER (
            PARTITION BY o.order_id
            ORDER BY k.clicked_at DESC, k.campaign_id ASC, k.link_method ASC
        ) AS from_last,
        ROW_NUMBER() OVER (
            PARTITION BY o.order_id
            ORDER BY k.clicked_at, k.campaign_id, k.link_method
        ) AS from_first,
        COUNT(*) OVER (PARTITION BY o.order_id) AS clicks
    FROM orders AS o
    INNER JOIN {{ unified_customers_by_id() }} AS ids ON ids.customer_id = o.customer_id
    INNER JOIN clicks AS k
        ON
            k.unified_customer_id = ids.unified_customer_id
            AND k.clicked_at <= o.ordered_at
            AND k.clicked_at >= DATEADD('day', -{{ var('attribution_window_days') }}, o.ordered_at)
)

SELECT
    o.order_id,
    o.ordered_at,
    o.currency_code,
    o.revenue,
    ids.unified_customer_id,
    CASE
        WHEN last_click.order_id IS NOT NULL THEN 'campaign_click'
        WHEN ids.unified_customer_id IS NULL THEN 'no_known_customer'
        ELSE 'no_click_in_window'
    END AS attribution_status,
    last_click.campaign_id,
    last_click.clicked_at AS last_clicked_at,
    last_click.link_method,
    first_click.campaign_id AS first_campaign_id,
    first_click.clicked_at AS first_clicked_at,
    COALESCE(last_click.clicks, 0) AS clicks_in_window
FROM orders AS o
LEFT JOIN {{ unified_customers_by_id() }} AS ids ON ids.customer_id = o.customer_id
LEFT JOIN in_window AS last_click
    ON last_click.order_id = o.order_id AND last_click.from_last = 1
LEFT JOIN in_window AS first_click
    ON first_click.order_id = o.order_id AND first_click.from_first = 1
