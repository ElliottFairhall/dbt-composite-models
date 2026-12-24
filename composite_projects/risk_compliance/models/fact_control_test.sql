{{ config(materialized='incremental', unique_key='control_test_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('risk_compliance', 'stg_fact_control_test'),
    'control_test_key',
    ['control_test_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'risk_key', 'model': 'dim_risk', 'domain': 'risk_compliance', 'ids': ['risk_id'], 'history': true, 'key': 'risk_key'},
        {'column': 'tester_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['tester_employee_id'], 'history': true, 'key': 'employee_key'},
    ],
    event_ts='f.test_date',
    date_keys=[('test_date_key', 'test_date'), ('remediation_due_date_key', 'remediation_due_date')],
    time_keys=[]
) }}
