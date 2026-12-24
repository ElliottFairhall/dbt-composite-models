{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_audience'),
    feed('marketing', 'stg_dim_audience'),
    'audience_key',
    ['audience_id', 'platform'],
    links=[
        {'column': 'ad_account_key', 'model': 'dim_ad_account__marketing', 'domain': 'marketing', 'ids': ['ad_account_id', 'platform'], 'history': true, 'key': 'ad_account_key'},
    ],
    self_links=[('source_audience_key', ['source_audience_id', 'platform'])]
) }}
