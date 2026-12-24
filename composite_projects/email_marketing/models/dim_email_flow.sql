{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_email_flow'),
    feed('email_marketing', 'stg_dim_email_flow'),
    'flow_key',
    ['flow_id', 'source_system'],
    links=[]
) }}
