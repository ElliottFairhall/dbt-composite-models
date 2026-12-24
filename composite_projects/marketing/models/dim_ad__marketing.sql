{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_ad_marketing'),
    feed('marketing', 'stg_dim_ad'),
    'ad_key',
    ['ad_id', 'platform'],
    links=[
        {'column': 'ad_set_key', 'model': 'dim_ad_set', 'domain': 'marketing', 'ids': ['ad_set_id', 'platform'], 'history': true, 'key': 'ad_set_key'},
        {'column': 'campaign_key', 'model': 'dim_campaign', 'domain': 'reference_data', 'ids': ['campaign_id'], 'history': true, 'key': 'campaign_key'},
        {'column': 'creative_key', 'model': 'dim_creative', 'domain': 'marketing', 'ids': ['creative_id'], 'history': true, 'key': 'creative_key'},
    ]
) }}
