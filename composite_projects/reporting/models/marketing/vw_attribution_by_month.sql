-- Sales beside ad spend and views by month and currency. Spend and views name no person, so this
-- comparison is an estimate by period; only attributed_revenue is linked to a click.
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('marketing' in var('domains') and 'orders' in var('domains') and 'reference_data' in var('domains'))),
    materialized='view'
) }}

WITH sales AS (
    SELECT
        DATE_TRUNC('month', ordered_at) AS month_start,
        currency_code,
        COUNT(*) AS orders,
        SUM(revenue) AS revenue,
        SUM(CASE WHEN attribution_status = 'campaign_click' THEN revenue ELSE 0 END) AS attributed_revenue
    FROM {{ ref('vw_order_attribution') }}
    GROUP BY 1, 2
),

spend AS (
    SELECT
        DATE_TRUNC('month', performance_date) AS month_start,
        currency_code,
        SUM(spend_amount) AS ad_spend,
        SUM(impressions) AS impressions,
        SUM(clicks) AS ad_clicks
    FROM {{ live('fact_ad_performance_daily__marketing') }} AS a
    GROUP BY 1, 2
)

SELECT
    CAST(COALESCE(s.month_start, p.month_start) AS DATE) AS month_start,
    COALESCE(s.currency_code, p.currency_code) AS currency_code,
    COALESCE(s.orders, 0) AS orders,
    COALESCE(s.revenue, 0) AS revenue,
    COALESCE(s.attributed_revenue, 0) AS attributed_revenue,
    COALESCE(s.revenue, 0) - COALESCE(s.attributed_revenue, 0) AS unattributed_revenue,
    COALESCE(p.ad_spend, 0) AS ad_spend,
    COALESCE(p.impressions, 0) AS impressions,
    COALESCE(p.ad_clicks, 0) AS ad_clicks,
    'estimate' AS spend_comparison_basis
FROM sales AS s
FULL OUTER JOIN spend AS p
    ON p.month_start = s.month_start AND p.currency_code = s.currency_code
