{{ config(materialized='incremental', unique_key='list_snapshot_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('email_marketing', 'stg_fact_list_snapshot'),
    'list_snapshot_key',
    ['list_id', 'snapshot_date', 'source_system'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'list_key', 'model': 'dim_email_list', 'domain': 'email_marketing', 'ids': ['list_id', 'source_system'], 'history': false, 'key': 'list_key'},
    ],
    date_keys=[('date_key', 'snapshot_date')],
    calculated=[
        ('net_subscriber_change', 'f.new_subscribers - f.unsubscribes - f.bounces - f.cleaned_count'),
    ]
) }}
