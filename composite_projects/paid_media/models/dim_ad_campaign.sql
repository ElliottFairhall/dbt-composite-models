{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_ad_campaign'),
    feed('paid_media', 'stg_dim_ad_campaign'),
    'campaign_key',
    ['campaign_id', 'platform'],
    links=[
        {'column': 'account_key', 'model': 'dim_ad_account__paid_media', 'domain': 'paid_media', 'ids': ['account_id', 'platform'], 'history': true, 'key': 'account_key'},
        {'column': 'platform_key', 'model': 'dim_ad_platform', 'domain': 'paid_media', 'ids': ['platform'], 'history': false, 'key': 'platform_key'},
    ]
) }}
