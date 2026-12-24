{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_currency'),
    feed('reference_data', 'stg_dim_currency'),
    'currency_key',
    ['currency_code'],
    links=[]
) }}
