{{ config(materialized='incremental', unique_key='ticket_message_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('customer_service', 'stg_fact_ticket_message'),
    'ticket_message_key',
    ['source_system', 'message_id'],
    'load_timestamp desc, message_timestamp desc',
    links=[
        {'fact': true, 'column': 'support_ticket_key', 'model': 'fact_support_ticket', 'domain': 'customer_service', 'ids': ['source_system', 'ticket_id'], 'history': false, 'key': 'support_ticket_key'},
        {'column': 'author_agent_key', 'model': 'dim_agent', 'domain': 'customer_service', 'ids': ['author_agent_id'], 'history': true, 'key': 'agent_key'},
        {'column': 'author_customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['author_customer_id'], 'history': true, 'key': 'customer_key'},
    ],
    event_ts='f.message_timestamp',
    date_keys=[('message_date_key', 'message_timestamp')],
    time_keys=[('message_time_key', 'message_timestamp')]
) }}
