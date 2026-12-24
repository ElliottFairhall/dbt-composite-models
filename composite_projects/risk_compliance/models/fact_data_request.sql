{{ config(materialized='incremental', unique_key='data_request_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('risk_compliance', 'stg_fact_data_request'),
    'data_request_key',
    ['data_request_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['customer_id'], 'history': true, 'key': 'customer_key'},
    ],
    event_ts='f.received_date',
    date_keys=[('received_date_key', 'received_date'), ('due_date_key', 'due_date'), ('completed_date_key', 'completed_date')],
    time_keys=[]
) }}
