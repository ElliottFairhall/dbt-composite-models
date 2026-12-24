{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_membership'),
    feed('customers', 'stg_dim_membership'),
    'membership_key',
    ['membership_id'],
    links=[
        {'column': 'customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['customer_id'], 'history': true, 'key': 'customer_key'},
    ],
    codes=[('membership_status', 'membership_status')]
) }}
