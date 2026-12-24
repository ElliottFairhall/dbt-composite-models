{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_vendor'),
    feed('reference_data', 'stg_dim_vendor'),
    'vendor_key',
    ['vendor_id'],
    links=[]
) }}
