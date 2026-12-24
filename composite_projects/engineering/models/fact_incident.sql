{{ config(materialized='incremental', unique_key='incident_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('engineering', 'stg_fact_incident'),
    'incident_key',
    ['incident_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'service_key', 'model': 'dim_service', 'domain': 'engineering', 'ids': ['service_id'], 'history': true, 'key': 'service_key'},
    ],
    event_ts='f.detected_at',
    date_keys=[('detected_at_key', 'detected_at'), ('resolved_at_key', 'resolved_at')],
    time_keys=[],
    calculated=[('minutes_to_acknowledge', "datediff('minute', f.detected_at, f.acknowledged_at)"), ('minutes_to_resolve', "datediff('minute', f.detected_at, f.resolved_at)")]
) }}
