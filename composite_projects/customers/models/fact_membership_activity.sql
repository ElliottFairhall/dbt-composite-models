{{ config(materialized='incremental', unique_key='membership_activity_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('customers', 'stg_fact_membership_activity'),
    'membership_activity_key',
    ['membership_id', 'customer_id', 'date_key', 'activity_type'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'membership_key', 'model': 'dim_membership', 'domain': 'customers', 'ids': ['membership_id'], 'history': true, 'key': 'membership_key'},
        {'column': 'customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['customer_id'], 'history': true, 'key': 'customer_key'},
        {'column': 'promotion_key', 'model': 'dim_promotion', 'domain': 'reference_data', 'ids': ['promotion_id'], 'history': true, 'key': 'promotion_key'},
    ],
    event_ts=date_from_key('f.date_key'),
    date_keys=[],
    time_keys=[],
    codes=[('activity_type', 'loyalty_activity_type')]
) }}
