{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_creative'),
    feed('marketing', 'stg_dim_creative'),
    'creative_key',
    ['creative_id'],
    links=[
        {'column': 'campaign_key', 'model': 'dim_campaign', 'domain': 'reference_data', 'ids': ['campaign_id'], 'history': true, 'key': 'campaign_key'},
    ]
) }}
