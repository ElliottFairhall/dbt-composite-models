-- From sql_scripts/30_MODELS_DB/REFERENCE_DATA/V039__views_wave1/V00323__VW_BUSINESS_UNIT_HIERARCHY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('reference_data' in var('domains'))),
    materialized='view'
) }}

-- Business units with their parent and where they sit: level 1 is a unit with no parent we know of, and
-- the path runs from the top unit to this one. Units that loop back on themselves have no level.
WITH RECURSIVE units AS (
    -- the unknown member is not a unit
    SELECT * FROM {{ live('dim_business_unit') }}
    WHERE business_unit_key <> '-1'
),

tree AS (
    SELECT
        u.business_unit_id,
        1 AS hierarchy_level,
        CAST(u.business_unit_name AS VARCHAR) AS hierarchy_path
    FROM units AS u
    LEFT JOIN units AS p
        ON u.parent_business_unit_id = p.business_unit_id
    WHERE p.business_unit_id IS NULL
    UNION ALL
    SELECT
        c.business_unit_id,
        t.hierarchy_level + 1,
        t.hierarchy_path || ' > ' || c.business_unit_name
    FROM units AS c
    INNER JOIN tree AS t
        ON c.parent_business_unit_id = t.business_unit_id
    WHERE t.hierarchy_level < 20
)

SELECT
    child.business_unit_key,
    child.business_unit_id,
    child.business_unit_name,
    child.business_segment,
    child.domain,
    child.region,
    child.owner_name,
    child.owner_email,
    parent.business_unit_id AS parent_business_unit_id,
    parent.business_unit_name AS parent_business_unit_name,
    parent.domain AS parent_domain,
    child.is_active,
    child.start_date,
    child.end_date,
    tree.hierarchy_level,
    tree.hierarchy_path
FROM units AS child
LEFT JOIN units AS parent
    ON child.parent_business_unit_id = parent.business_unit_id
LEFT JOIN tree AS tree
    ON tree.business_unit_id = child.business_unit_id
