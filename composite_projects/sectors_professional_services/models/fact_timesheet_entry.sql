{{ config(materialized='incremental', unique_key='timesheet_entry_key', on_schema_change='append_new_columns',
          enabled=((var('sectors', none) is none or 'professional_services' in var('sectors'))
                   and (var('domains', none) is none or 'workforce' in var('domains')))) }}

{#- Timesheet entry: one person, one project, one day. -#}
{{ fact_model(
    feed('workforce', 'stg_fact_timesheet_entry'),
    'timesheet_entry_key',
    ['timesheet_entry_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'employee_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['employee_id'], 'history': true, 'key': 'employee_key'},
        {'column': 'project_key', 'model': 'dim_project', 'domain': 'work_management', 'ids': ['project_id'], 'history': false, 'key': 'project_key'},
        {'column': 'work_item_key', 'model': 'dim_work_item', 'domain': 'work_management', 'ids': ['work_item_id'], 'history': false, 'key': 'work_item_key'},
        {'column': 'approved_by_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['approved_by_id'], 'history': true, 'key': 'employee_key'},
    ],
    event_ts='f.work_date',
    date_keys=[('work_date_key', 'work_date')],
    time_keys=[],
    calculated=[
        ('non_billable_hours', '(coalesce(f.hours, 0) - coalesce(f.billable_hours, 0))'),
        ('is_approved', "(f.entry_status in ('Approved', 'Invoiced'))"),
    ],
    codes=[('entry_status', 'timesheet_status')]
) }}
