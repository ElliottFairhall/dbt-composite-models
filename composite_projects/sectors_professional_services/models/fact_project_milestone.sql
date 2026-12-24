{{ config(materialized='incremental', unique_key='milestone_key', on_schema_change='append_new_columns',
          enabled=((var('sectors', none) is none or 'professional_services' in var('sectors'))
                   and (var('domains', none) is none or 'workforce' in var('domains')))) }}

{#- Project milestone: days_late is positive when completed after the due date. -#}
{{ fact_model(
    feed('workforce', 'stg_fact_project_milestone'),
    'milestone_key',
    ['milestone_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'project_key', 'model': 'dim_project', 'domain': 'work_management', 'ids': ['project_id'], 'history': false, 'key': 'project_key'},
        {'column': 'owner_employee_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['owner_employee_id'], 'history': true, 'key': 'employee_key'},
    ],
    event_ts='f.due_date',
    date_keys=[('due_date_key', 'due_date')],
    time_keys=[],
    calculated=[
        ('days_late', dbt.datediff("f.due_date", "f.completed_date", "day")),
        ('is_complete', "(f.status = 'Complete')"),
    ],
    codes=[('status', 'milestone_status')]
) }}
