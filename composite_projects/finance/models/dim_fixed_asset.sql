{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_fixed_asset'),
    feed('finance', 'stg_dim_fixed_asset'),
    'fixed_asset_key',
    ['asset_id'],
    links=[
        {'column': 'legal_entity_key', 'model': 'dim_legal_entity', 'domain': 'reference_data', 'ids': ['legal_entity_id'], 'history': true, 'key': 'legal_entity_key'},
        {'column': 'cost_center_key', 'model': 'dim_cost_center', 'domain': 'finance', 'ids': ['cost_center_id'], 'history': true, 'key': 'cost_center_key'},
        {'column': 'location_key', 'model': 'dim_location', 'domain': 'reference_data', 'ids': ['location_id'], 'history': true, 'key': 'location_key'},
        {'column': 'vendor_key', 'model': 'dim_vendor', 'domain': 'reference_data', 'ids': ['vendor_id'], 'history': true, 'key': 'vendor_key'},
        {'column': 'custodian_employee_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['custodian_employee_id'], 'history': true, 'key': 'employee_key'},
        {'column': 'asset_gl_account_key', 'model': 'dim_gl_account', 'domain': 'finance', 'ids': ['asset_gl_account_id'], 'history': true, 'key': 'gl_account_key'},
        {'column': 'accumulated_depreciation_gl_account_key', 'model': 'dim_gl_account', 'domain': 'finance', 'ids': ['accumulated_depreciation_gl_account_id'], 'history': true, 'key': 'gl_account_key'},
        {'column': 'depreciation_expense_gl_account_key', 'model': 'dim_gl_account', 'domain': 'finance', 'ids': ['depreciation_expense_gl_account_id'], 'history': true, 'key': 'gl_account_key'},
    ]
) }}
