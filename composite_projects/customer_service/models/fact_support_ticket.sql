{{ config(materialized='incremental', unique_key='support_ticket_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('customer_service', 'stg_fact_support_ticket'),
    'support_ticket_key',
    ['source_system', 'ticket_id'],
    'load_timestamp desc, last_update_timestamp desc',
    links=[
        {'column': 'customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['customer_id'], 'history': true, 'key': 'customer_key'},
        {'column': 'assigned_agent_key', 'model': 'dim_agent', 'domain': 'customer_service', 'ids': ['assigned_agent_id'], 'history': true, 'key': 'agent_key'},
        {'column': 'created_by_agent_key', 'model': 'dim_agent', 'domain': 'customer_service', 'ids': ['created_by_agent_id'], 'history': true, 'key': 'agent_key'},
        {'column': 'category_key', 'model': 'dim_ticket_category', 'domain': 'customer_service', 'ids': ['category_id'], 'history': false, 'key': 'ticket_category_key'},
        {'column': 'escalated_to_agent_key', 'model': 'dim_agent', 'domain': 'customer_service', 'ids': ['escalated_to_agent_id'], 'history': true, 'key': 'agent_key'},
        {'column': 'product_key', 'model': 'dim_product', 'domain': 'products', 'ids': ['product_id'], 'history': true, 'key': 'product_key'},
    ],
    event_ts='f.created_timestamp',
    date_keys=[('created_date_key', 'created_timestamp'), ('first_response_date_key', 'first_response_timestamp'), ('solved_date_key', 'solved_timestamp'), ('closed_date_key', 'closed_timestamp')],
    time_keys=[('created_time_key', 'created_timestamp')],
    codes=[('status', 'ticket_status'), ('priority', 'ticket_priority')]
) }}
