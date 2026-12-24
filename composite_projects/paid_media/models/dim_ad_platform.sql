{{ config(materialized='table') }}

-- A fixed list, as SP_LOAD_DIM_AD_PLATFORM seeds it. Add a platform here.
{%- set platforms = [
    ('facebook', 'Facebook Ads', 'social'),
    ('google', 'Google Ads', 'search'),
    ('linkedin', 'LinkedIn Ads', 'social'),
    ('tiktok', 'TikTok Ads', 'social'),
    ('microsoft', 'Microsoft Ads', 'search'),
    ('pinterest', 'Pinterest Ads', 'social'),
    ('reddit', 'Reddit Ads', 'social'),
    ('apple_search', 'Apple Search Ads', 'search'),
] %}

{%- for platform, display_name, category in platforms %}
    select
        {{ business_key(["'" ~ platform ~ "'"]) }} as platform_key,
        '{{ platform }}' as platform,
        '{{ display_name }}' as platform_display_name,
        '{{ category }}' as platform_category,
        true as is_active
    union all
{%- endfor %}
select
    '-1',
    null,
    null,
    null,
    null
