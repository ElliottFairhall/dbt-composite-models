{{ config(materialized='incremental', unique_key='inspection_key', on_schema_change='append_new_columns',
          enabled=((var('sectors', none) is none or 'manufacturing' in var('sectors'))
                   and (var('domains', none) is none or 'supply_chain' in var('domains')))) }}

{#- Quality inspection: one row per inspection. defect_rate is defects over sample size, as a percentage. -#}
{{ fact_model(
    feed('supply_chain', 'stg_fact_quality_inspection'),
    'inspection_key',
    ['inspection_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'product_key', 'model': 'dim_product', 'domain': 'products', 'ids': ['product_id'], 'history': true, 'key': 'product_key'},
        {'column': 'location_key', 'model': 'dim_location', 'domain': 'reference_data', 'ids': ['location_id'], 'history': true, 'key': 'location_key'},
        {'column': 'vendor_key', 'model': 'dim_vendor', 'domain': 'reference_data', 'ids': ['vendor_id'], 'history': true, 'key': 'vendor_key'},
        {'column': 'work_order_key', 'model': 'fact_work_order', 'domain': 'supply_chain', 'ids': ['work_order_id'], 'history': false, 'key': 'work_order_key', 'fact': true},
        {'column': 'inspector_employee_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['inspector_employee_id'], 'history': true, 'key': 'employee_key'},
    ],
    event_ts='f.inspection_date',
    date_keys=[('inspection_date_key', 'inspection_date')],
    time_keys=[],
    calculated=[
        ('defect_rate', safe_divide('f.defects_found * 100.0', 'f.sample_size')),
        ('is_pass', "(f.result = 'Pass')"),
    ],
    codes=[('result', 'inspection_result')]
) }}
