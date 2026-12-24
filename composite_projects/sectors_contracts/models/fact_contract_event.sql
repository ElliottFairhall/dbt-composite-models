{{ config(materialized='incremental', unique_key='contract_event_key', on_schema_change='append_new_columns',
          enabled=((var('sectors', none) is none or 'contracts' in var('sectors'))
                   and (var('domains', none) is none or 'finance' in var('domains')))) }}

{#- Contract event: signature, amendments, renewals, termination and expiry. -#}
{{ fact_model(
    feed('finance', 'stg_fact_contract_event'),
    'contract_event_key',
    ['contract_event_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'contract_key', 'model': 'dim_contract', 'domain': 'finance', 'ids': ['contract_id'], 'history': false, 'key': 'contract_key'},
    ],
    event_ts='f.event_date',
    date_keys=[('event_date_key', 'event_date')],
    time_keys=[],
    calculated=[
    ],
    codes=[('event_type', 'contract_event_type')]
) }}
