{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_shift'),
    feed('workforce', 'stg_dim_shift'),
    'shift_key',
    ['shift_id'],
    links=[]
) }}
