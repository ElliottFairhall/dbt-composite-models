{{ config(materialized='incremental', unique_key='work_item_key', on_schema_change='append_new_columns',
          enabled=(var('domains', none) is none or 'work_management' in var('domains'))) }}

{#- Work item: one row per item, latest values. parent_work_item_id is a plain column; self-join it to walk from a subtask to its task or epic. Whether an item is overdue today depends on the date, so reports work it out. -#}
{{ type1_dimension(
    feed('work_management', 'stg_dim_work_item'),
    'work_item_key',
    ['work_item_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'project_key', 'model': 'dim_project', 'domain': 'work_management', 'ids': ['project_id'], 'history': false, 'key': 'project_key'},
        {'column': 'sprint_key', 'model': 'dim_sprint', 'domain': 'work_management', 'ids': ['sprint_id'], 'history': false, 'key': 'sprint_key'},
        {'column': 'assignee_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['assignee_employee_id'], 'history': true, 'key': 'employee_key'},
        {'column': 'reporter_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['reporter_employee_id'], 'history': true, 'key': 'employee_key'},
    ],
    calculated=[
        ('is_open', "(c.status not in ('Done', 'Cancelled'))"),
        ('is_complete', "(c.status = 'Done')"),
        ('is_late', '(c.completed_timestamp is not null and c.due_date is not null and cast(c.completed_timestamp as date) > c.due_date)'),
        ('cycle_time_days', dbt.datediff("c.created_timestamp", "c.completed_timestamp", "day")),
        ('hours_variance', '(c.actual_hours - c.estimate_hours)'),
    ],
    codes=[('status', 'work_item_status'), ('priority', 'work_priority'), ('item_type', 'work_item_type')]
) }}
