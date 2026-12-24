{{ config(materialized='incremental', unique_key='work_order_key', on_schema_change='append_new_columns',
          enabled=((var('sectors', none) is none or 'manufacturing' in var('sectors'))
                   and (var('domains', none) is none or 'supply_chain' in var('domains')))) }}

{#- Work order: one row per order. schedule_variance_days is positive when the order finished after its planned end date; cost_variance is positive when it cost more than standard. -#}
{{ fact_model(
    feed('supply_chain', 'stg_fact_work_order'),
    'work_order_key',
    ['work_order_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'product_key', 'model': 'dim_product', 'domain': 'products', 'ids': ['product_id'], 'history': true, 'key': 'product_key'},
        {'column': 'location_key', 'model': 'dim_location', 'domain': 'reference_data', 'ids': ['location_id'], 'history': true, 'key': 'location_key'},
        {'column': 'supervisor_employee_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['supervisor_employee_id'], 'history': true, 'key': 'employee_key'},
    ],
    event_ts='f.planned_start_date',
    date_keys=[('planned_start_date_key', 'planned_start_date'), ('actual_end_date_key', 'actual_end_timestamp')],
    time_keys=[],
    calculated=[
        ('total_actual_cost', '(coalesce(f.material_cost, 0) + coalesce(f.labor_cost, 0) + coalesce(f.overhead_cost, 0))'),
        ('cost_variance', '(coalesce(f.material_cost, 0) + coalesce(f.labor_cost, 0) + coalesce(f.overhead_cost, 0) - coalesce(f.standard_cost, 0))'),
        ('yield_pct', safe_divide('f.completed_quantity * 100.0', '(f.completed_quantity + f.scrapped_quantity)')),
        ('schedule_variance_days', dbt.datediff("f.planned_end_date", "cast(f.actual_end_timestamp as date)", "day")),
        ('is_complete', "(f.status in ('Completed', 'Closed'))"),
    ],
    codes=[('status', 'work_order_status')]
) }}
