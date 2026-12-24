{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_offer'),
    feed('marketing', 'stg_dim_offer'),
    'offer_key',
    ['offer_id'],
    links=[]
) }}
