{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_promotion'),
    feed('marketing', 'stg_dim_promotion'),
    'promotion_key',
    ['promotion_id'],
    links=[
        {'column': 'channel_key', 'model': 'dim_channel', 'domain': 'reference_data', 'ids': ['channel_id'], 'history': false, 'key': 'channel_key'},
    ]
) }}
