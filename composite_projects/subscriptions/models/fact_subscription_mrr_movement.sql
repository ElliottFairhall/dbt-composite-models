{{ config(materialized='incremental', unique_key='mrr_movement_key', on_schema_change='append_new_columns') }}

{#- event_type is mapped to the subscription_event_type code set first (seeds/reference/code_map.csv). -#}
{%- set movement %}case
        when f.event_type = 'Started' then 'new'
        when f.event_type = 'Cancelled' then 'churn'
        when f.event_type = 'Reactivated' then 'reactivation'
        when f.new_mrr > coalesce(f.previous_mrr, 0) then 'expansion'
        when f.new_mrr < coalesce(f.previous_mrr, 0) then 'contraction'
        else 'other'
    end{% endset %}

{{ fact_model(
    feed('subscriptions', 'stg_fact_subscription_event'),
    'mrr_movement_key',
    ['event_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'subscription_key', 'model': 'dim_subscription', 'domain': 'subscriptions', 'ids': ['subscription_id'], 'history': true, 'key': 'subscription_key'},
        {'column': 'plan_key', 'model': 'dim_subscription_plan', 'domain': 'subscriptions', 'ids': ['new_plan_id'], 'history': true, 'key': 'plan_key'},
    ],
    event_ts='f.event_timestamp',
    date_keys=[('date_key', 'event_timestamp')],
    calculated=[
        ('movement_type', movement),
        ('mrr_amount', 'f.new_mrr - coalesce(f.previous_mrr, 0)'),
    ],
    codes=[('event_type', 'subscription_event_type')]
) }}
