{{ config(materialized='incremental', unique_key='sentiment_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('workforce', 'stg_fact_employee_sentiment'),
    'sentiment_key',
    ['employee_id', 'survey_id', 'date_key'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'employee_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['employee_id'], 'history': true, 'key': 'employee_key'},
        {'column': 'survey_key', 'model': 'dim_survey', 'domain': 'workforce', 'ids': ['survey_id'], 'history': false, 'key': 'survey_key'},
    ],
    event_ts=date_from_key('f.date_key'),
    date_keys=[],
    time_keys=[]
) }}
