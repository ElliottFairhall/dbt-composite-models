{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_ad_set'),
    feed('marketing', 'stg_dim_ad_set'),
    'ad_set_key',
    ['ad_set_id', 'platform'],
    links=[
        {'column': 'campaign_key', 'model': 'dim_campaign', 'domain': 'reference_data', 'ids': ['campaign_id'], 'history': true, 'key': 'campaign_key'},
        {'column': 'ad_account_key', 'model': 'dim_ad_account__marketing', 'domain': 'marketing', 'ids': ['ad_account_id', 'platform'], 'history': true, 'key': 'ad_account_key'},
    ]
) }}
