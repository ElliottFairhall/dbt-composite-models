{{ config(materialized='incremental', unique_key='feedback_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('marketing', 'stg_fact_customer_feedback'),
    'feedback_key',
    ['customer_id', 'date_key', 'feedback_source', 'feedback_type'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['customer_id'], 'history': true, 'key': 'customer_key'},
        {'column': 'channel_key', 'model': 'dim_channel', 'domain': 'reference_data', 'ids': ['channel_id'], 'history': false, 'key': 'channel_key'},
        {'fact': true, 'column': 'interaction_key', 'model': 'fact_customer_interaction', 'domain': 'customer_service', 'ids': ['source_system', 'interaction_id'], 'history': false, 'key': 'interaction_key'},
        {'column': 'campaign_key', 'model': 'dim_campaign', 'domain': 'reference_data', 'ids': ['campaign_id'], 'history': true, 'key': 'campaign_key'},
        {'column': 'promotion_key', 'model': 'dim_promotion', 'domain': 'reference_data', 'ids': ['promotion_id'], 'history': true, 'key': 'promotion_key'},
        {'column': 'offer_key', 'model': 'dim_offer', 'domain': 'marketing', 'ids': ['offer_id'], 'history': true, 'key': 'offer_key'},
    ],
    event_ts='f.follow_up_due_date',
    date_keys=[],
    time_keys=[]
) }}
