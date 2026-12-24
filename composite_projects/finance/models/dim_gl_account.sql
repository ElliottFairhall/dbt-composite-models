{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_gl_account'),
    feed('finance', 'stg_dim_gl_account'),
    'gl_account_key',
    ['account_number'],
    links=[],
    self_links=[('parent_account_key', ['parent_account_id'])],
    codes=[('account_type', 'gl_account_type'), ('account_sub_type', 'gl_account_sub_type')]
) }}
