-- Which customer each web session belongs to, by shared ID. A signed-in session is linked directly.
-- An earlier anonymous session on the same browser joins only when all of its events carry analytics
-- consent, the browser has only ever signed in as one customer and the device is not shared.
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('marketing' in var('domains') and 'orders' in var('domains') and 'reference_data' in var('domains'))),
    materialized='view'
) }}

WITH sessions AS (
    SELECT
        s.session_id,
        s.web_property_id,
        s.user_pseudo_id,
        s.device_id,
        s.campaign_id,
        s.session_start_timestamp,
        ids.unified_customer_id
    FROM {{ live('fact_web_session') }} AS s
    LEFT JOIN {{ unified_customers_by_id() }} AS ids ON ids.customer_id = s.customer_id
),

consented AS (
    SELECT
        session_id,
        web_property_id
    FROM {{ live('fact_web_event') }} AS e
    WHERE analytics_storage_status IS NOT NULL
    GROUP BY session_id, web_property_id
    HAVING SUM(CASE WHEN LOWER(analytics_storage_status) IN (
        '{{ var('consent_granted_values') | join("', '") }}'
    ) THEN 0 ELSE 1 END) = 0
),

one_customer_browsers AS (
    SELECT
        user_pseudo_id,
        MIN(unified_customer_id) AS unified_customer_id,
        MIN(session_start_timestamp) AS first_signed_in_at
    FROM sessions
    WHERE unified_customer_id IS NOT NULL AND user_pseudo_id IS NOT NULL
    GROUP BY user_pseudo_id
    HAVING COUNT(DISTINCT unified_customer_id) = 1
),

shared_devices AS (
    SELECT device_id FROM {{ live('dim_device') }} AS d
    WHERE is_shared
)

SELECT
    s.session_id,
    s.web_property_id,
    s.user_pseudo_id,
    s.session_start_timestamp,
    s.campaign_id,
    COALESCE(
        s.unified_customer_id,
        CASE
            WHEN c.session_id IS NOT NULL AND sd.device_id IS NULL
                THEN b.unified_customer_id
        END
    ) AS unified_customer_id,
    CASE
        WHEN s.unified_customer_id IS NOT NULL THEN 'signed_in'
        WHEN
            b.unified_customer_id IS NOT NULL AND c.session_id IS NOT NULL
            AND sd.device_id IS NULL THEN 'same_browser_with_consent'
        ELSE 'not_linked'
    END AS link_method
FROM sessions AS s
LEFT JOIN consented AS c
    ON c.session_id = s.session_id AND c.web_property_id = s.web_property_id
LEFT JOIN one_customer_browsers AS b
    ON
        b.user_pseudo_id = s.user_pseudo_id
        AND s.session_start_timestamp < b.first_signed_in_at
LEFT JOIN shared_devices AS sd ON sd.device_id = s.device_id
