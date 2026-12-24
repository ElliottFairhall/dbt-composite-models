{{ config(materialized='incremental', unique_key='status_change_key', on_schema_change='append_new_columns',
          enabled=(var('domains', none) is none or 'work_management' in var('domains'))) }}

{#- Work item status change: one row per move between statuses. -#}
{{ fact_model(
    feed('work_management', 'stg_fact_work_item_status_change'),
    'status_change_key',
    ['status_change_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'work_item_key', 'model': 'dim_work_item', 'domain': 'work_management', 'ids': ['work_item_id'], 'history': false, 'key': 'work_item_key'},
        {'column': 'changed_by_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['changed_by_employee_id'], 'history': true, 'key': 'employee_key'},
    ],
    event_ts='f.changed_timestamp',
    date_keys=[('changed_date_key', 'changed_timestamp')],
    time_keys=[],
    calculated=[
    ],
    codes=[('from_status', 'work_item_status'), ('to_status', 'work_item_status')]
) }}
