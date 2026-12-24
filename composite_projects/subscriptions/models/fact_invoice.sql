{{ config(materialized='incremental', unique_key='invoice_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('subscriptions', 'stg_fact_invoice'),
    'invoice_key',
    ['invoice_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'subscription_key', 'model': 'dim_subscription', 'domain': 'subscriptions', 'ids': ['subscription_id'], 'history': true, 'key': 'subscription_key'},
        {'column': 'customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['customer_id'], 'history': true, 'key': 'customer_key'},
    ],
    event_ts='f.due_date',
    date_keys=[('period_start_key', 'period_start')],
    time_keys=[],
    calculated=[
        ('is_overdue', "(f.status not in ('paid', 'void', 'uncollectible') and f.due_date < current_date)"),
        ('is_paid', "(f.status = 'paid')"),
    ],
    codes=[('status', 'invoice_status'), ('dunning_status', 'dunning_status')]
) }}
