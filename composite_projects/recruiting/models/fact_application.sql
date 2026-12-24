{{ config(materialized='incremental', unique_key='application_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('recruiting', 'stg_fact_application'),
    'application_key',
    ['application_id', 'source_system'],
    'stg_loaded_at desc',
    links=[
        {'column': 'job_key', 'model': 'dim_job_opening', 'domain': 'recruiting', 'ids': ['job_id', 'source_system'], 'history': false, 'key': 'job_key'},
        {'column': 'candidate_key', 'model': 'dim_candidate', 'domain': 'recruiting', 'ids': ['candidate_id', 'source_system'], 'history': false, 'key': 'candidate_key'},
    ],
    event_ts=none,
    date_keys=[('applied_date_key', 'applied_at'), ('hired_date_key', 'hired_at')],
    time_keys=[],
    load_column='stg_loaded_at',
    calculated=[
        ('days_to_first_screen', dbt.datediff("f.applied_at", "f.screened_at", "day")),
        ('days_to_hire', dbt.datediff("f.applied_at", "f.hired_at", "day")),
        ('days_to_offer', dbt.datediff("f.applied_at", "f.offer_at", "day")),
        ('is_active', "(f.current_stage not in ('hired', 'rejected', 'withdrawn'))"),
        ('is_hired', "(f.hired_at is not null)"),
        ('is_rejected', "(f.rejected_at is not null)"),
        ('is_withdrawn', "(f.withdrawn_at is not null)"),
    ],
    codes=[('current_stage', 'application_stage')]
) }}
