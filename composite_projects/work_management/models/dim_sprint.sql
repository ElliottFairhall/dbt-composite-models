{{ config(materialized='incremental', unique_key='sprint_key', on_schema_change='append_new_columns',
          enabled=(var('domains', none) is none or 'work_management' in var('domains'))) }}

{#- Sprint, iteration or cycle: completion_pct is completed points over committed points. -#}
{{ type1_dimension(
    feed('work_management', 'stg_dim_sprint'),
    'sprint_key',
    ['sprint_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'project_key', 'model': 'dim_project', 'domain': 'work_management', 'ids': ['project_id'], 'history': false, 'key': 'project_key'},
    ],
    calculated=[
        ('completion_pct', safe_divide('c.completed_points * 100.0', 'c.committed_points')),
    ],
    codes=[('status', 'sprint_status')]
) }}
