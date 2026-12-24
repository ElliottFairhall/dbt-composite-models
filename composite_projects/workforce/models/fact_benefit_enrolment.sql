{{ config(materialized='incremental', unique_key='benefit_enrolment_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('workforce', 'stg_fact_benefit_enrolment'),
    'benefit_enrolment_key',
    ['enrolment_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'employee_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['employee_id'], 'history': true, 'key': 'employee_key'},
        {'column': 'currency_key', 'model': 'dim_currency', 'domain': 'reference_data', 'ids': ['currency_id'], 'history': true, 'key': 'currency_key'},
    ],
    event_ts='f.enrolled_date',
    date_keys=[('enrolled_date_key', 'enrolled_date'), ('ended_date_key', 'ended_date')],
    time_keys=[]
) }}
