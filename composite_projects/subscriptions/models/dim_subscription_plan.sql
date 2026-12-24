{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_subscription_plan'),
    feed('subscriptions', 'stg_dim_subscription_plan'),
    'plan_key',
    ['plan_id'],
    links=[]
) }}
