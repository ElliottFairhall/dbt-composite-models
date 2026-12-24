{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_tax_code'),
    feed('finance', 'stg_dim_tax_code'),
    'tax_code_key',
    ['tax_code_id'],
    links=[

    ]
) }}
