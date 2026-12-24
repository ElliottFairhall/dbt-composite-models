{{ config(materialized='incremental', unique_key='emission_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('sustainability', 'stg_fact_emission'),
    'emission_key',
    ['emission_record_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'location_key', 'model': 'dim_location', 'domain': 'reference_data', 'ids': ['location_id'], 'history': true, 'key': 'location_key'},
        {'column': 'legal_entity_key', 'model': 'dim_legal_entity', 'domain': 'reference_data', 'ids': ['legal_entity_id'], 'history': true, 'key': 'legal_entity_key'},
    ],
    event_ts='f.period_start_date',
    date_keys=[('period_start_date_key', 'period_start_date'), ('period_end_date_key', 'period_end_date')],
    time_keys=[]
) }}
