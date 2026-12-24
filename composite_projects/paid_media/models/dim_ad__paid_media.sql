{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_ad_paid_media'),
    feed('paid_media', 'stg_dim_ad'),
    'ad_key',
    ['ad_id', 'platform'],
    links=[
        {'column': 'campaign_key', 'model': 'dim_ad_campaign', 'domain': 'paid_media', 'ids': ['campaign_id', 'platform'], 'history': true, 'key': 'campaign_key'},
        {'column': 'platform_key', 'model': 'dim_ad_platform', 'domain': 'paid_media', 'ids': ['platform'], 'history': false, 'key': 'platform_key'},
    ]
) }}
