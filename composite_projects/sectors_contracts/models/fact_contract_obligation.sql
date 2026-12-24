{{ config(materialized='incremental', unique_key='obligation_key', on_schema_change='append_new_columns',
          enabled=((var('sectors', none) is none or 'contracts' in var('sectors'))
                   and (var('domains', none) is none or 'finance' in var('domains')))) }}

{#- Contract obligation: days_late is positive when completed after the due date. -#}
{{ fact_model(
    feed('finance', 'stg_fact_contract_obligation'),
    'obligation_key',
    ['obligation_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'contract_key', 'model': 'dim_contract', 'domain': 'finance', 'ids': ['contract_id'], 'history': false, 'key': 'contract_key'},
        {'column': 'responsible_employee_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['responsible_employee_id'], 'history': true, 'key': 'employee_key'},
    ],
    event_ts='f.due_date',
    date_keys=[('due_date_key', 'due_date')],
    time_keys=[],
    calculated=[
        ('days_late', dbt.datediff("f.due_date", "f.completed_date", "day")),
        ('is_open', "(f.status in ('Open', 'In Progress'))"),
    ],
    codes=[('status', 'obligation_status')]
) }}
