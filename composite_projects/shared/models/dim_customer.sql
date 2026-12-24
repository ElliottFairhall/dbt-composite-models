{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_customer'),
    feed('reference_data', 'stg_dim_customer'),
    'customer_key',
    ['customer_id'],
    links=[],
    self_links=[('master_customer_key', ['master_customer_id'])],
    codes=[('lifecycle_stage', 'customer_lifecycle_stage')]
) }}
