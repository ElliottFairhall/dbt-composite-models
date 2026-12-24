{{ config(materialized='incremental', unique_key='organic_performance_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('marketing', 'stg_fact_organic_performance'),
    'organic_performance_key',
    ['organic_record_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[

    ],
    event_ts='f.performance_date',
    date_keys=[('performance_date_key', 'performance_date')],
    time_keys=[]
) }}
