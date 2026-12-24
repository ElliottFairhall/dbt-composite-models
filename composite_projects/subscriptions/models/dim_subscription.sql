{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_subscription'),
    feed('subscriptions', 'stg_dim_subscription'),
    'subscription_key',
    ['subscription_id'],
    links=[
        {'column': 'customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['customer_id'], 'history': true, 'key': 'customer_key'},
        {'column': 'plan_key', 'model': 'dim_subscription_plan', 'domain': 'subscriptions', 'ids': ['plan_id'], 'history': true, 'key': 'plan_key'},
    ],
    codes=[('status', 'subscription_status')]
) }}
