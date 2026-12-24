{{ config(materialized='incremental', unique_key='maintenance_job_key', on_schema_change='append_new_columns',
          enabled=((var('sectors', none) is none or 'manufacturing' in var('sectors'))
                   and (var('domains', none) is none or 'supply_chain' in var('domains')))) }}

{{ fact_model(
    feed('supply_chain', 'stg_fact_maintenance_job'),
    'maintenance_job_key',
    ['maintenance_job_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'equipment_key', 'model': 'dim_equipment', 'domain': 'sectors_manufacturing', 'ids': ['equipment_id'], 'history': true, 'key': 'equipment_key'},
        {'column': 'currency_key', 'model': 'dim_currency', 'domain': 'reference_data', 'ids': ['currency_id'], 'history': true, 'key': 'currency_key'},
    ],
    event_ts='f.opened_date',
    date_keys=[('opened_date_key', 'opened_date'), ('completed_date_key', 'completed_date')],
    time_keys=[]
) }}
