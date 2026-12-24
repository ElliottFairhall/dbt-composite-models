{{ config(materialized='incremental', unique_key='issue_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('engineering', 'stg_fact_issue'),
    'issue_key',
    ['issue_id', 'source_system'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'repo_key', 'model': 'dim_repository', 'domain': 'engineering', 'ids': ['repo_id', 'source_system'], 'history': false, 'key': 'repo_key'},
        {'column': 'assignee_key', 'model': 'dim_engineer', 'domain': 'engineering', 'ids': ['assignee_id', 'source_system'], 'history': true, 'key': 'engineer_key'},
    ],
    event_ts='f.record_updated_timestamp',
    date_keys=[('created_date_key', 'created_at'), ('resolved_date_key', 'resolved_at')],
    time_keys=[],
    calculated=[
        ('cycle_time_days', dbt.datediff("f.created_at", "f.resolved_at", "day")),
        ('is_bug', "(f.issue_type = 'bug')"),
        ('is_incident', "(f.issue_type = 'incident')"),
        ('is_resolved', "(f.resolved_at is not null)"),
        ('issue_key_display', 'f.issue_key'),
    ],
    codes=[('issue_type', 'issue_type'), ('priority', 'issue_priority'), ('incident_severity', 'incident_severity')]
) }}
