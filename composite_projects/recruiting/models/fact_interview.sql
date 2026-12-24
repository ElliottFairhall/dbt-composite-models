{{ config(materialized='incremental', unique_key='interview_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('recruiting', 'stg_fact_interview'),
    'interview_key',
    ['interview_id', 'source_system'],
    'stg_loaded_at desc',
    links=[
        {'fact': true, 'column': 'application_key', 'model': 'fact_application', 'domain': 'recruiting', 'ids': ['application_id', 'source_system'], 'history': false, 'key': 'application_key'},
        {'column': 'candidate_key', 'model': 'dim_candidate', 'domain': 'recruiting', 'ids': ['candidate_id', 'source_system'], 'history': false, 'key': 'candidate_key'},
        {'column': 'job_key', 'model': 'dim_job_opening', 'domain': 'recruiting', 'ids': ['job_id', 'source_system'], 'history': false, 'key': 'job_key'},
    ],
    event_ts=none,
    date_keys=[('scheduled_date_key', 'scheduled_at')],
    time_keys=[],
    load_column='stg_loaded_at',
    calculated=[
        ('is_completed', "(f.status = 'completed')"),
        ('is_no_show', "(f.status = 'no_show')"),
        ('is_positive_recommendation', "(f.recommendation in ('strong_yes', 'yes'))"),
    ],
    codes=[('status', 'interview_status'), ('recommendation', 'interview_recommendation')]
) }}
