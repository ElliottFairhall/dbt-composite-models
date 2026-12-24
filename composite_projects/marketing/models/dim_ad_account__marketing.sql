{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_ad_account_marketing'),
    feed('marketing', 'stg_dim_ad_account'),
    'ad_account_key',
    ['ad_account_id', 'platform'],
    links=[]
) }}
